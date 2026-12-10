import 'package:flutter/material.dart';

import '../character.dart';
import '../data_l10n.dart';
import '../helpers.dart';
import '../item.dart';
import '../item_group.dart';
import '../item_pattern_text.dart';
import '../l10n/l10n.dart';
import '../rules_constants.dart';
import '../theme.dart';
import 'add_item_page.dart';
import 'book_check_page.dart';
import 'item_patterns_page.dart';

/// Tab 6: weapons, armor, and personal effects. Wide layouts get real data
/// tables; compact layouts get cards.
///
/// "Wide" here is wider than the app's usual desktop breakpoint: the weapon
/// table has nine columns, and below [_tableWidth] its last ones (the
/// qualities, then the numbers) slide off the right edge, where cards show
/// everything.
///
/// Every row is an [ItemGroup] (a weapon with its grips, or one item), and
/// every change to the list goes through [_change], which ends in an Undo.
class EquipmentTab extends StatelessWidget {
  const EquipmentTab({super.key});

  static const _tableWidth = 1280.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
      builder: (context, constraints) =>
          _build(context, wide: constraints.maxWidth >= _tableWidth));

  Widget _build(BuildContext context, {required bool wide}) {
    final groups = ItemGroup.of(character.equipment);
    final weapons = [for (final g in groups) if (g.first.isWeapon) g];
    final armor = [for (final g in groups) if (g.first.isArmor) g];
    final other = [
      for (final g in groups)
        if (!g.first.isWeapon && !g.first.isArmor) g
    ];
    final differing = [for (final g in groups) if (g.differsFromBook) g];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionHeader(
          context.l10n.weaponsSection,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _bookCheckButton(context, differing),
              _addButton(context),
            ],
          ),
        ),
        _buildWeapons(context, weapons, wide: wide),
        SectionHeader(context.l10n.armorSection),
        _buildArmor(context, armor, wide: wide),
        SectionHeader(context.l10n.personalEffectsSection),
        _buildOther(context, other),
      ],
    );
  }

  /// Makes a change to the equipment list and offers to undo it. [mutate]
  /// answers false when it changed nothing, and then nothing is said.
  void _change(BuildContext context, String message, bool Function() mutate) {
    final before = [...character.equipment];
    if (!mutate()) return;
    character.touch();
    showUndo(context, message, () {
      character.equipment = before;
      character.touch();
    });
  }

  Widget _addButton(BuildContext context) => IconButton(
        tooltip: context.l10n.addItem,
        icon: const Icon(Icons.add),
        onPressed: () async {
          final items = await Navigator.push<List<Item>>(
            context,
            MaterialPageRoute(builder: (context) => const AddItemPage()),
          );
          if (items == null || items.isEmpty || !context.mounted) return;
          _change(context, context.l10n.itemAdded(trData(items.first.name)),
              () {
            character.equipment.addAll(items);
            return true;
          });
        },
      );

  /// A marker, never a popup: the badge counts the book items a reset would
  /// change, worked out from the items each time the tab draws.
  Widget _bookCheckButton(BuildContext context, List<ItemGroup> differing) =>
      IconButton(
        tooltip: differing.isEmpty
            ? context.l10n.bookCheckButton
            : context.l10n.bookCheckBadge(differing.length),
        icon: Badge(
          isLabelVisible: differing.isNotEmpty,
          label: Text('${differing.length}'),
          child: const Icon(Icons.menu_book_outlined),
        ),
        onPressed: () async {
          final ticked = await Navigator.push<List<ItemGroup>>(
            context,
            MaterialPageRoute(
                builder: (context) => BookCheckPage(differing: differing)),
          );
          if (ticked == null || ticked.isEmpty || !context.mounted) return;
          _change(context, context.l10n.itemsReset(ticked.length), () {
            var changed = false;
            for (final group in ticked) {
              final reset = group.resetToBook;
              if (reset != null &&
                  group.replaceIn(character.equipment, reset)) {
                changed = true;
              }
            }
            return changed;
          });
        },
      );

  Future<void> _edit(BuildContext context, ItemGroup group,
      {bool patternsOnly = false}) async {
    final rows = await Navigator.push<List<Item>>(
      context,
      MaterialPageRoute(
        builder: (context) => patternsOnly
            ? ItemPatternsPage(group: group)
            : AddItemPage(editing: group),
      ),
    );
    if (rows == null || !context.mounted) return;
    _change(context, context.l10n.itemChanged(trData(rows.first.name)),
        () => group.replaceIn(character.equipment, rows));
  }

  /// Removes an owned item (all a weapon's grip rows together).
  Future<void> _remove(BuildContext context, ItemGroup group) async {
    if (!await confirmRemoveOnCompact(context, trData(group.name))) return;
    if (!context.mounted) return;
    _change(context, context.l10n.removedName(trData(group.name)),
        () => group.replaceIn(character.equipment, const []));
  }

  // ---- What every kind of item shows ----

  /// Under an item's stat lines: each pattern with what it changed and its
  /// rules text, the player's notes, then (on a card) the book's
  /// description. A card has room for a pattern's whole description, as it
  /// has for the item's; a table cell gets the one-line form.
  List<Widget> _detail(BuildContext context, ItemGroup group,
      {bool bookText = true}) {
    final l10n = context.l10n;
    final small = Theme.of(context).textTheme.bodySmall;
    final notes = group.first.description;
    final book = bookText ? group.bookText() : '';
    return [
      // Marked with the Patterns… icon, so it reads apart from the grips.
      for (final pattern in group.patterns)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 4),
              child: Icon(Icons.handyman_outlined,
                  size: 13, color: small?.color),
            ),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(patternLine(l10n, group, pattern), style: small),
                  if (patternRulesText(l10n, pattern, short: !bookText)
                      case final rules when rules.isNotEmpty)
                    Text(rules,
                        style: small,
                        maxLines: bookText ? null : 2,
                        overflow: bookText ? null : TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      // A marker only: the choice is made when the item is opened.
      if (group.isOutOfDate)
        Text(context.l10n.outOfDateTitle,
            style: small?.copyWith(color: Theme.of(context).colorScheme.error)),
      // The player's own words, set apart from the book's.
      if (notes.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(notes,
              style: const TextStyle(fontStyle: FontStyle.italic)),
        ),
      if (book.isNotEmpty)
        Padding(padding: const EdgeInsets.only(top: 4), child: Text(book)),
    ];
  }

  /// A personal effect gets Patterns… only when it has a pattern or one is
  /// made for it (blasting powder, a scroll), so a list of rations and
  /// chopsticks is not a list of buttons.
  bool _offersPatterns(ItemGroup group) =>
      group.type != itemTypePersonalEffect ||
      group.patterns.isNotEmpty ||
      group.hasPatternMadeForIt;

  static final _compact = TextButton.styleFrom(
    visualDensity: VisualDensity.compact,
    padding: const EdgeInsets.symmetric(horizontal: 8),
  );

  Widget _editButton(BuildContext context, ItemGroup group) => TextButton.icon(
        style: _compact,
        icon: const Icon(Icons.edit_outlined, size: 18),
        label: Text(context.l10n.edit),
        onPressed: () => _edit(context, group),
      );

  /// One row of actions under a card: the labeled ones at the start, Remove
  /// at the end. Nothing sits beside the card's text, so it has the whole
  /// width.
  Widget _cardActions(BuildContext context, ItemGroup group) => Row(
        children: [
          // Flush with the text above, despite the buttons' own padding;
          // wrapping onto a second line where long labels meet a narrow
          // phone.
          Expanded(
            child: Transform.translate(
              offset: const Offset(-8, 0),
              child: Wrap(
                children: [
                  _editButton(context, group),
                  TextButton.icon(
                    style: _compact,
                    icon: const Icon(Icons.handyman_outlined, size: 18),
                    label: Text(context.l10n.patternsButton),
                    onPressed: () => _edit(context, group, patternsOnly: true),
                  ),
                ],
              ),
            ),
          ),
          _removeButton(context, group),
        ],
      );

  /// Icon buttons beside the name in a wide table, where they stay on
  /// screen however far the table scrolls.
  Widget _tableActions(BuildContext context, ItemGroup group) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: context.l10n.edit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _edit(context, group),
          ),
          IconButton(
            tooltip: context.l10n.patternsButton,
            icon: const Icon(Icons.handyman_outlined),
            onPressed: () => _edit(context, group, patternsOnly: true),
          ),
          _removeButton(context, group),
        ],
      );

  Widget _removeButton(BuildContext context, ItemGroup group) => IconButton(
        tooltip: context.l10n.remove,
        icon: const Icon(Icons.delete_outline),
        onPressed: () => _remove(context, group),
      );

  /// A card for one owned item. With Patterns… to offer, its actions are a
  /// row underneath; a plain personal effect keeps Edit and Remove beside
  /// it, so a long list of rations and chopsticks stays two lines a card.
  Widget _card(BuildContext context, ItemGroup group,
      {required List<Widget> stats, bool dense = false}) {
    final actionRow = _offersPatterns(group);
    return Card(
      child: ListTile(
        dense: dense,
        title: Text(trData(group.name)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // What a sword with a name of its own is, in the book's terms.
            if (group.isRenamed) Text(trData(group.bookName)),
            ...stats,
            ..._detail(context, group),
            if (actionRow) _cardActions(context, group),
          ],
        ),
        trailing: actionRow
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _editButton(context, group),
                  _removeButton(context, group),
                ],
              ),
      ),
    );
  }

  /// Name cell for wide tables: the item name, its patterns and notes
  /// always in view, the short description beneath, and the full
  /// description on hover.
  Widget _nameCell(BuildContext context, ItemGroup group) {
    final short = group.bookText(short: true);
    final full = [
      group.bookText(),
      for (final pattern in group.patterns)
        if (patternRulesText(context.l10n, pattern) case final rules
            when rules.isNotEmpty)
          '${trData(pattern.name)}: $rules',
    ].where((text) => text.isNotEmpty).join('\n\n');
    final cell = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 240),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(trData(group.name)),
          if (group.isRenamed)
            Text(trData(group.bookName),
                style: Theme.of(context).textTheme.bodySmall),
          ..._detail(context, group, bookText: false),
          if (short.isNotEmpty)
            Text(short,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
    if (full.isEmpty || full == short) return cell;
    return Tooltip(
      message: full,
      waitDuration: const Duration(milliseconds: 500),
      child: cell,
    );
  }

  String _qualities(Iterable<String> qualities) =>
      qualities.map(trData).join(', ');

  /// A table cell that wraps at [width] instead of widening the table past
  /// the window: what keeps nine columns on screen in every language.
  Widget _capped(double width, String text) => ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: Text(text),
      );

  // ---- Weapons ----

  /// What only this grip has: its own qualities, and its skill when that is
  /// not the weapon's (a thrown grip is Ranged).
  String _gripOwn(ItemGroup group, Item row) => [
        if (row.skill != group.first.skill) trData(row.skill),
        ...group.extraQualities(row).map(trData),
      ].join(', ');

  Widget _buildWeapons(BuildContext context, List<ItemGroup> weapons,
      {required bool wide}) {
    if (weapons.isEmpty) {
      return EmptyHint(context.l10n.noWeaponsYet);
    }
    // Cards unless the full stat table fits.
    if (!wide) {
      return Column(
        children: [
          for (final group in weapons)
            _card(context, group, stats: [
              Text([
                trData(group.first.category),
                trData(group.first.skill),
                if (group.sharedQualities.isNotEmpty)
                  _qualities(group.sharedQualities),
              ].join(' · ')),
              for (final row in group.rows)
                Text(
                    [
                      context.l10n.gripStats(trData(row.grip), row.rangeMin,
                          row.rangeMax, '${row.damage}', '${row.deadliness}'),
                      if (_gripOwn(group, row).isNotEmpty) _gripOwn(group, row),
                    ].join(' · '),
                    style: Theme.of(context).textTheme.bodySmall),
            ]),
        ],
      );
    }
    return _scrollableTable(
      columns: [
        context.l10n.colName,
        '',
        context.l10n.colCategory,
        context.l10n.colSkill,
        context.l10n.colGrip,
        context.l10n.colRange,
        context.l10n.colDamage,
        context.l10n.colDeadliness,
        context.l10n.colQualities,
      ],
      rows: [
        for (final group in weapons)
          for (final (i, row) in group.rows.indexed)
            [
              i == 0 ? _nameCell(context, group) : const Text(''),
              i == 0 ? _tableActions(context, group) : const SizedBox.shrink(),
              _capped(130, i == 0 ? trData(row.category) : ''),
              Text(i == 0 || row.skill != group.first.skill
                  ? trData(row.skill)
                  : ''),
              _capped(160, trData(row.grip)),
              Text('${row.rangeMin}-${row.rangeMax}'),
              Text('${row.damage}'),
              Text('${row.deadliness}'),
              _capped(
                  200,
                  _qualities([
                    if (i == 0) ...group.sharedQualities,
                    ...group.extraQualities(row),
                  ])),
            ],
      ],
    );
  }

  // ---- Armor ----

  Widget _buildArmor(BuildContext context, List<ItemGroup> armor,
      {required bool wide}) {
    if (armor.isEmpty) {
      return EmptyHint(context.l10n.noArmorYet);
    }
    if (!wide) {
      return Column(
        children: [
          for (final group in armor)
            _card(context, group, stats: [
              Text(context.l10n.armorStats(group.first.physicalResistance,
                      group.first.supernaturalResistance) +
                  (group.sharedQualities.isEmpty
                      ? ''
                      : '\n${_qualities(group.sharedQualities)}')),
            ]),
        ],
      );
    }
    return _scrollableTable(
      columns: [
        context.l10n.colName,
        '',
        context.l10n.colPhysical,
        context.l10n.colSupernatural,
        context.l10n.colQualities,
      ],
      rows: [
        for (final group in armor)
          [
            _nameCell(context, group),
            _tableActions(context, group),
            Text('${group.first.physicalResistance}'),
            Text('${group.first.supernaturalResistance}'),
            Text(_qualities(group.sharedQualities)),
          ],
      ],
    );
  }

  // ---- Personal effects ----

  Widget _buildOther(BuildContext context, List<ItemGroup> items) {
    if (items.isEmpty) {
      return EmptyHint(context.l10n.noPersonalEffectsYet);
    }
    return Column(
      children: [
        for (final group in items)
          _card(context, group, dense: true, stats: [
            group.type == itemTypePersonalEffect
                ? Text(context.l10n.priceLine(
                    group.first.price, group.first.unit, group.first.rarity))
                : Text(trData(group.type)),
            if (group.sharedQualities.isNotEmpty)
              Text(_qualities(group.sharedQualities)),
          ]),
      ],
    );
  }

  Widget _scrollableTable(
      {required List<String> columns, required List<List<Widget>> rows}) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        // Name cells hold a second description line; let rows grow to fit.
        dataRowMaxHeight: double.infinity,
        // Tighter than the defaults (56 and 24), so the qualities at the
        // far end stay on screen beside the actions.
        columnSpacing: 16,
        horizontalMargin: 12,
        columns: [for (final c in columns) DataColumn(label: Text(c))],
        rows: [
          for (final row in rows)
            DataRow(cells: [for (final cell in row) DataCell(cell)]),
        ],
      ),
    );
  }
}

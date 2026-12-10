import 'package:flutter/material.dart';

import '../data_l10n.dart';
import '../game_data.dart';
import '../helpers.dart';
import '../item.dart';
import '../item_group.dart';
import '../item_pattern_text.dart';
import '../item_patterns.dart';
import '../item_profile.dart';
import '../l10n/l10n.dart';
import '../rules_constants.dart';
import '../theme.dart';
import '../widgets/picker_page.dart';
import 'item_editor_state.dart';
import 'item_editor_widgets.dart';

/// Adds or edits equipment (a port of AddItemDialog, which could only add):
/// pick a base weapon/armor/personal effect or start blank, then change any
/// field — customized gear is stored denormalized on the character. Weapons
/// are one item per grip, as in the original.
///
/// Everything typed is the item before its patterns; the rules are in
/// [ItemEditorState], which this page only renders. Pops with the finished
/// `List<Item>`, or null when nothing was added or changed.
class AddItemPage extends StatefulWidget {
  /// The owned item to edit; null to add a new one.
  final ItemGroup? editing;

  const AddItemPage({super.key, this.editing});

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  String _type = itemTypeWeapon;
  ItemEditorState? _state;
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _rarityController = TextEditingController();
  final _notesController = TextEditingController();
  final _otherController = TextEditingController();
  bool _changingQualities = false;

  /// Bumped whenever the state is refilled from outside the fields (a
  /// reset to book values, a choice about out-of-date stats), so the
  /// number fields rebuild.
  int _generation = 0;

  final _scroll = ScrollController();

  bool get _isEdit => widget.editing != null;

  @override
  void initState() {
    super.initState();
    final editing = widget.editing;
    if (editing != null) {
      _type = editing.type;
      _state = ItemEditorState.editing(editing);
      _seedControllers();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _rarityController.dispose();
    _notesController.dispose();
    _otherController.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// The catalog's quality names, each once.
  List<String> get _catalogQualities => withQualities(
      const [], [for (final quality in gameData.qualities) quality.name]);

  void _seedControllers() {
    final state = _state!;
    _nameController.text = state.name;
    _priceController.text = '${state.price}';
    _rarityController.text = '${state.rarity}';
    _notesController.text = state.notes;
    _otherController.text = [
      for (final quality in state.qualities)
        if (!hasQuality(_catalogQualities, quality)) quality
    ].join(', ');
    _generation++;
  }

  static double? _top(BuildContext? context) =>
      context != null && context.mounted
          ? (context.findRenderObject() as RenderBox?)
              ?.localToGlobal(Offset.zero)
              .dy
          : null;

  /// After the state refilled itself: show its values. A pattern switched
  /// on or off changes what is above its switch (the base-stats notice, the
  /// "Now" lines, its own card's text); with [anchor] the page scrolls by
  /// as much, so the switch stays under the finger that flipped it.
  void _reloaded({BuildContext? anchor}) {
    final before = _top(anchor);
    setState(_seedControllers);
    if (before == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final after = _top(anchor);
      if (!mounted || !_scroll.hasClients || after == null) return;
      if (after != before) {
        _scroll.jumpTo((_scroll.offset + after - before)
            .clamp(0.0, _scroll.position.maxScrollExtent));
      }
    });
  }

  Future<void> _pickBase() async {
    final List<Item> rows;
    switch (_type) {
      case itemTypeWeapon:
        final weapon = await pick(
          context,
          title: context.l10n.chooseWeapon,
          items: gameData.weapons,
          labelOf: (w) => w.name,
          subtitleOf: (w) => context.l10n.weaponPickSubtitle(
              trData(w.category), trData(w.skill), '${w.damage}',
              '${w.deadliness}'),
          descriptionOf: (w) => gameData.shortDescFor(w.name),
        );
        if (weapon == null) return;
        rows = [
          for (final grip in weapon.grips) Item.fromWeapon(weapon, grip)
        ];
      case itemTypeArmor:
        final armor = await pick(
          context,
          title: context.l10n.chooseArmor,
          items: gameData.armor,
          labelOf: (a) => a.name,
          subtitleOf: (a) => a.qualities.map(trData).join(', '),
          descriptionOf: (a) => gameData.shortDescFor(a.name),
        );
        if (armor == null) return;
        rows = [Item.fromArmor(armor)];
      default:
        final effect = await pick(
          context,
          title: context.l10n.choosePersonalEffect,
          items: gameData.personalEffects,
          labelOf: (e) => e.name,
          subtitleOf: (e) => '${e.price.value} ${e.price.unit}',
          descriptionOf: (e) => gameData.shortDescFor(e.name),
        );
        if (effect == null) return;
        rows = [Item.fromPersonalEffect(effect)];
    }
    // A new base is a new item: patterns chosen for the last one go.
    _state = ItemEditorState.adding(rows);
    _reloaded();
  }

  void _startBlank() {
    _state = ItemEditorState.adding([
      Item(
          type: _type,
          name: '',
          grip: _type == itemTypeWeapon ? '1-hand' : '')
    ]);
    _reloaded();
  }

  /// The spelling the item holds for a catalog quality ("Prepare (2)" for
  /// Prepare), or null when it does not have it.
  String? _held(String quality) => _state!.qualities
      .where((held) => sameQuality(held, quality))
      .firstOrNull;

  /// Chips hold the catalog qualities; the box holds anything else. A
  /// catalog quality typed in the box — in English or the current language,
  /// any capitals — is that quality, and keeps a value typed with it
  /// ("Prepare (3)").
  ///
  /// With [toggled], that chip was tapped: it is set to [on], and what the
  /// box said about catalog qualities moves to the chips, so a typed
  /// quality can be unticked like any other.
  void _setQualities({String? toggled, bool on = false}) {
    final state = _state!;
    final selected = {
      for (final quality in _catalogQualities)
        if (_held(quality) != null) quality: _held(quality)!,
    };
    final others = <String>[];
    for (final part in _otherController.text.split(',')) {
      final typed = part.trim();
      if (typed.isEmpty) continue;
      final english = _catalogQualities
          .where((quality) => sameQuality(quality, typed))
          .firstOrNull;
      final translated = _catalogQualities
          .where((quality) => sameQuality(trData(quality), typed))
          .firstOrNull;
      if (english != null) {
        // The typed spelling wins only when it carries a value.
        selected[english] = qualityKey(typed) == typed.toLowerCase()
            ? selected[english] ?? english
            : typed;
      } else if (translated != null) {
        selected.putIfAbsent(translated, () => translated);
      } else {
        others.add(typed);
      }
    }
    if (toggled != null) {
      on ? selected.putIfAbsent(toggled, () => toggled) : selected.remove(toggled);
      _otherController.text = others.join(', ');
    }
    state.setQualities([
      for (final quality in _catalogQualities)
        if (selected.containsKey(quality)) selected[quality]!,
      ...others,
    ]);
  }

  void _submit() {
    final state = _state!;
    if (_isEdit && !state.isDirty) {
      Navigator.pop(context);
    } else {
      Navigator.pop(context, state.result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = _state;
    final canSubmit = state != null &&
        (state.needsChoice || _nameController.text.trim().isNotEmpty);
    return PopScope(
      canPop: !(state?.isDirty ?? false),
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await confirmDialog(
          context,
          title: l10n.unsavedChanges,
          body: l10n.discardItemChanges,
          confirmLabel: l10n.discard,
          cancelLabel: l10n.keepEditing,
        );
        if (discard && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
            title: Text(_isEdit ? l10n.editItemTitle : l10n.addItemTitle)),
        bottomNavigationBar: state == null
            ? null
            : PinnedAction(
                label: _isEdit
                    ? l10n.done
                    : state.grips.length > 1
                        ? l10n.addNGrips(state.grips.length)
                        : l10n.addItemTitle,
                onPressed: canSubmit ? _submit : null,
              ),
        body: ItemPageBody(
          controller: _scroll,
          children: [
            if (!_isEdit) ..._chooseBase(context),
            if (state != null && state.needsChoice)
              OutOfDateNotice(state: state, onChanged: () => _reloaded())
            else if (state != null)
              ..._form(context, state),
          ],
        ),
      ),
    );
  }

  List<Widget> _chooseBase(BuildContext context) => [
        // Chips wrap to further lines instead of squeezing their labels
        // at phone widths (SegmentedButton clips silently).
        Wrap(
          spacing: 8,
          children: [
            for (final (value, label) in [
              (itemTypeWeapon, context.l10n.itemWeapon),
              (itemTypeArmor, context.l10n.itemArmor),
              (itemTypePersonalEffect, context.l10n.itemPersonalEffect),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _type == value,
                onSelected: (selected) {
                  if (!selected) return;
                  setState(() {
                    _type = value;
                    _state = null;
                  });
                },
              ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            FilledButton.tonal(
              onPressed: _pickBase,
              child: Text(_state == null
                  ? context.l10n.chooseFromBook
                  : context.l10n.changeBaseItem),
            ),
            OutlinedButton(
              onPressed: _startBlank,
              child: Text(context.l10n.customItem),
            ),
          ],
        ),
      ];

  List<Widget> _form(BuildContext context, ItemEditorState state) {
    final l10n = context.l10n;
    final result = state.result;

    final workedOut = state.patterns.any((pattern) => pattern.isWorkedOut);
    return [
      // Said first and plainly: with a pattern adjusting the item, every
      // field below is the item before its patterns.
      if (workedOut)
        Container(
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline,
                  color: Theme.of(context).colorScheme.onSecondaryContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.editingBaseStats,
                  style: TextStyle(
                      color:
                          Theme.of(context).colorScheme.onSecondaryContainer),
                ),
              ),
            ],
          ),
        ),
      SectionHeader(l10n.detailsSection),
      TextField(
        controller: _nameController,
        decoration: InputDecoration(
          labelText: l10n.nameLabel,
          // Only promises what a rename will do: the link is to the book
          // item this is, not to whatever book name happens to be typed.
          helperText: state.origin.isNotEmpty
              ? l10n.bookItemRenamedHint(trData(state.origin))
              : state.keepsBookLink
                  ? l10n.bookItemHint(trData(state.bookName))
                  : null,
          helperMaxLines: 3,
        ),
        onChanged: (value) => setState(() => state.name = value),
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: _priceController,
              decoration: InputDecoration(
                labelText: l10n.priceLabel,
                helperText: result.first.price == state.price
                    ? null
                    : l10n.nowValue('${result.first.price}'),
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) =>
                  setState(() => state.price = _number(value, state.price)),
            ),
          ),
          const SizedBox(width: 12),
          DropdownButton<String>(
            value: state.unit,
            items: [
              for (final unit in {'koku', 'bu', 'zeni', state.unit})
                DropdownMenuItem(value: unit, child: Text(unit)),
            ],
            onChanged: (value) =>
                setState(() => state.unit = value ?? state.unit),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _rarityController,
              decoration: InputDecoration(
                labelText: l10n.rarityLabel,
                helperText: result.first.rarity == state.rarity
                    ? null
                    : l10n.nowValue('${result.first.rarity}'),
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) =>
                  setState(() => state.rarity = _number(value, state.rarity)),
            ),
          ),
        ],
      ),
      if (state.type == itemTypeWeapon)
        Row(
          children: [
            Expanded(
              child: _Choice(
                label: l10n.colCategory,
                value: state.category,
                options: gameData.weaponCategories(),
                onChanged: (value) => setState(() => state.category = value!),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Choice(
                label: l10n.colSkill,
                value: state.skill,
                options: _weaponSkills,
                onChanged: (value) => setState(() => state.skill = value!),
              ),
            ),
          ],
        ),
      ..._qualities(context, state, result),
      if (state.type != itemTypePersonalEffect)
        for (var i = 0; i < state.grips.length; i++)
          _GripEditor(
            key: ValueKey('grip-$i-$_generation'),
            state: state,
            grip: state.grips[i],
            result: result[i],
            resultExtras: ItemGroup(result).extraQualities(result[i]),
            skills: _weaponSkills,
            onChanged: () => setState(() {}),
          ),
      const SizedBox(height: 12),
      TextField(
        controller: _notesController,
        minLines: 2,
        maxLines: null,
        decoration: InputDecoration(
          labelText: l10n.itemNotesLabel,
          hintText: l10n.itemNotesHint,
          // Small label, hint in view: an empty box that says what it is for.
          floatingLabelBehavior: FloatingLabelBehavior.always,
        ),
        onChanged: (value) => setState(() => state.notes = value),
      ),
      SectionHeader(l10n.patternsSection),
      PatternsSection(
          state: state, onChanged: _reloaded, amongFields: true),
      if (_isEdit && state.canReset) ...[
        const SizedBox(height: 24),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            icon: const Icon(Icons.restore),
            label: Text(l10n.resetToBook),
            onPressed: () {
              state.resetToBook();
              _reloaded();
            },
          ),
        ),
      ],
    ];
  }

  List<String> get _weaponSkills =>
      {for (final weapon in gameData.weapons) weapon.skill}.toList();

  /// The qualities as they come out, with Change opening the chips and the
  /// free-text box: the page is not eighteen chips taller for everyone.
  List<Widget> _qualities(
      BuildContext context, ItemEditorState state, List<Item> result) {
    final l10n = context.l10n;
    // The line shows what the chips edit (the item's own qualities), with
    // what the patterns make of them underneath.
    final own = state.qualities;
    final now = sharedQualitiesOf(result);
    final changed = own.length != now.length ||
        !own.every((quality) => hasQuality(now, quality));
    final changes = recomputeProfile(state.baseRows.first, [
      for (final pattern in state.patterns)
        if (pattern.isWorkedOut && pattern.data != null) pattern.data!
    ]).changes;
    String? removedBy(String quality) => changes
        .whereType<QualityLost>()
        .where((change) => sameQuality(change.quality, quality))
        .map((change) => change.pattern)
        .firstOrNull;
    String? gainedBy(String quality) => changes
        .whereType<QualityGained>()
        .where((change) => sameQuality(change.quality, quality))
        .map((change) => change.pattern)
        .firstOrNull;
    bool struck(String quality) =>
        removedBy(quality) != null && hasQuality(state.qualities, quality);
    return [
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.colQualities,
                border: InputBorder.none,
                helperText: changed
                    ? l10n.nowValue(now.isEmpty
                        ? l10n.noQualities
                        : now.map(trData).join(', '))
                    : null,
                helperMaxLines: 3,
              ),
              child: Text(
                  own.isEmpty ? l10n.noQualities : own.map(trData).join(', ')),
            ),
          ),
          TextButton(
            onPressed: () => setState(() {
              _changingQualities = !_changingQualities;
              if (!_changingQualities) _seedControllers();
            }),
            // Not "Done": that is the page's own button.
            child: Text(_changingQualities ? l10n.close : l10n.change),
          ),
        ],
      ),
      if (_changingQualities) ...[
        Wrap(
          spacing: 8,
          children: [
            for (final quality in _catalogQualities)
              if (gainedBy(quality) case final pattern?)
                // What a pattern added is the pattern's to take away: shown
                // on, in the quality's own place, and not a switch.
                FilterChip(
                  label: Text(l10n.addedBy(trData(quality), trData(pattern))),
                  selected: true,
                  onSelected: null,
                )
              else
                Tooltip(
                  message: struck(quality)
                      ? l10n.removedBy(trData(removedBy(quality)!))
                      : '',
                  child: FilterChip(
                    label: Text(
                      // With its value, when the item holds one.
                      trData(_held(quality) ?? quality),
                      // Ticked but struck: the item has it, a pattern
                      // takes it off.
                      style: struck(quality)
                          ? const TextStyle(
                              decoration: TextDecoration.lineThrough)
                          : null,
                    ),
                    selected: hasQuality(state.qualities, quality),
                    onSelected: (selected) => setState(
                        () => _setQualities(toggled: quality, on: selected)),
                  ),
                ),
            // A quality the catalog does not list, added by a pattern.
            for (final gained in changes.whereType<QualityGained>())
              if (!hasQuality(_catalogQualities, gained.quality))
                FilterChip(
                  label: Text(l10n.addedBy(
                      trData(gained.quality), trData(gained.pattern))),
                  selected: true,
                  onSelected: null,
                ),
          ],
        ),
        TextField(
          controller: _otherController,
          decoration: InputDecoration(
            labelText: l10n.otherQualities,
            helperText: l10n.separateWithCommas,
          ),
          onChanged: (_) => setState(_setQualities),
        ),
      ],
    ];
  }
}

bool _sameQualities(List<String> a, List<String> b) =>
    a.length == b.length && a.every((quality) => hasQuality(b, quality));

int _number(String text, int fallback) {
  final value = int.tryParse(text.trim());
  return value == null || value < 0 ? fallback : value;
}

/// A dropdown over [options] that always offers "(none)" and whatever value
/// the item already has, so a custom or homebrew value never breaks it.
class _Choice extends StatelessWidget {
  final String label;
  final String? value;
  final List<String> options;
  final String? noneLabel;
  final ValueChanged<String?> onChanged;

  const _Choice({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.noneLabel,
  });

  @override
  Widget build(BuildContext context) {
    final current = value ?? '';
    return DropdownButtonFormField<String>(
      // Keyed by its value so a reset from the book shows at once.
      key: ValueKey('$label-$current'),
      value: current,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        DropdownMenuItem(
            value: '', child: Text(noneLabel ?? context.l10n.noneOption)),
        for (final option in {...options, current})
          if (option.isNotEmpty)
            DropdownMenuItem(value: option, child: Text(trData(option))),
      ],
      onChanged: (picked) => onChanged(picked ?? ''),
    );
  }
}

/// One grip's numbers (or the armor's), its own skill and its own
/// qualities. Beside each number, what it comes to with the patterns.
class _GripEditor extends StatelessWidget {
  final ItemEditorState state;
  final GripDraft grip;
  final Item result;

  /// What only this grip has once the patterns have had their say.
  final List<String> resultExtras;
  final List<String> skills;
  final VoidCallback onChanged;

  const _GripEditor({
    super.key,
    required this.state,
    required this.grip,
    required this.result,
    required this.resultExtras,
    required this.skills,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isWeapon = state.type == itemTypeWeapon;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isWeapon)
              Text(l10n.gripEditorLabel(trData(grip.grip)),
                  style: Theme.of(context).textTheme.titleSmall),
            // Four numbers to a row where there is room, two where four
            // would cut their labels short (German at phone width).
            LayoutBuilder(builder: (context, constraints) {
              final stats = ItemStat.of(state.type);
              final perRow = constraints.maxWidth < 440 ? 2 : stats.length;
              const gap = 8.0;
              final width =
                  (constraints.maxWidth - gap * (perRow - 1)) / perRow;
              return Wrap(
                spacing: gap,
                children: [
                  for (final stat in stats)
                    SizedBox(
                      width: width,
                      child: TextFormField(
                        initialValue: '${grip.stats[stat]}',
                        decoration: InputDecoration(
                          labelText: statLabel(l10n, stat),
                          helperText: result.stat(stat) == grip.stats[stat]
                              ? null
                              : l10n.nowValue('${result.stat(stat)}'),
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (value) {
                          grip.stats[stat] = _number(value, grip.stats[stat]!);
                          onChanged();
                        },
                      ),
                    ),
                ],
              );
            }),
            if (isWeapon && state.grips.length > 1)
              _Choice(
                label: l10n.colSkill,
                value: grip.skill,
                options: skills,
                noneLabel: l10n.sameAsWeapon,
                onChanged: (value) {
                  grip.skill = value == null || value.isEmpty ? null : value;
                  onChanged();
                },
              ),
            if (grip.extras.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                    [
                      l10n.gripAlso(grip.extras.map(trData).join(', ')),
                      // A pattern may take a grip's own quality away too.
                      if (!_sameQualities(grip.extras, resultExtras))
                        l10n.nowValue(resultExtras.isEmpty
                            ? l10n.noQualities
                            : resultExtras.map(trData).join(', ')),
                    ].join(' · '),
                    style: Theme.of(context).textTheme.bodySmall),
              ),
          ],
        ),
      ),
    );
  }
}

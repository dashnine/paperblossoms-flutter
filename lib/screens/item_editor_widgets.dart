import 'package:flutter/material.dart';

import '../character.dart';
import '../data_l10n.dart';
import '../derived_stats.dart';
import '../game_data.dart';
import '../game_data_models.dart';
import '../item_group.dart';
import '../item_pattern_text.dart';
import '../item_patterns.dart';
import '../l10n/l10n.dart';
import '../rules_constants.dart';
import '../theme.dart';
import '../widgets/picker_page.dart';
import 'item_editor_state.dart';

// The parts the item editor and the patterns page share. Both render one
// [ItemEditorState]; nothing here decides a rule.

/// How wide an item page's form grows. On a desktop window a form as wide
/// as the window puts a switch a metre from its label.
const itemPageMaxWidth = 720.0;

/// The scrolling body of an item page: [children] in a column no wider than
/// [itemPageMaxWidth], centred. Built whole rather than lazily (these forms
/// are short), so what is above the screen keeps its size and the page can
/// hold its place when something appears there.
class ItemPageBody extends StatelessWidget {
  final List<Widget> children;
  final ScrollController? controller;

  const ItemPageBody({super.key, required this.children, this.controller});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: itemPageMaxWidth),
          child: SingleChildScrollView(
            controller: controller,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      );
}

/// Shown instead of the editor while the stored numbers are not what the
/// patterns give today: nothing changes until the player picks one.
class OutOfDateNotice extends StatelessWidget {
  final ItemEditorState state;
  final VoidCallback onChanged;

  const OutOfDateNotice(
      {super.key, required this.state, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lost = state.lostPatterns;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.outOfDateTitle,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(l10n.outOfDateBody),
            if (lost.isNotEmpty)
              Text(l10n.outOfDateUpdateRemoves(lost.map(trData).join(', '))),
            Text(l10n.outOfDateKeepNote),
            if (lost.isNotEmpty)
              Text(l10n.outOfDateKeepLost(lost.map(trData).join(', '))),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () {
                    state.update();
                    onChanged();
                  },
                  child: Text(l10n.outOfDateUpdate),
                ),
                OutlinedButton(
                  onPressed: () {
                    state.keepNumbers();
                    onChanged();
                  },
                  child: Text(l10n.outOfDateKeep),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The patterns on the item being edited: what each one changed, the
/// worked-out / label-only switch, add and remove, and what they come to.
class PatternsSection extends StatelessWidget {
  final ItemEditorState state;

  /// Called after the state changed. [anchor] is the control that was
  /// used, when the page should hold it where it is (a switch).
  final void Function({BuildContext? anchor}) onChanged;

  /// On the edit page, where the switch sits a screen below the fields it
  /// changes the meaning of: say here too that they are base stats.
  final bool amongFields;

  const PatternsSection(
      {super.key,
      required this.state,
      required this.onChanged,
      this.amongFields = false});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final base = state.baseRows;
    final result = state.result;
    final patterns = state.resultGroup.patterns;
    final ability = twoPatternAbilities[state.type];
    final workedOut = [
      for (final pattern in patterns)
        if (pattern.isWorkedOut && pattern.data != null) pattern.data!
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (patterns.isEmpty) EmptyHint(l10n.noPatternsOnItem),
        for (final pattern in patterns)
          _PatternCard(
            pattern: pattern,
            // Switched on: what it does beside the others. A label: what
            // switching it on would do, so stats that already include the
            // pattern are not adjusted a second time unawares.
            effect: pattern.data == null
                ? ''
                : pattern.isWorkedOut
                    ? patternEffectOn(l10n, state.resultGroup, pattern)
                    : l10n.patternWouldApply(
                        patternEffect(l10n, result.first, pattern.data!)),
            onRemove: () {
              state.removePattern(pattern.name);
              onChanged();
            },
            onWorkedOut: (on, anchor) {
              state.setWorkedOut(pattern.name, on);
              onChanged(anchor: anchor);
            },
          ),
        if (patterns.length >= maxPatternsPerItem && ability != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(l10n.patternSecondNote(trData(ability)),
                style: Theme.of(context).textTheme.bodySmall),
          ),
        // What the patterns come to, cancellations included: one line, or
        // one per grip under a single heading.
        if ([
          for (var i = 0; i < base.length; i++)
            if (_total(l10n, i, base, result, workedOut) case final total
                when total.isNotEmpty)
              base.length > 1 ? '${trData(base[i].grip)}: $total' : total,
        ] case final totals when totals.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(l10n.withPatterns(
                totals.length > 1 ? '\n${totals.join('\n')}' : totals.single)),
          ),
        if (amongFields && workedOut.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(l10n.editingBaseStats,
                style: Theme.of(context).textTheme.bodySmall),
          ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.add),
            label: Text(l10n.addPattern),
            onPressed: () => _addPattern(context),
          ),
        ),
      ],
    );
  }

  String _total(AppLocalizations l10n, int i, List base, List result,
          List<ItemPattern> workedOut) =>
      describeChanges(l10n, [
        ...profileDifferences(profileOf(base[i]), profileOf(result[i])),
        for (final change in recomputeProfile(base[i], workedOut).changes)
          if (change is GainCancelled ||
              change is NotShown ||
              change is PartUnsupported)
            change,
      ]);

  /// Every pattern is offered: the ones made for this item first, the ones
  /// the character knows before the rest. An unusual choice gets one
  /// confirmation that says why, and can still be made.
  Future<void> _addPattern(BuildContext context) async {
    final l10n = context.l10n;
    final group = state.resultGroup;
    final base = state.baseRows.first;
    final known = knownPatterns(character).toSet();
    final onItem = {for (final pattern in group.patterns) pattern.name};
    final offered = [
      for (final pattern in gameData.itemPatterns)
        if (!onItem.contains(pattern.name)) pattern
    ];
    final picked = await pick<ItemPattern>(
      context,
      title: l10n.choosePattern,
      items: [
        for (final fits in [true, false])
          for (final isKnown in [true, false])
            for (final pattern in offered)
              if (patternFits(pattern, base) == fits &&
                  known.contains(pattern.name) == isKnown)
                pattern,
      ],
      labelOf: (pattern) => pattern.name,
      // One made for something else says so up front: the list has no
      // headings, and it is the reason the pick will ask to be confirmed.
      subtitleOf: (pattern) => [
        if (known.contains(pattern.name)) l10n.patternKnown,
        if (!patternFits(pattern, base))
          describeWarning(l10n, PatternWarning.notMadeForThis, pattern)
        else if (madeFor(l10n, pattern).isNotEmpty)
          l10n.patternMadeFor(madeFor(l10n, pattern)),
        patternEffect(l10n, base, pattern),
      ].join(' · '),
      // Its one-line description, or where the book says what it does.
      descriptionOf: (pattern) => patternRulesText(
          l10n, OwnedPattern(pattern.name, PatternMode.label),
          short: true),
    );
    if (picked == null || !context.mounted) return;
    var workedOut = true;
    final warnings = group.warningsFor(picked);
    if (warnings.isNotEmpty) {
      final choice = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.patternAddTitle(trData(picked.name))),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final warning in warnings)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(describeWarning(l10n, warning, picked)),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.patternAddAsLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.add),
            ),
          ],
        ),
      );
      if (choice == null) return;
      workedOut = choice;
    }
    state.addPattern(picked.name, workedOut: workedOut);
    onChanged();
  }
}

class _PatternCard extends StatelessWidget {
  final OwnedPattern pattern;
  final String effect;
  final VoidCallback onRemove;
  final void Function(bool on, BuildContext anchor) onWorkedOut;

  const _PatternCard({
    required this.pattern,
    required this.effect,
    required this.onRemove,
    required this.onWorkedOut,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = pattern.data;
    final small = Theme.of(context).textTheme.bodySmall;
    final shortDesc = gameData.shortDescFor(pattern.name);
    final description = gameData.descriptionFor(pattern.name);
    final builtIn = pattern.mode == PatternMode.builtIn;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(trData(pattern.name),
                      style: Theme.of(context).textTheme.titleSmall),
                ),
                if (builtIn)
                  const SizedBox(height: 40)
                else
                  IconButton(
                    tooltip: l10n.remove,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onRemove,
                  ),
              ],
            ),
            if (builtIn)
              Text(l10n.patternBuiltIn)
            else if (pattern.isWorkedOut)
              Text(effect)
            else ...[
              Text(l10n.patternLabelOnly),
              if (effect.isNotEmpty) Text(effect, style: small),
            ],
            if (data != null && madeFor(l10n, data).isNotEmpty)
              Text(l10n.patternMadeFor(madeFor(l10n, data)), style: small),
            // With a description imported, that is the rules text; without
            // one, at least where the book has it.
            if (description.isEmpty &&
                data != null &&
                situationalPointer(l10n, data).isNotEmpty)
              Text(situationalPointer(l10n, data), style: small),
            if (shortDesc.isNotEmpty) Text(shortDesc, style: small),
            if (description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(description),
              ),
            if (!builtIn && data != null)
              Row(
                children: [
                  Expanded(child: Text(l10n.patternAutoAdjust)),
                  Builder(
                    builder: (anchor) => Switch(
                      value: pattern.isWorkedOut,
                      onChanged: (on) => onWorkedOut(on, anchor),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// The Done / Add button pinned under an item page, where a thumb reaches
/// it without scrolling to the end of the form.
class PinnedAction extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const PinnedAction({super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: itemPageMaxWidth - 32),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: onPressed, child: Text(label)),
              ),
            ),
          ),
        ),
      );
}

import 'package:flutter/material.dart' hide Title;

import '../character.dart';
import '../data_l10n.dart';
import '../game_data.dart';
import '../game_data_models.dart';
import '../helpers.dart';
import '../hor_controller.dart';
import '../l10n/l10n.dart';
import '../rules_constants.dart';
import '../shadow_brand.dart';
import '../title_effects.dart';
import '../widgets/picker_page.dart';
import 'shadow_brand_flows.dart';

String _attributeLabel(AppLocalizations l10n, String attribute) =>
    switch (attribute.toLowerCase()) {
      'honor' => l10n.honor,
      'glory' => l10n.glory,
      _ => l10n.statusLabel,
    };

/// One honor/glory/status award as the books print it: "Status +10, to a
/// minimum of 45".
String awardLabel(AppLocalizations l10n, SocialAward award) {
  final attribute = _attributeLabel(l10n, award.awardAttribute);
  final constraint = award.constraint;
  int bound(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
  if (constraint?.type == 'equals') {
    return l10n.awardSetTo(attribute, bound(constraint!.value));
  }
  final amount = award.baseAward < 0
      ? '−${-award.baseAward}'
      : '+${award.baseAward}';
  final base = l10n.awardAmount(attribute, amount);
  if (constraint == null) return base;
  switch (constraint.type) {
    case 'min':
      return l10n.awardToMin(base, bound(constraint.value));
    case 'max':
      return l10n.awardToMax(base, bound(constraint.value));
    case 'between':
      final range = constraint.range;
      return range == null
          ? base
          : l10n.awardBetween(base, range.low, range.high);
    default:
      return base;
  }
}

/// All of [title]'s awards on one line, or '' when it has none.
String titleAwardsLabel(AppLocalizations l10n, Title title) =>
    effectiveAwards(title).map((a) => awardLabel(l10n, a)).join('; ');

String _changesLabel(
        AppLocalizations l10n, Map<String, ({int from, int to})> changes) =>
    [
      for (final e in changes.entries)
        l10n.awardChange(_attributeLabel(l10n, e.key), e.value.from, e.value.to)
    ].join(', ');

/// Picks a new title for the character and applies its immediate effects:
/// the trait some titles grant (see [titleGrants]), the techniques Kagenari
/// Master teaches, and — for Shadow Branded — the shadow brand, committed
/// together with the title so backing out of the brand adds nothing. The
/// title's honor/glory/status award is shown and offered, never applied
/// silently. Ends in a snackbar with Undo. Returns true if a title was added.
Future<bool> addTitleFlow(BuildContext context) async {
  final campaignTitles = {for (final t in gameData.hor.titles) t.name};
  final options = [
    for (final title in gameData.titles)
      if (!character.titles.contains(title.name)) title,
    // Campaign titles are pickable when the mode is on OR the character
    // itself was built under HoR rules — a saved HoR character keeps its
    // campaign options even in a toggle-off session. (Re-adding one
    // post-creation does not re-apply its Status 40.)
    if (horController.value || character.hor)
      for (final title in gameData.hor.titles)
        if (!character.titles.contains(title.name)) title,
  ];
  final choice = await pick<Title>(
    context,
    title: context.l10n.addTitleTitle,
    items: options,
    labelOf: (title) => title.name,
    subtitleOf: (title) => [
      context.l10n.xpAmount(title.xpToCompletion),
      if (title.titleAbility.isNotEmpty) trData(title.titleAbility),
      if (!campaignTitles.contains(title.name) &&
          titleAwardsLabel(context.l10n, title).isNotEmpty)
        titleAwardsLabel(context.l10n, title),
    ].join(' · '),
    descriptionOf: (title) => gameData.shortDescFor(title.titleAbility),
  );
  if (choice == null || !context.mounted) return false;
  final l10n = context.l10n;

  // Shadow Branded brands the character (Hand of Secrets p. 143). Settle
  // the brand first, so that declining it leaves no title behind.
  BrandGainPlan? brandPlan;
  final wasBranded = character.shadowBrand;
  if (choice.name == titleShadowBranded && !wasBranded) {
    brandPlan = await planShadowBrand(context);
    if (!context.mounted) return false;
    if (brandPlan == null) {
      showMessage(context, l10n.titleNotAdded(trData(choice.name)));
      return false;
    }
  }

  final snapshot = BrandSnapshot.of(character);
  final trait = titleGrants[choice.name];
  final gainsTrait = trait != null && !character.advDisadv.contains(trait);
  final learned = titleTechniquesToGrant(character, choice.name);
  applyTitle(character, choice);
  final lines = <String>[
    l10n.titleAddedName(trData(choice.name)),
    if (gainsTrait) l10n.titleGainedTrait(trData(trait)),
    if (learned.isNotEmpty)
      l10n.titleLearnedFree(learned.map(trData).join(', ')),
    if (brandPlan != null) brandPlan.commit(context),
    if (choice.name == titleShadowBranded && wasBranded)
      l10n.shadowBrandAlready,
  ];

  // The award. Campaign titles are left out: their Status is set by the
  // campaign rules at creation.
  final changes = campaignTitles.contains(choice.name)
      ? const <String, ({int from, int to})>{}
      : titleAwardChanges(character, choice);
  if (changes.isNotEmpty) {
    final apply = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(trData(choice.name)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(lines.join(' ')),
              const SizedBox(height: 12),
              Text(l10n.titleAwardLabel(titleAwardsLabel(l10n, choice)),
                  style: Theme.of(context).textTheme.titleSmall),
              Text(_changesLabel(l10n, changes)),
              const SizedBox(height: 12),
              Text(l10n.titleAwardPrompt,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.notNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.applyAward),
          ),
        ],
      ),
    );
    if (apply == true) {
      final applied = applyTitleAwards(character, choice);
      lines.add(l10n.awardApplied(_changesLabel(l10n, applied)));
    }
  }

  if (context.mounted) {
    // Titles have no remove button: this Undo is the way back from a title
    // added by mistake, and it reverts everything the title brought.
    showUndoSnackBar(context, lines.join(' '), snapshot);
  }
  return true;
}

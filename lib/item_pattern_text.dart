// The words for what a pattern did to an item. The one place a
// [ProfileChange] becomes text: the Equipment tab, the item editor, the
// pattern picker, the book check and both printed sheets all call these, so
// a change reads the same everywhere and a new kind of change is worded
// once.

import 'data_l10n.dart';
import 'game_data.dart';
import 'game_data_models.dart';
import 'item.dart';
import 'item_group.dart';
import 'item_patterns.dart';
import 'item_profile.dart';
import 'l10n/app_localizations.dart';

String statLabel(AppLocalizations l10n, ItemStat stat) => switch (stat) {
      ItemStat.rangeMin => l10n.minRange,
      ItemStat.rangeMax => l10n.maxRange,
      ItemStat.damage => l10n.damageLabel,
      ItemStat.deadliness => l10n.deadlinessLabel,
      ItemStat.physicalResistance => l10n.colPhysical,
      ItemStat.supernaturalResistance => l10n.colSupernatural,
    };

String _signed(int amount) => amount > 0 ? '+$amount' : '−${-amount}';

/// A pattern's change reads as what it adds ("Deadliness +1"); a difference
/// that is nobody's doing reads as from and to ("Deadliness 5 → 6").
String _number(ProfileChange change, String label, int from, int to) =>
    change.pattern.isEmpty
        ? '$label $from → $to'
        : '$label ${_signed(to - from)}';

String describeChange(AppLocalizations l10n, ProfileChange change) =>
    switch (change) {
      StatChange() =>
        _number(change, statLabel(l10n, change.stat), change.from, change.to),
      RarityChange() =>
        _number(change, l10n.rarityLabel, change.from, change.to),
      PriceChange() =>
        '${l10n.priceLabel} ${change.from} → ${change.to} ${change.unit}',
      SkillChange() =>
        '${l10n.colSkill} ${trData(change.from)} → ${trData(change.to)}',
      QualityGained() => l10n.changeGains(trData(change.quality)),
      QualityLost() => l10n.changeLoses(trData(change.quality)),
      GainCancelled() =>
        l10n.changeCancelled(trData(change.quality), trData(change.by)),
      NotShown() => l10n.changeNotShown(
          '${statLabel(l10n, change.stat)} ${_signed(change.amount)}'),
      PartUnsupported() => l10n.warnPartlyUnsupported,
    };

String describeChanges(AppLocalizations l10n, Iterable<ProfileChange> changes) =>
    changes.map((change) => describeChange(l10n, change)).join(', ');

/// What [pattern] does to [base] on its own, or that it changes no number.
String patternEffect(AppLocalizations l10n, Item base, ItemPattern pattern) {
  final changes = recomputeProfile(base, [pattern]).changes;
  return changes.isEmpty
      ? l10n.patternNoChange
      : describeChanges(l10n, changes);
}

/// What the book makes [pattern] for ("bladed weapons"), or '' when the
/// data does not say.
String madeFor(AppLocalizations l10n, ItemPattern pattern) =>
    switch (pattern.kind) {
      PatternKind.bladedWeapon => l10n.madeForBladed,
      PatternKind.bluntWeapon => l10n.madeForBlunt,
      PatternKind.polearm => l10n.madeForPolearm,
      PatternKind.bow => l10n.madeForBow,
      PatternKind.weapon => l10n.madeForWeapon,
      PatternKind.armor => l10n.madeForArmor,
      PatternKind.weaponOrArmor => l10n.madeForWeaponOrArmor,
      PatternKind.blastingPowder => l10n.madeForBlastingPowder,
      PatternKind.parchment => l10n.madeForParchment,
      PatternKind.anyItem => l10n.madeForAnyItem,
      PatternKind.other => trData(pattern.madeForLabel),
    };

String describeWarning(
        AppLocalizations l10n, PatternWarning warning, ItemPattern pattern) =>
    switch (warning) {
      PatternWarning.notMadeForThis => madeFor(l10n, pattern).isEmpty
          ? l10n.warnNotMadeForPlain
          : l10n.warnNotMadeFor(madeFor(l10n, pattern)),
      PatternWarning.moreThanTwo => l10n.warnMoreThanTwo,
      PatternWarning.partlyNotShown => l10n.warnPartlyNotShown,
      PatternWarning.partlyUnsupported => l10n.warnPartlyUnsupported,
    };

/// What [pattern] does on the item [group], beside the other patterns that
/// adjust it: its own changes out of all of them together, so a quality
/// another pattern keeps it from adding reads as cancelled, not as gained.
String patternEffectOn(
    AppLocalizations l10n, ItemGroup group, OwnedPattern pattern) {
  final changes = recomputeProfile(group.baseRows.first, [
    for (final other in group.patterns)
      if (other.isWorkedOut && other.data != null) other.data!
  ]).changes.where((change) => change.pattern == pattern.name);
  return changes.isEmpty
      ? l10n.patternNoChange
      : describeChanges(l10n, changes);
}

/// The line a card or a sheet gives [pattern] on [group]: "Kakita Pattern:
/// Deadliness +1, Rarity +4". A label says it is one; a built-in pattern is
/// just its name.
String patternLine(
    AppLocalizations l10n, ItemGroup group, OwnedPattern pattern) {
  if (pattern.isWorkedOut && pattern.data != null) {
    return '${trData(pattern.name)}: ${patternEffectOn(l10n, group, pattern)}';
  }
  // A label says so: it is why the stats beside it are not the pattern's.
  return pattern.mode == PatternMode.label
      ? l10n.patternLabelSuffix(trData(pattern.name))
      : trData(pattern.name);
}

/// What to read about a pattern at the table: its description as the
/// player imported it ([short] for the one-line form where space is tight),
/// or, with none imported, where the book says what it does in play. ''
/// when there is neither.
String patternRulesText(AppLocalizations l10n, OwnedPattern pattern,
    {bool short = false}) {
  final brief = gameData.shortDescFor(pattern.name);
  final full = gameData.descriptionFor(pattern.name);
  final text = short
      ? (brief.isNotEmpty ? brief : full)
      : (full.isNotEmpty ? full : brief);
  if (text.isNotEmpty) return text;
  final data = pattern.data;
  return data == null ? '' : situationalPointer(l10n, data);
}

/// Where the book describes what [pattern] does in play, when it does
/// something no profile shows; '' otherwise.
String situationalPointer(AppLocalizations l10n, ItemPattern pattern) =>
    pattern.situational && pattern.reference.book.isNotEmpty
        ? l10n.patternSituational('${pattern.reference}')
        : '';

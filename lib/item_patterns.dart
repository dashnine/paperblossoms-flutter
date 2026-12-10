// Item patterns on items (Shadowlands p. 109; Path of Waves p. 116; Fields of
// Victory p. 93; Hand of Secrets p. 99): what a pattern does to one row's
// profile, and whether it was made for that row. Pure rules, no Flutter
// imports. What a whole owned item carries is lib/item_group.dart.
//
// Invariants every function here keeps:
//  * Nothing is decided by a pattern's name. A pattern is its data
//    ([ItemPattern.appliesTo], [ItemPattern.effects]); the engine is one
//    switch over [PatternEffect].
//  * The result never depends on the order of the patterns. Every condition
//    reads the row as it was before any pattern; removals come first; each
//    gain is judged against that same row; numbers are summed, then floored
//    once.
//  * Nothing is mutated. [recomputeProfile] returns a new profile and the
//    list of what happened, which is the only source for every sentence the
//    app writes about a pattern.

import 'dart:math';

import 'game_data.dart';
import 'game_data_models.dart';
import 'item.dart';
import 'item_profile.dart';

/// Whether [quality], found among [item]'s qualities, is the name of a
/// pattern the item is made in rather than a quality. The original app kept
/// a pattern's name in the qualities list and so does the save file, which
/// is what lets an older build show and keep it.
bool isPatternName(Item item, String quality) =>
    gameData.itemPatternByName(quality) != null ||
    (item.patternBase?.applied.contains(quality) ?? false);

/// The item's qualities proper, in the order held.
List<String> realQualities(Item item) =>
    [for (final q in item.qualities) if (!isPatternName(item, q)) q];

/// The patterns named on the item, each once, in the order held.
List<String> patternNamesOn(Item item) {
  final seen = <String>{};
  return [
    for (final q in item.qualities)
      if (isPatternName(item, q) && seen.add(q)) q
  ];
}

/// What [item] reads on the sheet, pattern names left out.
ItemProfile profileOf(Item item) => ItemProfile(
      stats: {for (final stat in ItemStat.values) stat: item.stat(stat)},
      qualities: realQualities(item),
      skill: item.skill,
      price: item.price,
      unit: item.unit,
      rarity: item.rarity,
    );

/// A copy of [item] reading [profile], carrying [patternNames] after its
/// qualities.
Item withProfile(Item item, ItemProfile profile,
    {List<String> patternNames = const [], PatternBase? patternBase}) {
  final copy = item.copy()
    ..qualities = [...profile.qualities, ...patternNames]
    ..skill = profile.skill
    ..price = profile.price
    ..unit = profile.unit
    ..rarity = profile.rarity
    ..patternBase = patternBase;
  for (final stat in ItemStat.values) {
    copy.setStat(stat, profile[stat]);
  }
  return copy;
}

/// Whether [matcher] accepts [row], a row as it was before any pattern.
///
/// With [anyKind] the alternatives (category, named item, "has any of") are
/// waved through: a custom item has no category to be judged by, so it is
/// taken at its type. A range on a number the row's type does not have
/// never matches.
bool matcherAccepts(ItemMatcher matcher, Item row, {bool anyKind = false}) {
  if (matcher.types.isNotEmpty && !matcher.types.contains(row.type)) {
    return false;
  }
  if (matcher.except.contains(row.bookName)) return false;
  final qualities = realQualities(row);
  if (!matcher.has.every((q) => hasQuality(qualities, q))) return false;
  if (matcher.lacks.any((q) => hasQuality(qualities, q))) return false;
  for (final MapEntry(key: stat, value: range) in matcher.stats.entries) {
    if (stat.itemType != row.type) return false;
    final value = row.stat(stat);
    if (range.min != null && value < range.min!) return false;
    if (range.max != null && value > range.max!) return false;
  }
  final hasAlternatives = matcher.categories.isNotEmpty ||
      matcher.items.isNotEmpty ||
      matcher.hasAny.isNotEmpty;
  if (!hasAlternatives || anyKind) return true;
  return matcher.categories.contains(row.category) ||
      matcher.items.contains(row.bookName) ||
      matcher.hasAny.any((q) => hasQuality(qualities, q));
}

/// Whether [row] is a book item — under its own name or one the player
/// gave it — rather than one the player made up.
bool isBookItem(Item row) => gameData.hasItem(row.type, row.bookName);

/// Whether [pattern] was made for [row] (a base row). Advice, never a gate:
/// the books say what each pattern is for, and a GM may rule otherwise.
bool patternFits(ItemPattern pattern, Item row) =>
    matcherAccepts(pattern.appliesTo, row, anyKind: !isBookItem(row));

/// One thing that happened, or could not happen, to a row's profile.
/// [pattern] names the pattern responsible; it is empty for a difference
/// that is not a pattern's doing (an item against its book entry). The text
/// for each is in lib/item_pattern_text.dart, the one place that words them.
sealed class ProfileChange {
  final String pattern;
  const ProfileChange(this.pattern);
}

final class StatChange extends ProfileChange {
  final ItemStat stat;
  final int from;
  final int to;
  const StatChange(super.pattern, this.stat, this.from, this.to);
}

final class RarityChange extends ProfileChange {
  final int from;
  final int to;
  const RarityChange(super.pattern, this.from, this.to);
}

final class PriceChange extends ProfileChange {
  final int from;
  final int to;
  final String unit;
  const PriceChange(super.pattern, this.from, this.to, this.unit);
}

final class SkillChange extends ProfileChange {
  final String from;
  final String to;
  const SkillChange(super.pattern, this.from, this.to);
}

final class QualityGained extends ProfileChange {
  final String quality;
  const QualityGained(super.pattern, this.quality);
}

final class QualityLost extends ProfileChange {
  final String quality;
  const QualityLost(super.pattern, this.quality);
}

/// [quality] was not gained because of [by]: the quality it cannot share an
/// item with (Core p. 241), or the pattern that says the item can never
/// gain it.
final class GainCancelled extends ProfileChange {
  final String quality;
  final String by;
  const GainCancelled(super.pattern, this.quality, this.by);
}

/// The pattern changes a number this kind of item does not have (deadliness
/// on a personal effect). Not applied; the player is told to apply it.
final class NotShown extends ProfileChange {
  final ItemStat stat;
  final int amount;
  const NotShown(super.pattern, this.stat, this.amount);
}

/// Part of the pattern was written for a newer build than this one.
final class PartUnsupported extends ProfileChange {
  const PartUnsupported(super.pattern);
}

typedef PatternResult = ({ItemProfile profile, List<ProfileChange> changes});

/// [base] — a row as it was before any pattern — made in [patterns].
PatternResult recomputeProfile(Item base, List<ItemPattern> patterns) {
  final before = profileOf(base);
  final changes = <ProfileChange>[];
  final effects = <(ItemPattern, PatternEffect)>[];
  for (final pattern in patterns) {
    if (pattern.partlyUnsupported) changes.add(PartUnsupported(pattern.name));
    for (final effect in pattern.effects) {
      if (matcherAccepts(effect.when, base)) effects.add((pattern, effect));
    }
  }

  // Removals first, so no gain is judged against a quality on its way out.
  var held = [...before.qualities];
  final banned = <String, String>{}; // quality key -> the pattern banning it
  final gains = <String, (String, String)>{}; // key -> (quality, pattern)
  final statSums = <ItemStat, int>{};
  var price = before.price;
  for (final (pattern, effect) in effects) {
    switch (effect) {
      case LoseQualities():
        for (final quality in effect.qualities) {
          if (hasQuality(held, quality)) {
            held = withoutQuality(held, quality);
            changes.add(QualityLost(pattern.name, quality));
          }
          if (effect.never) banned[qualityKey(quality)] = pattern.name;
        }
      case GainQualities():
        for (final quality in effect.qualities) {
          gains.putIfAbsent(qualityKey(quality), () => (quality, pattern.name));
        }
      case AddStats():
        for (final MapEntry(key: stat, value: amount)
            in effect.amounts.entries) {
          if (stat.itemType != base.type) {
            changes.add(NotShown(pattern.name, stat, amount));
            continue;
          }
          statSums[stat] = (statSums[stat] ?? 0) + amount;
          // What this pattern does to the number on its own, floor
          // included: taking 1 from a 0 is no change to report.
          final to = max(0, before[stat] + amount);
          if (to != before[stat]) {
            changes.add(StatChange(pattern.name, stat, before[stat], to));
          }
        }
      case ChangePrice():
        final scaled = price * effect.multiply;
        final next = effect.roundUp ? scaled.ceil() : scaled.round();
        if (next != price) {
          changes.add(PriceChange(pattern.name, price, next, before.unit));
        }
        price = next;
      case UnsupportedEffect():
        break;
    }
  }

  // Every gain against the same row: the one left after the removals.
  final afterRemovals = [...held];
  final wanted = {
    for (final MapEntry(:key, :value) in gains.entries)
      if (!banned.containsKey(key)) key: value.$1,
  };
  for (final MapEntry(:key, value: (quality, pattern)) in gains.entries) {
    final ban = banned[key];
    if (ban != null) {
      changes.add(GainCancelled(pattern, quality, ban));
      continue;
    }
    if (hasQuality(afterRemovals, quality)) continue;
    final opposed = opposedTo(quality);
    final present =
        opposed.where((q) => hasQuality(afterRemovals, q)).firstOrNull;
    if (present != null) {
      // Core p. 241: it loses the other instead of gaining this one.
      if (hasQuality(held, present)) {
        held = withoutQuality(held, present);
        changes.add(QualityLost(pattern, present));
      }
      changes.add(GainCancelled(pattern, quality, present));
      continue;
    }
    final rival = opposed
        .where((q) => wanted.containsKey(qualityKey(q)))
        .map((q) => wanted[qualityKey(q)]!)
        .firstOrNull;
    if (rival != null) {
      changes.add(GainCancelled(pattern, quality, rival));
      continue;
    }
    held.add(quality);
    changes.add(QualityGained(pattern, quality));
  }

  // Rarity: 0 means the book lists none, and stays 0.
  var rarity = before.rarity;
  if (rarity != 0) {
    var floor = 0;
    for (final pattern in patterns) {
      if (pattern.rarityMin > floor) floor = pattern.rarityMin;
      rarity += pattern.rarityModifier;
    }
    if (rarity < floor) rarity = floor;
    for (final pattern in patterns) {
      // A lone pattern reports what it really did, floor included.
      final to = patterns.length == 1
          ? rarity
          : before.rarity + pattern.rarityModifier;
      if (to != before.rarity) {
        changes.add(RarityChange(pattern.name, before.rarity, to));
      }
    }
  }

  return (
    profile: before.copyWith(
      stats: {
        for (final MapEntry(key: stat, value: sum) in statSums.entries)
          stat: max(0, before[stat] + sum),
      },
      qualities: held,
      price: price,
      rarity: rarity,
    ),
    changes: changes,
  );
}

/// How [to] differs from [from], as changes no pattern made: what resetting
/// an item to its book entry would do.
List<ProfileChange> profileDifferences(ItemProfile from, ItemProfile to) => [
      if (from.skill != to.skill) SkillChange('', from.skill, to.skill),
      for (final stat in ItemStat.values)
        if (from[stat] != to[stat]) StatChange('', stat, from[stat], to[stat]),
      for (final quality in to.qualities)
        if (!hasQuality(from.qualities, quality)) QualityGained('', quality),
      for (final quality in from.qualities)
        if (!hasQuality(to.qualities, quality)) QualityLost('', quality),
      if (from.price != to.price || from.unit != to.unit)
        PriceChange('', from.price, to.price, to.unit),
      if (from.rarity != to.rarity) RarityChange('', from.rarity, to.rarity),
    ];

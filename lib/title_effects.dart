// What taking a title does at once, beyond opening its advancement track:
// the trait or techniques some titles grant, and the honor/glory/status
// award most of them carry. Pure rules, no Flutter imports.

import 'advance.dart';
import 'character.dart';
import 'derived_stats.dart';
import 'game_data_models.dart';
import 'rules_constants.dart';

/// The techniques a title teaches at once that the character does not
/// already know (Kagenari Master: Cloak of Night and Summon Fog).
List<String> titleTechniquesToGrant(Character c, String title) => [
      for (final name in titleTechniqueGrants[title] ?? const <String>[])
        if (!alreadyLearned(c, name)) name
    ];

/// Adds [title] to the character with its immediate effects: the trait it
/// grants, if not already held, and each technique it teaches, as a cost-0
/// advance on a track named after the title — no XP is spent and no rank or
/// title credit is earned, and the row is visible and removable like any
/// other. The honor/glory/status award is NOT applied here: it is the
/// player's to apply ([applyTitleAwards]).
void applyTitle(Character c, Title title) {
  if (c.titles.contains(title.name)) return;
  final techniques = titleTechniquesToGrant(c, title.name);
  c.titles.add(title.name);
  final trait = titleGrants[title.name];
  if (trait != null && !c.advDisadv.contains(trait)) c.advDisadv.add(trait);
  for (final name in techniques) {
    c.advanceStack.add(Advance(
      type: advanceTypeTechnique,
      name: name,
      track: title.name,
      cost: 0,
    ));
  }
  c.touch();
}

/// Whether [award] changes anything at all (upstream writes "status +0"
/// rows for titles with no award).
bool awardHasEffect(SocialAward award) =>
    award.baseAward != 0 || award.constraint != null;

/// The awards of [title] worth showing and applying.
List<SocialAward> effectiveAwards(Title title) =>
    [for (final a in title.socialAwards) if (awardHasEffect(a)) a];

/// [current] after [award]. The printed forms are "+10, to a minimum of 45"
/// (a floor: raised to at least 45), "+5, to a maximum of 40" (a ceiling on
/// what the award can reach — a value already above it is left alone), and
/// their mirror images for penalties; `equals` sets the value outright and
/// `between` clamps to a range. The result stays within 0-100.
int awardedValue(int current, SocialAward award) =>
    _awardedValue(current, award).clamp(0, 100);

int _awardedValue(int current, SocialAward award) {
  final raw = current + award.baseAward;
  final constraint = award.constraint;
  if (constraint == null) return raw;
  int bound(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
  switch (constraint.type) {
    case 'equals':
      return bound(constraint.value);
    case 'min':
      final floor = bound(constraint.value);
      if (award.baseAward < 0) {
        // A penalty that stops at the floor; it never raises a lower value.
        return current <= floor ? current : (raw < floor ? floor : raw);
      }
      return raw < floor ? floor : raw;
    case 'max':
      final ceiling = bound(constraint.value);
      if (award.baseAward < 0) return raw > ceiling ? ceiling : raw;
      // A gain that stops at the ceiling; it never lowers a higher value.
      return current >= ceiling ? current : (raw > ceiling ? ceiling : raw);
    case 'between':
      final range = constraint.range;
      return range == null ? raw : raw.clamp(range.low, range.high);
    default:
      return raw;
  }
}

int _stat(Character c, String attribute) => switch (attribute.toLowerCase()) {
      'honor' => c.honor,
      'glory' => c.glory,
      'status' => c.status,
      _ => 0,
    };

/// What applying [title]'s awards would change: attribute → (from, to),
/// only for attributes whose value actually moves.
Map<String, ({int from, int to})> titleAwardChanges(Character c, Title title) {
  final values = <String, int>{};
  final out = <String, ({int from, int to})>{};
  for (final award in effectiveAwards(title)) {
    final key = award.awardAttribute.toLowerCase();
    final from = _stat(c, key);
    final to = awardedValue(values[key] ?? from, award);
    values[key] = to;
    if (to != from) {
      out[key] = (from: from, to: to);
    } else {
      out.remove(key);
    }
  }
  return out;
}

/// Applies [title]'s honor/glory/status awards. Returns what changed.
Map<String, ({int from, int to})> applyTitleAwards(Character c, Title title) {
  final changes = titleAwardChanges(c, title);
  for (final entry in changes.entries) {
    switch (entry.key) {
      case 'honor':
        c.honor = entry.value.to;
      case 'glory':
        c.glory = entry.value.to;
      case 'status':
        c.status = entry.value.to;
    }
  }
  if (changes.isNotEmpty) c.touch();
  return changes;
}

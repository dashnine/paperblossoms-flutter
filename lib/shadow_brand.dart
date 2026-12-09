// Shadow brands (Hand of Secrets pp. 106-109): gaining and losing the brand,
// the inversions that come and go with it, and what a purchase or a refund
// does to school rank and title progress. Pure rules, no Flutter imports.
//
// Two invariants every function here keeps:
//  * XP is never moved by gaining, losing or restoring a brand. A lost
//    inversion's advance row is retyped to [advanceTypeLostTechnique], not
//    deleted, so the XP stays spent and keeps counting where it sat in the
//    purchase order; only deleting a row refunds anything.
//  * Nothing is destroyed. Every lost technique stays on record as a row
//    that can be restored later, one at a time or all at once.

import 'dart:math';

import 'advance.dart';
import 'character.dart';
import 'derived_stats.dart';
import 'game_data.dart';
import 'game_data_models.dart';
import 'rules_constants.dart';

/// Why a brand is being removed. The book knows only the first; the other
/// two are the GM's call and a slip of the finger.
enum BrandLossReason {
  /// Hand of Secrets p. 107: every inversion is lost and the character
  /// suffers a critical strike of severity 10 + the inversions lost.
  lostInPlay,

  /// The GM waives the penalty: the brand goes, the inversions stay.
  waived,

  /// The brand was recorded by mistake: it goes, with its free inversion.
  mistake,
}

bool _isInversion(String techniqueName) =>
    gameData.techniqueByName(techniqueName)?.category == categoryInversions;

/// The inversions the character knows, in the order learned (creation
/// techniques first), each once.
List<String> knownInversions(Character c) {
  final seen = <String>{};
  return [
    for (final name in knownTechniques(c))
      if (_isInversion(name) && seen.add(name)) name
  ];
}

/// Rank 1 inversions the character does not know: the choices for the free
/// inversion a new brand teaches (p. 106).
List<Technique> freeInversionChoices(Character c) => [
      for (final tech in gameData.techniquesByGroup(categoryInversions,
          minRank: 1, maxRank: 1))
        if (!alreadyLearned(c, tech.name)) tech
    ];

/// Severity of the critical strike suffered when the brand is lost in play:
/// 10 plus the number of inversions lost with it (p. 107).
int brandLossSeverity(Character c) => 10 + knownInversions(c).length;

/// The highest inversion rank a branded character may buy right now: school
/// rank, as for any category open to the character.
int inversionRankCap(Character c) => min(recalcRank(c).rank, 5);

/// Lost-technique rows, oldest first.
List<Advance> lostTechniques(Character c) =>
    [for (final a in c.advanceStack) if (a.isLostTechnique) a];

/// Whether the character has borne a brand before: lost inversions on
/// record, or the free inversion of an earlier brand still on the list.
bool hasPreviousBrand(Character c) =>
    !c.shadowBrand &&
    c.advanceStack.any((a) =>
        a.isLostTechnique || (a.isTechnique && a.track == trackShadowBrand));

/// Brands the character, teaching [freeInversion] at no cost when given
/// (and not already known). A character who is already branded gains
/// nothing — in particular no second free inversion. Returns whether the
/// brand was gained.
bool gainShadowBrand(Character c, {String? freeInversion}) {
  if (c.shadowBrand) return false;
  c.shadowBrand = true;
  if (freeInversion != null &&
      freeInversion.isNotEmpty &&
      !alreadyLearned(c, freeInversion)) {
    c.advanceStack.add(Advance(
      type: advanceTypeTechnique,
      name: freeInversion,
      track: trackShadowBrand,
      cost: 0,
    ));
  }
  c.touch();
  return true;
}

/// Removes the brand for [reason] and returns the number of inversions lost
/// with it (0 unless it was lost in play).
///
/// Lost in play: every inversion becomes a lost-technique row. Purchased and
/// free rows are retyped in place; inversions learned at creation (an
/// Ishiken's starting technique, a heritage pick) have no row, so they move
/// out of the creation list into a cost-0 row on [trackStartingTechnique].
int loseShadowBrand(Character c, BrandLossReason reason) {
  if (!c.shadowBrand) return 0;
  c.shadowBrand = false;
  var lost = 0;
  switch (reason) {
    case BrandLossReason.lostInPlay:
      lost = knownInversions(c).length;
      for (final advance in c.advanceStack) {
        if (advance.isTechnique && _isInversion(advance.name)) {
          advance.type = advanceTypeLostTechnique;
        }
      }
      final fromCreation = [
        for (final name in c.techniques)
          if (_isInversion(name)) name
      ];
      for (final name in fromCreation) {
        c.techniques.remove(name);
        c.advanceStack.add(Advance(
          type: advanceTypeLostTechnique,
          name: name,
          track: trackStartingTechnique,
          cost: 0,
        ));
      }
    case BrandLossReason.waived:
      break;
    case BrandLossReason.mistake:
      // The brand's own free inversion goes with it; anything paid for
      // stays on the list, where deleting it refunds its XP as usual.
      final index = c.advanceStack.lastIndexWhere((a) =>
          a.isTechnique && a.track == trackShadowBrand && a.cost == 0);
      if (index >= 0) c.advanceStack.removeAt(index);
  }
  c.touch();
  return lost;
}

/// The later purchase of a technique that is also on record as [lost]: the
/// character bought it again after losing it. Null when there is none.
Advance? rebuyOf(Character c, Advance lost) {
  final from = c.advanceStack.indexWhere((a) => identical(a, lost));
  if (from < 0) return null;
  // Only rows after [lost] in the purchase order: an earlier row of the
  // same name is the original, not a re-purchase.
  for (var i = c.advanceStack.length - 1; i > from; i--) {
    final advance = c.advanceStack[i];
    if (advance.isTechnique && advance.name == lost.name) return advance;
  }
  return null;
}

/// Gives [lost] back (the GM lets the character keep or regain it). Works
/// with or without a brand. XP-neutral: the row never stopped counting.
///
/// If the technique was bought again in the meantime, nothing happens and
/// false is returned — unless [replaceRebuy], in which case the NEWER
/// purchase is removed (its XP refunded) and the original restored in
/// place. Never the other way round: the original has counted toward rank
/// and title since it was bought, so everything bought after it is judged
/// exactly as before, and only the duplicate's credit comes off the end.
bool restoreLostTechnique(Character c, Advance lost,
    {bool replaceRebuy = false}) {
  if (!lost.isLostTechnique || !c.advanceStack.contains(lost)) return false;
  if (alreadyLearned(c, lost.name)) {
    final rebuy = rebuyOf(c, lost);
    if (!replaceRebuy || rebuy == null) return false;
    c.advanceStack.remove(rebuy);
  }
  if (lost.track == trackStartingTechnique && lost.cost == 0) {
    // It came from creation: put it back where it lived.
    c.advanceStack.remove(lost);
    c.techniques.add(lost.name);
  } else {
    lost.type = advanceTypeTechnique;
  }
  c.touch();
  return true;
}

/// Puts a lost brand back with everything it took: the brand is restored and
/// so is every lost technique, with no new free inversion (the undo of a
/// loss, sessions later). Techniques bought again in the meantime are left
/// alone and reported in `skipped`; they stay individually restorable.
({int restored, List<String> skipped}) restoreShadowBrand(Character c) {
  c.shadowBrand = true;
  var restored = 0;
  final skipped = <String>[];
  for (final lost in lostTechniques(c)) {
    if (restoreLostTechnique(c, lost)) {
      restored++;
    } else {
      skipped.add(lost.name);
    }
  }
  c.touch();
  return (restored: restored, skipped: skipped);
}

/// Unstable Imprint (p. 107): which of [count] known inversions occurs when
/// a branded character becomes Compromised. Zero-based.
int rollImprint(int count, Random rng) => rng.nextInt(count);

/// Where the XP of a purchase would count.
enum CreditTarget {
  /// Toward the next school rank (Curriculum track).
  schoolRank,

  /// Toward the title in progress (Title track).
  title,

  /// Title track with no title in progress: the XP is spent and counts
  /// toward nothing.
  nowhere,

  /// A free advance: nothing is spent.
  free,
}

class AdvanceCredit {
  final CreditTarget target;

  /// Whether the curriculum (at the current rank) or the title's track lists
  /// the advance; unlisted purchases count half.
  final bool listed;

  /// XP that would count toward [target].
  final int counted;

  /// Current school rank ([CreditTarget.schoolRank]).
  final int rank;

  /// Title in progress ([CreditTarget.title]).
  final String title;

  const AdvanceCredit(this.target,
      {this.listed = false, this.counted = 0, this.rank = 0, this.title = ''});
}

/// Where the XP of buying [name] for [cost] on [track] would count right
/// now — the same judgement [recalcRank] and [recalcTitle] will make once
/// the advance is on the list.
AdvanceCredit advanceCredit(Character c,
    {required String type,
    required String name,
    required String track,
    required int cost}) {
  if (track == trackCurriculum) {
    final rank = recalcRank(c).rank;
    final listed = isInCurriculum(name, type, c.school, rank) ||
        (type == advanceTypeSkill &&
            hasSchoolOfWaves(c) &&
            c.bonusCurriculumSkills.contains(name));
    return AdvanceCredit(CreditTarget.schoolRank,
        listed: listed, counted: listed ? cost : halfCost(cost), rank: rank);
  }
  if (track == trackTitle) {
    final title = recalcTitle(c).currentTitle;
    if (title.isEmpty) return const AdvanceCredit(CreditTarget.nowhere);
    final listed = isInTitle(name, type, title);
    return AdvanceCredit(CreditTarget.title,
        listed: listed, counted: listed ? cost : halfCost(cost), title: title);
  }
  return const AdvanceCredit(CreditTarget.free);
}

/// What removing [removed] from the advance list would do to school rank
/// and title progress, or null when neither the rank nor the title in
/// progress would change. Removing a row is not a subtraction: its credit
/// comes out where it sat in the purchase order, which can undo a rank-up
/// there or reopen a completed title.
({RankResult rankBefore, RankResult rankAfter, TitleResult titleBefore, TitleResult titleAfter})?
    progressChange(Character c, Iterable<Advance> removed) {
  final gone = removed.toSet();
  final after = progressAfter(c, [
    for (final a in c.advanceStack)
      if (!gone.any((g) => identical(g, a))) a
  ]);
  final rankBefore = recalcRank(c);
  final titleBefore = recalcTitle(c);
  if (after.rank.rank == rankBefore.rank &&
      after.title.currentTitle == titleBefore.currentTitle) {
    return null;
  }
  return (
    rankBefore: rankBefore,
    rankAfter: after.rank,
    titleBefore: titleBefore,
    titleAfter: after.title,
  );
}

/// Everything a brand action can touch, captured so the action can be
/// undone exactly (brand flag, titles, traits, conditions, creation
/// techniques and the advance list with its row types).
class BrandSnapshot {
  final bool shadowBrand;
  final List<String> titles;
  final List<String> advDisadv;
  final List<String> conditions;
  final List<String> techniques;
  final List<Advance> advanceStack;
  final int honor;
  final int glory;
  final int status;

  BrandSnapshot.of(Character c)
      : shadowBrand = c.shadowBrand,
        titles = [...c.titles],
        advDisadv = [...c.advDisadv],
        conditions = [...c.conditions],
        techniques = [...c.techniques],
        advanceStack = [for (final a in c.advanceStack) a.copy()],
        honor = c.honor,
        glory = c.glory,
        status = c.status;

  void restore(Character c) {
    c.shadowBrand = shadowBrand;
    c.titles = [...titles];
    c.advDisadv = [...advDisadv];
    c.conditions = [...conditions];
    c.techniques = [...techniques];
    c.advanceStack = [for (final a in advanceStack) a.copy()];
    c.honor = honor;
    c.glory = glory;
    c.status = status;
    c.touch();
  }
}

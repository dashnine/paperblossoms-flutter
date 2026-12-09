import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:paperblossoms/advance.dart';
import 'package:paperblossoms/character.dart';
import 'package:paperblossoms/derived_stats.dart';
import 'package:paperblossoms/game_data.dart';
import 'package:paperblossoms/rules_constants.dart';
import 'package:paperblossoms/shadow_brand.dart';

// Rank 1: Eyes of the Abyss, Meld into Shadow, Shadow Limbs (HoS) and four
// from Celestial Realms. Rank 2: Shadow Separation, Veil of the Void.
// Rank 3: Umbral Step. Rank 4: Reality Stitch.

Advance inversion(String name, {String track = trackCurriculum}) => Advance(
    type: advanceTypeTechnique, name: name, track: track, cost: inversionXp);

Advance skill(String name, int cost, {String track = trackCurriculum}) =>
    Advance(type: advanceTypeSkill, name: name, track: track, cost: cost);

Set<String> legalNames() => {for (final t in legalTechniques(character)) t.name};

String saved() => jsonEncode(character.toJson());

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await gameData.load();
  });

  setUp(() {
    character.clear();
    character.school = 'Hida Defender School'; // no Inversions access
    character.techniques = ['Striking as Earth'];
  });

  group('state', () {
    test('the brand round-trips and stock saves omit it', () {
      expect(character.toJson().containsKey('shadow_brand'), isFalse);
      gainShadowBrand(character, freeInversion: 'Meld into Shadow');
      final json = saved();
      expect(jsonDecode(json)['shadow_brand'], isTrue);
      character.clear();
      expect(character.shadowBrand, isFalse);
      character.loadFromJson(jsonDecode(json));
      expect(character.shadowBrand, isTrue);
      expect(knownInversions(character), ['Meld into Shadow']);
      character.loadFromJson({'name': 'Old save'});
      expect(character.shadowBrand, isFalse);
    });

    test('a lost technique survives a save and stays lost', () {
      gainShadowBrand(character, freeInversion: 'Meld into Shadow');
      loseShadowBrand(character, BrandLossReason.lostInPlay);
      final json = saved();
      character.clear();
      character.loadFromJson(jsonDecode(json));
      expect(character.advanceStack.single.type, advanceTypeLostTechnique);
      expect(character.advanceStack.single.isLostTechnique, isTrue);
      expect(character.advanceStack.single.isTechnique, isFalse);
      expect(knownTechniques(character), ['Striking as Earth']);
    });

    test('the brand is an ability, and a describable name', () {
      expect(abilities(character, 1, ''), isNot(contains(abilityShadowBrand)));
      character.shadowBrand = true;
      expect(abilities(character, 1, ''), contains(abilityShadowBrand));
      expect(gameData.describableNames(), contains(abilityShadowBrand));
    });
  });

  group('what a brand opens', () {
    test('inversions up to school rank, and nothing before the brand', () {
      expect(legalNames(), isNot(contains('Meld into Shadow')));
      expect(grantsCategory(character, categoryInversions), isFalse);

      character.shadowBrand = true;
      expect(grantsCategory(character, categoryInversions), isTrue);
      expect(inversionRankCap(character), 1);
      expect(legalNames(),
          containsAll(['Meld into Shadow', 'One within the Void']));
      expect(legalNames(), isNot(contains('Shadow Separation'))); // rank 2

      character.advanceStack = [skill('Command', 20)];
      expect(recalcRank(character).rank, 2);
      expect(inversionRankCap(character), 2);
      expect(legalNames(), contains('Shadow Separation'));
      expect(legalNames(), isNot(contains('Umbral Step'))); // rank 3
    });

    test('the Shadow Branded title reaches rank 3 at school rank 1, never '
        'rank 4 — and nothing without the brand', () {
      character.titles = [titleShadowBranded];
      // The title's Inversions row gives nothing to someone who cannot
      // perform them.
      expect(legalNames(), isNot(contains('Meld into Shadow')));
      expect(legalNames(), isNot(contains('Umbral Step')));
      // Its named rows are unaffected.
      expect(legalNames(), contains('Dawning of the Mind'));

      character.shadowBrand = true;
      expect(recalcRank(character).rank, 1);
      expect(legalNames(),
          containsAll(['Meld into Shadow', 'Veil of the Void', 'Umbral Step']));
      expect(legalNames(), isNot(contains('Reality Stitch'))); // rank 4
    });

    test('Kagenari Master reaches its two named inversions without a brand',
        () {
      character.titles = ['Kagenari Master'];
      expect(legalNames(),
          containsAll(['Shadow Separation', 'Touch the Emptiness']));
      expect(legalNames(), isNot(contains('Veil of the Void')));
      expect(legalNames(), isNot(contains('Meld into Shadow')));
    });

    test('an Ishiken is unaffected by the flag', () {
      character.school = 'Ishiken Initiate School';
      final before = legalNames();
      character.shadowBrand = true;
      expect(legalNames(), before);
    });
  });

  group('gaining', () {
    test('the free inversion costs nothing and earns no credit', () {
      expect(freeInversionChoices(character).map((t) => t.name),
          containsAll(['Eyes of the Abyss', 'Meld into Shadow', 'Shadow Limbs']));
      expect(freeInversionChoices(character).every((t) => t.rank == 1), isTrue);

      expect(gainShadowBrand(character, freeInversion: 'Meld into Shadow'),
          isTrue);
      final row = character.advanceStack.single;
      expect(row.track, trackShadowBrand);
      expect(row.cost, 0);
      expect(row.isFree, isTrue);
      expect(xpSpent(character), 0);
      expect(recalcRank(character).curriculumXP, 0);
      expect(knownInversions(character), ['Meld into Shadow']);
      expect(freeInversionChoices(character).map((t) => t.name),
          isNot(contains('Meld into Shadow')));
    });

    test('gaining while already branded adds nothing', () {
      gainShadowBrand(character, freeInversion: 'Meld into Shadow');
      final before = saved();
      expect(gainShadowBrand(character, freeInversion: 'Shadow Limbs'), isFalse);
      expect(saved(), before);
    });

    test('an inversion already known is not offered or added twice', () {
      character.school = 'Ishiken Initiate School';
      character.techniques = ['One within the Void'];
      expect(freeInversionChoices(character).map((t) => t.name),
          isNot(contains('One within the Void')));
      gainShadowBrand(character, freeInversion: 'One within the Void');
      expect(character.shadowBrand, isTrue);
      expect(character.advanceStack, isEmpty);
    });
  });

  group('where a purchase counts', () {
    AdvanceCredit credit(String name, String track) => advanceCredit(character,
        type: advanceTypeTechnique, name: name, track: track, cost: inversionXp);

    test('branded non-Ishiken on the Curriculum track: half', () {
      character.shadowBrand = true;
      final c = credit('Eyes of the Abyss', trackCurriculum);
      expect(c.target, CreditTarget.schoolRank);
      expect(c.listed, isFalse);
      expect(c.counted, 3);
      expect(c.rank, 1);
      character.advanceStack = [inversion('Eyes of the Abyss')];
      expect(xpSpent(character), 6);
      expect(recalcRank(character).curriculumXP, 3);
      expect(recalcTitle(character).titleXP, 0);
    });

    test('Ishiken, in-curriculum inversion: full', () {
      character.school = 'Ishiken Initiate School';
      final c = credit('Eyes of the Abyss', trackCurriculum);
      expect(c.listed, isTrue);
      expect(c.counted, 6);
      character.advanceStack = [inversion('Eyes of the Abyss')];
      expect(recalcRank(character).curriculumXP, 6);
    });

    test('Shadow Branded in progress: rank 1-3 full, rank 4 half, school 0',
        () {
      character.shadowBrand = true;
      character.titles = [titleShadowBranded];
      final low = credit('Umbral Step', trackTitle);
      expect(low.target, CreditTarget.title);
      expect(low.title, titleShadowBranded);
      expect(low.listed, isTrue);
      expect(low.counted, 6);
      final high = credit('Reality Stitch', trackTitle);
      expect(high.listed, isFalse);
      expect(high.counted, 3);

      character.advanceStack = [
        inversion('Umbral Step', track: trackTitle),
        inversion('Reality Stitch', track: trackTitle),
      ];
      expect(xpSpent(character), 12);
      expect(recalcTitle(character).titleXP, 9);
      expect(recalcRank(character).curriculumXP, 0);
    });

    test('Title track with no title in progress counts nowhere', () {
      character.shadowBrand = true;
      expect(credit('Eyes of the Abyss', trackTitle).target,
          CreditTarget.nowhere);
      expect(credit('Eyes of the Abyss', trackTitle).counted, 0);
      character.advanceStack = [inversion('Eyes of the Abyss', track: trackTitle)];
      expect(xpSpent(character), 6);
      expect(recalcRank(character).curriculumXP, 0);
      expect(recalcTitle(character).titleXP, 0);
    });

    test('a free advance counts nowhere; skills are judged the same way', () {
      expect(credit('Eyes of the Abyss', 'GM award').target, CreditTarget.free);
      final listed = advanceCredit(character,
          type: advanceTypeSkill,
          name: 'Command',
          track: trackCurriculum,
          cost: 4);
      expect(listed.listed, isTrue);
      expect(listed.counted, 4);
      final unlisted = advanceCredit(character,
          type: advanceTypeSkill,
          name: 'Courtesy',
          track: trackCurriculum,
          cost: 5);
      expect(unlisted.counted, 3); // half, rounded like the engine
    });
  });

  group('losing', () {
    /// A branded Hida with one inversion from creation (heritage), the
    /// brand's free one, and one bought with XP.
    void brandedHida() {
      character.techniques = ['Striking as Earth', 'Eyes of the Abyss'];
      gainShadowBrand(character, freeInversion: 'Meld into Shadow');
      character.advanceStack.add(inversion('Shadow Limbs'));
      character.advanceStack.add(skill('Command', 2));
    }

    test('lost in play: every inversion goes, XP and rank stay', () {
      brandedHida();
      final spent = xpSpent(character);
      final rank = recalcRank(character);
      expect(knownInversions(character),
          ['Eyes of the Abyss', 'Meld into Shadow', 'Shadow Limbs']);
      expect(brandLossSeverity(character), 13);

      expect(loseShadowBrand(character, BrandLossReason.lostInPlay), 3);
      expect(character.shadowBrand, isFalse);
      expect(knownInversions(character), isEmpty);
      expect(knownTechniques(character), ['Striking as Earth']);
      expect(xpSpent(character), spent);
      expect(recalcRank(character).rank, rank.rank);
      expect(recalcRank(character).curriculumXP, rank.curriculumXP);

      final lost = lostTechniques(character);
      expect({for (final a in lost) a.name: '${a.track}/${a.cost}'}, {
        'Meld into Shadow': '$trackShadowBrand/0',
        'Shadow Limbs': '$trackCurriculum/6',
        // The creation inversion becomes a row so it stays on record.
        'Eyes of the Abyss': '$trackStartingTechnique/0',
      });
      // Rows keep their place in the purchase order.
      expect(character.advanceStack.map((a) => a.name).take(3),
          ['Meld into Shadow', 'Shadow Limbs', 'Command']);
      // Lost techniques can be bought again; without the brand they are
      // simply no longer legal.
      expect(alreadyLearned(character, 'Shadow Limbs'), isFalse);
      expect(legalNames(), isNot(contains('Shadow Limbs')));
    });

    test('losing an unbranded character changes nothing', () {
      character.advanceStack = [skill('Command', 2)];
      final before = saved();
      expect(loseShadowBrand(character, BrandLossReason.lostInPlay), 0);
      expect(saved(), before);
    });

    test('a completed title stays complete, with its ability', () {
      character.shadowBrand = true;
      character.titles = [titleShadowBranded]; // 24 XP
      character.advanceStack = [
        for (final name in [
          'Eyes of the Abyss',
          'Meld into Shadow',
          'Veil of the Void',
          'Umbral Step',
        ])
          inversion(name, track: trackTitle),
      ];
      expect(recalcTitle(character).currentTitle, '');
      loseShadowBrand(character, BrandLossReason.lostInPlay);
      expect(recalcTitle(character).currentTitle, '');
      expect(abilities(character, 1, ''),
          contains(gameData.titleByName(titleShadowBranded)!.titleAbility));
      // ...but the title's Inversions row no longer lets them buy any.
      expect(legalNames(), isNot(contains('Shadow Limbs')));
    });

    test('GM waives the penalty: the brand goes, inversions stay', () {
      brandedHida();
      final known = knownTechniques(character);
      expect(loseShadowBrand(character, BrandLossReason.waived), 0);
      expect(character.shadowBrand, isFalse);
      expect(knownTechniques(character), known);
      expect(lostTechniques(character), isEmpty);
    });

    test('added by mistake: only the brand and its free inversion go', () {
      brandedHida();
      final spent = xpSpent(character);
      expect(loseShadowBrand(character, BrandLossReason.mistake), 0);
      expect(character.shadowBrand, isFalse);
      expect(knownInversions(character), ['Eyes of the Abyss', 'Shadow Limbs']);
      expect(character.advanceStack.map((a) => a.name),
          ['Shadow Limbs', 'Command']);
      expect(lostTechniques(character), isEmpty);
      expect(xpSpent(character), spent);
    });

    test('an Ishiken loses the school\'s inversions and regains them', () {
      character.school = 'Ishiken Initiate School';
      character.techniques = ['One within the Void', 'Divination'];
      character.advanceStack = [inversion('Whispered Blade')];
      gainShadowBrand(character, freeInversion: 'Meld into Shadow');
      final before = knownTechniques(character).toSet();
      final progress = recalcRank(character).curriculumXP;

      expect(loseShadowBrand(character, BrandLossReason.lostInPlay), 3);
      expect(knownTechniques(character), ['Divination']);
      expect(recalcRank(character).curriculumXP, progress);

      final result = restoreShadowBrand(character);
      expect(result.restored, 3);
      expect(result.skipped, isEmpty);
      expect(knownTechniques(character).toSet(), before);
      expect(character.techniques, ['Divination', 'One within the Void']);
      expect(recalcRank(character).curriculumXP, progress);
    });
  });

  group('restoring', () {
    void brandedHida() {
      character.techniques = ['Striking as Earth', 'Eyes of the Abyss'];
      gainShadowBrand(character, freeInversion: 'Meld into Shadow');
      character.advanceStack.add(inversion('Shadow Limbs'));
      character.advanceStack.add(skill('Command', 2));
    }

    test('lose then restore the brand leaves the character identical', () {
      brandedHida();
      final before = saved();
      final spent = xpSpent(character);
      loseShadowBrand(character, BrandLossReason.lostInPlay);
      expect(hasPreviousBrand(character), isTrue);

      final result = restoreShadowBrand(character);
      expect(result.restored, 3);
      expect(saved(), before);
      expect(xpSpent(character), spent);
      expect(hasPreviousBrand(character), isFalse);
    });

    test('one row can be restored without a brand (the GM\'s call)', () {
      brandedHida();
      final spent = xpSpent(character);
      loseShadowBrand(character, BrandLossReason.lostInPlay);
      final row =
          lostTechniques(character).firstWhere((a) => a.name == 'Shadow Limbs');

      expect(restoreLostTechnique(character, row), isTrue);
      expect(character.shadowBrand, isFalse);
      expect(row.type, advanceTypeTechnique);
      expect(knownInversions(character), ['Shadow Limbs']);
      expect(lostTechniques(character), hasLength(2));
      expect(xpSpent(character), spent);
      // Restoring a row that is not lost does nothing.
      expect(restoreLostTechnique(character, row), isFalse);
    });

    test('a creation inversion returns to the creation list', () {
      brandedHida();
      loseShadowBrand(character, BrandLossReason.lostInPlay);
      final row = lostTechniques(character)
          .firstWhere((a) => a.track == trackStartingTechnique);
      expect(restoreLostTechnique(character, row), isTrue);
      expect(character.techniques, ['Striking as Earth', 'Eyes of the Abyss']);
      expect(character.advanceStack, isNot(contains(row)));
    });

    test('a new brand keeps old losses lost and individually restorable', () {
      brandedHida();
      loseShadowBrand(character, BrandLossReason.lostInPlay);
      expect(gainShadowBrand(character, freeInversion: 'Shadow Limbs'), isTrue);
      expect(knownInversions(character), ['Shadow Limbs']);
      expect(lostTechniques(character), hasLength(3));
      // The old Shadow Limbs row is now a duplicate of the new free one.
      final old = lostTechniques(character)
          .firstWhere((a) => a.name == 'Shadow Limbs');
      expect(restoreLostTechnique(character, old), isFalse);
    });

    test('a technique bought again is skipped, never doubled', () {
      brandedHida();
      loseShadowBrand(character, BrandLossReason.lostInPlay);
      character.shadowBrand = true; // a new brand, by any route
      final rebuy = inversion('Shadow Limbs');
      character.advanceStack.add(rebuy);
      final lost =
          lostTechniques(character).firstWhere((a) => a.name == 'Shadow Limbs');
      expect(identical(rebuyOf(character, lost), rebuy), isTrue);

      expect(restoreLostTechnique(character, lost), isFalse);
      final result = restoreShadowBrand(character);
      expect(result.restored, 2);
      expect(result.skipped, ['Shadow Limbs']);
      expect(
          knownTechniques(character).where((n) => n == 'Shadow Limbs'),
          hasLength(1));
      expect(lost.isLostTechnique, isTrue);
    });

    test('a re-purchase is only ever a LATER row', () {
      // Lose the brand (A lost), rebuy as B, lose again (B lost), restore A:
      // B is now the later duplicate of A, never the other way round.
      character.shadowBrand = true;
      final a = inversion('Eyes of the Abyss');
      character.advanceStack = [a];
      loseShadowBrand(character, BrandLossReason.lostInPlay);
      character.shadowBrand = true;
      final b = inversion('Eyes of the Abyss');
      character.advanceStack.add(b);
      loseShadowBrand(character, BrandLossReason.lostInPlay);
      expect(a.isLostTechnique && b.isLostTechnique, isTrue);

      expect(restoreLostTechnique(character, a), isTrue);
      expect(rebuyOf(character, b), isNull, reason: 'A is earlier than B');
      // B cannot displace the original it duplicates.
      expect(restoreLostTechnique(character, b, replaceRebuy: true), isFalse);
      expect(character.advanceStack, [a, b]);
      expect(a.isTechnique, isTrue);
      expect(b.isLostTechnique, isTrue);
      // The other way works: A lost, B active -> B is A's re-purchase.
      a.type = advanceTypeLostTechnique;
      b.type = advanceTypeTechnique;
      expect(identical(rebuyOf(character, a), b), isTrue);
    });

    test('restore after a re-buy removes the NEWER purchase (worked example)',
        () {
      // A branded Hida reaches rank 2 partly through inversion A (credit 3),
      // earns 10 XP of rank 2 credit, loses the brand, and buys the same
      // inversion again as B (credit 3: 13 of 24).
      character.shadowBrand = true;
      final a = inversion('Eyes of the Abyss'); // 6 XP, credit 3
      character.advanceStack = [
        a,
        skill('Command', 17), // in curriculum: 17 -> 20, rank 2
        skill('Command', 10), // rank 2 curriculum: 10 of 24
      ];
      expect(recalcRank(character).rank, 2);
      expect(recalcRank(character).curriculumXP, 10);
      final spentBeforeRebuy = xpSpent(character);

      loseShadowBrand(character, BrandLossReason.lostInPlay);
      expect(recalcRank(character).curriculumXP, 10);
      character.shadowBrand = true;
      final b = inversion('Eyes of the Abyss');
      character.advanceStack.add(b);
      expect(recalcRank(character).curriculumXP, 13);
      expect(xpSpent(character), spentBeforeRebuy + 6);

      // Deleting the ORIGINAL instead would pull its credit out of rank 1
      // and re-judge everything bought after it — a different character.
      final withoutA = progressAfter(character,
          [for (final x in character.advanceStack) if (!identical(x, a)) x]);
      expect(withoutA.rank.rank, 2);
      expect(withoutA.rank.curriculumXP, 3);

      expect(restoreLostTechnique(character, a, replaceRebuy: true), isTrue);
      expect(character.advanceStack.any((x) => identical(x, b)), isFalse);
      expect(character.advanceStack.first, same(a));
      expect(a.type, advanceTypeTechnique);
      expect(xpSpent(character), spentBeforeRebuy);
      expect(recalcRank(character).rank, 2);
      expect(recalcRank(character).curriculumXP, 10);
      expect(knownInversions(character), ['Eyes of the Abyss']);
    });
  });

  group('refunds and progress', () {
    test('progressAfter never touches the character', () {
      character.advanceStack = [skill('Command', 20), skill('Command', 5)];
      final before = saved();
      final preview = progressAfter(character, [character.advanceStack.last]);
      expect(preview.rank.rank, 1);
      expect(preview.rank.curriculumXP, 5);
      expect(saved(), before);
      expect(recalcRank(character).rank, 2);
    });

    test('deleting a row that changes neither rank nor title needs no '
        'warning', () {
      character.advanceStack = [skill('Command', 2), skill('Command', 4)];
      expect(progressChange(character, [character.advanceStack.last]), isNull);
    });

    test('refunding a row can drop the school rank', () {
      final big = skill('Command', 18);
      character.advanceStack = [big, skill('Command', 2), skill('Command', 4)];
      expect(recalcRank(character).rank, 2);
      final change = progressChange(character, [big])!;
      expect(change.rankBefore.rank, 2);
      expect(change.rankAfter.rank, 1);
      expect(change.rankAfter.curriculumXP, 6);
    });

    test('refunding a lost title-track row reopens the title', () {
      character.shadowBrand = true;
      character.titles = [titleShadowBranded]; // 24 XP
      character.advanceStack = [
        for (final name in [
          'Eyes of the Abyss',
          'Meld into Shadow',
          'Veil of the Void',
          'Umbral Step',
        ])
          inversion(name, track: trackTitle),
      ];
      loseShadowBrand(character, BrandLossReason.lostInPlay);
      expect(recalcTitle(character).currentTitle, '');

      final change =
          progressChange(character, [character.advanceStack.first])!;
      expect(change.titleBefore.currentTitle, '');
      expect(change.titleAfter.currentTitle, titleShadowBranded);
      expect(change.titleAfter.titleXP, 18);
      expect(change.rankAfter.rank, change.rankBefore.rank);
    });
  });

  group('helpers', () {
    test('rollImprint is in range and repeatable for a seed', () {
      final rolls = [for (var i = 0; i < 50; i++) rollImprint(3, Random(i))];
      expect(rolls.every((r) => r >= 0 && r < 3), isTrue);
      expect(rolls.toSet(), {0, 1, 2});
      expect(rollImprint(5, Random(7)), rollImprint(5, Random(7)));
    });

    test('a snapshot puts back exactly what a brand action changed', () {
      character.techniques = ['Striking as Earth', 'Eyes of the Abyss'];
      character.titles = ['Deathseeker'];
      character.advDisadv = ['Bluntness'];
      character.conditions = ['Bleeding'];
      character.glory = 40;
      gainShadowBrand(character, freeInversion: 'Meld into Shadow');
      character.advanceStack.add(inversion('Shadow Limbs'));
      final before = saved();
      final snapshot = BrandSnapshot.of(character);

      loseShadowBrand(character, BrandLossReason.lostInPlay);
      character.advDisadv.add('Lost Fingers');
      character.conditions.add('Dazed');
      character.titles.add(titleShadowBranded);
      character.glory = 35;
      expect(saved(), isNot(before));

      snapshot.restore(character);
      expect(saved(), before);
      // The snapshot holds copies: restoring twice works.
      loseShadowBrand(character, BrandLossReason.lostInPlay);
      snapshot.restore(character);
      expect(saved(), before);
    });
  });
}

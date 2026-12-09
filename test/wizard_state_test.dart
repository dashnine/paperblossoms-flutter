import 'package:flutter_test/flutter_test.dart';
import 'package:paperblossoms/character.dart';
import 'package:paperblossoms/game_data.dart';
import 'package:paperblossoms/game_data_models.dart';
import 'package:paperblossoms/rules_constants.dart';
import 'package:paperblossoms/wizard/wizard_state.dart';

/// A complete, legal Crab bushi answered the way the rulebook example would.
WizardState hidaBuild() {
  final wizard = WizardState()
    ..characterType = characterTypeSamurai
    ..clan = 'Crab'
    ..family = 'Hida'
    ..familyRing = 'Earth' // Hida offers Earth or Fire
    ..school = 'Hida Defender School'
    ..schoolSkills = [
      'Fitness',
      'Martial Arts [Melee]',
      'Meditation',
      'Survival',
      'Tactics',
    ]
    ..ringChoices = ['Earth', 'Water'] // school ring increases (fixed)
    ..schoolSpecialRing = 'Void' // Q4 standout
    ..techChoices = ["Lord Hida's Grip", 'Striking as Earth']
    ..equipChoices = ['Tetsubō']
    ..personalName = 'Tetsu'
    ..q5Text = 'Serve Hida-ue'
    ..q6Text = 'Protect the weak'
    ..q7Positive = true // +5 glory
    ..q8Choice = 'pos' // +10 honor
    ..distinction = 'Large Stature'
    ..adversity = 'Bluntness'
    ..passion = 'Architecture'
    ..anxiety = 'Blessed Lineage'
    ..q13PickedAdvantage = true
    ..q13Advantage = 'Paragon of Loyalty';
  return wizard;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await gameData.load();
  });

  setUp(() => character.clear());

  group('samurai ring math (page 7 calcRings)', () {
    test('all rings start at 1 and bonuses accumulate', () {
      final rings = hidaBuild().calcRings();
      // Earth: 1 base + 1 clan (Crab) + 1 family choice + 1 school = 4 -> over
      // the creation cap of 3, so 1 point of overflow needs redistribution.
      expect(rings.rings[ringEarth], 3);
      expect(rings.overflow, 1);
      expect(rings.rings[ringWater], 2); // base + school
      expect(rings.rings[ringVoid], 2); // base + standout
      expect(rings.rings[ringAir], 1);
      expect(rings.rings[ringFire], 1);
    });

    test('replacement ring consumes the overflow', () {
      final wizard = hidaBuild()..replacementRings = ['Fire', ''];
      final rings = wizard.calcRings();
      expect(rings.overflow, 0);
      expect(rings.rings[ringFire], 2);
      expect(rings.rings[ringEarth], 3);
    });
  });

  group('samurai skill math (page 7 calcSkills)', () {
    test('clan, family, and school skills accumulate', () {
      final skills = hidaBuild().calcSkills();
      // Fitness: clan (Crab) + school choice = 2.
      expect(skills.skills['Fitness'], 2);
      // Command and Tactics from Hida family; Tactics also school choice.
      expect(skills.skills['Command'], 1);
      expect(skills.skills['Tactics'], 2);
      expect(skills.overflow, 0);
    });

    test('q7 negative and q13 disadvantage skills count', () {
      final wizard = hidaBuild()
        ..q7Positive = false
        ..q7Skill = 'Courtesy'
        ..q13PickedAdvantage = false
        ..q13Skill = 'Games'
        ..q13Disadvantage = 'Bluntness';
      final skills = wizard.calcSkills().skills;
      expect(skills['Courtesy'], 1);
      expect(skills['Games'], 1);
    });
  });

  group('assembly (page 7 initializePage)', () {
    test('social stats, wealth, and identity', () {
      final wizard = hidaBuild()..replacementRings = ['Fire', ''];
      wizard.assemble();
      expect(character.name, 'Tetsu');
      expect(character.clan, 'Crab');
      expect(character.family, 'Hida');
      expect(character.school, 'Hida Defender School');
      // Status = clan 30; glory = family 44 + 5 (Q7); honor = school 40 + 10
      // (Q8); wealth = family 4 koku.
      expect(character.status, 30);
      expect(character.glory, 49);
      expect(character.honor, 50);
      expect(character.koku, 4);
      expect(character.heritage, '');
      expect(character.ninjo, 'Protect the weak');
      expect(character.giri, 'Serve Hida-ue');
    });

    test('techniques, traits, and equipment land on the character', () {
      final wizard = hidaBuild()..replacementRings = ['Fire', ''];
      wizard.assemble();
      expect(character.techniques,
          containsAll(["Lord Hida's Grip", 'Striking as Earth']));
      expect(
          character.advDisadv,
          containsAll(
              ['Large Stature', 'Bluntness', 'Paragon of Loyalty']));
      final names = {for (final item in character.equipment) item.name};
      // Fixed outfit entries plus the chosen Tetsubō.
      expect(names,
          containsAll(['Lacquered Armor', 'Katana', 'Knife', 'Tetsubō']));
      // Katana produces one item per grip.
      expect(
          character.equipment.where((item) => item.name == 'Katana').length,
          gameData.weaponByName('Katana')!.grips.length);
      expect(character.notes, contains('20. Death:'));
    });

    test('heritage modifiers and skill grant apply', () {
      final wizard = hidaBuild()
        ..replacementRings = ['Fire', '']
        ..heritageSource = 'Core'
        ..ancestor1 = 'Wondrous Work'
        ..chosenAncestor = 1
        ..q18OtherEffects = 'Smithing';
      final entry = gameData.heritageByResult('Wondrous Work')!;
      wizard.assemble();
      expect(character.heritage, 'Wondrous Work');
      expect(character.glory, 49 + entry.glory);
      expect(character.baseSkills['Smithing'], 1);
    });

    test('ring exchange heritage adjusts rings', () {
      final wizard = hidaBuild()
        ..replacementRings = ['Fire', '']
        ..ancestor1 = 'Mark of the Elements'
        ..chosenAncestor = 1
        ..q18OtherEffects = 'Ring Exchange'
        ..q18Special1 = 'Air' // raise
        ..q18Special2 = 'Water'; // lower
      final rings = wizard.calcRings().rings;
      expect(rings[ringAir], 2);
      expect(rings[ringWater], 1);
    });
  });

  group('rōnin path', () {
    test('status, wealth, and upbringing effects', () {
      final wizard = WizardState()
        ..characterType = characterTypeRonin
        ..region = 'Urban region'
        ..upbringing = 'Craftsperson'
        ..upbringingRing = 'Void'
        ..upbringingSkills = ['Culture', 'Design', '']
        ..school = 'Rōnin Duelist'
        ..personalName = 'Masaru'
        ..q7Positive = false
        ..q7Skill = 'Fitness'
        ..q8Choice = 'neg'
        ..q8Skill = 'Survival'
        ..q13PickedAdvantage = true
        ..q13Advantage = 'Quick Reflexes'
        ..roninBond = gameData.bonds.first.name;
      wizard.assemble();
      // Rōnin base status 24, Craftsperson modifier -2.
      expect(character.status, 22);
      expect(character.glory, 29); // Urban region
      expect(character.koku, 1); // Craftsperson wealth
      expect(character.clan, 'Urban region');
      expect(character.family, 'Craftsperson');
      expect(character.heritage, 'None');
      expect(character.bonds.single.name, gameData.bonds.first.name);
      final rings = wizard.calcRings().rings;
      expect(rings[ringAir], 2); // urban region
      expect(rings[ringVoid], 2); // upbringing choice
      final skills = wizard.calcSkills().skills;
      expect(skills['Commerce'], 1); // region
      expect(skills['Culture'], 1);
      expect(skills['Survival'], 1); // q8 negative
    });
  });

  group('option lists', () {
    test('samurai school options are clan schools unless unrestricted', () {
      final wizard = hidaBuild();
      expect(wizard.schoolOptions(), contains('Hida Defender School'));
      expect(wizard.schoolOptions(), isNot(contains('Kakita Duelist School')));
      wizard.unrestrictedSchool = true;
      expect(wizard.schoolOptions(), contains('Kakita Duelist School'));
    });

    test('rōnin school options are rōnin schools', () {
      final wizard = WizardState()..characterType = characterTypeRonin;
      final options = wizard.schoolOptions();
      expect(options, isNotEmpty);
      for (final option in options) {
        expect(gameData.schoolByName(option)!.clan, characterTypeRonin);
      }
    });

    test('heritage effect options strip auto-granted placeholders', () {
      final wizard = WizardState()
        ..ancestor1 = 'Vengeance for the Fallen'
        ..chosenAncestor = 1;
      final options = wizard.heritageEffectOptions();
      expect(options, isNot(contains('Haunting')));
      expect(options, contains('Fitness'));
    });

    test('equipment special directives expand to rarity-filtered lists', () {
      final weapons =
          WizardState.equipmentSpecialOptions('One Weapon of Rarity 6 or Lower')!;
      expect(weapons, isNotEmpty);
      for (final name in weapons) {
        expect(gameData.weaponByName(name)!.rarity, lessThanOrEqualTo(6));
      }
      expect(
          WizardState.equipmentSpecialCount('Two Items of Rarity 4 or Lower'),
          2);
      expect(WizardState.equipmentSpecialOptions('Katana'), isNull);
    });
  });


  group('Legacy in place of the heritage roll (Legacies of War p. 5)', () {
    /// A Core heritage result that changes social stats, to prove the
    /// Legacy switch suppresses it.
    String heritageWithModifiers() => gameData
        .heritagesBySource('Core')
        .firstWhere((h) => h.glory != 0 || h.honor != 0 || h.status != 0)
        .result;

    test('assembles the Legacy and applies no heritage result', () {
      final wizard = hidaBuild()
        ..replacementRings = ['Fire', '']
        ..ancestor1 = heritageWithModifiers()
        ..chosenAncestor = 1
        ..takeLegacy = true
        ..legacy = 'Heroic Life';
      expect(wizard.usesLegacy, isTrue);
      expect(wizard.heritage, '');
      expect(wizard.heritageEntry, isNull);
      wizard.assemble();
      expect(character.heritage, '');
      expect(character.advDisadv, contains('Heroic Life'));
      // Same numbers as the no-heritage build: status 30, glory 49, honor 50.
      expect(character.status, 30);
      expect(character.glory, 49);
      expect(character.honor, 50);
    });

    test('the heritage result applies again once the switch is off', () {
      final wizard = hidaBuild()
        ..replacementRings = ['Fire', '']
        ..ancestor1 = heritageWithModifiers()
        ..chosenAncestor = 1
        ..takeLegacy = false
        ..legacy = 'Heroic Life';
      expect(wizard.heritageEntry, isNotNull);
      wizard.assemble();
      expect(character.heritage, heritageWithModifiers());
      expect(character.advDisadv, isNot(contains('Heroic Life')));
    });

    test('an empty Legacy pick adds nothing', () {
      final wizard = hidaBuild()
        ..replacementRings = ['Fire', '']
        ..takeLegacy = true;
      wizard.assemble();
      final legacies = {
        for (final l in gameData.advDisadvByCategory(categoryLegacies)) l.name
      };
      expect(character.advDisadv.where(legacies.contains), isEmpty);
    });

    test('Inherited Connections needs an Ally or Support creation pick', () {
      final wizard = hidaBuild()
        ..takeLegacy = true
        ..legacy = 'Inherited Connections';
      expect(wizard.legacyNeedsAlly, isTrue);
      wizard.q13Advantage = 'Ally [Name]';
      expect(wizard.legacyNeedsAlly, isFalse);
      wizard
        ..q13Advantage = 'Paragon of Loyalty'
        ..distinction = 'Support of [One Group]';
      expect(wizard.legacyNeedsAlly, isFalse);
      wizard.legacy = 'Heroic Life';
      expect(wizard.legacyNeedsAlly, isFalse);
    });

    test('creation pickers never offer Legacies or priced traits', () {
      final wizard = hidaBuild();
      final q9 = wizard.creationTraits('Distinctions').map((a) => a.name);
      expect(q9, isNot(contains('Student of Akodo')));
      expect(q9, isNot(contains('Heroic Life')));
      expect(q9, contains('Large Stature'));
    });

    test('a Lion may take Student of Akodo at creation', () {
      final wizard = hidaBuild()..clan = 'Lion';
      expect(wizard.creationTraits('Distinctions').map((a) => a.name),
          contains('Student of Akodo'));
    });

    test('switching character type clears the Legacy answers', () {
      final wizard = hidaBuild()
        ..takeLegacy = true
        ..legacy = 'Heroic Life';
      wizard.setCharacterType(characterTypeRonin);
      expect(wizard.takeLegacy, isFalse);
      expect(wizard.legacy, '');
    });
  });

  group('starting technique sets and outfit bundles', () {
    School schoolNamed(String name) => gameData.schoolByName(name)!;

    test('a lone subcategory set is a choice, not a fixed technique', () {
      // Isawa Tensai (Fire) lists the bare group "Fire Invocations".
      final wizard = WizardState()..clan = 'Phoenix';
      final school = schoolNamed('Isawa Tensai School (Fire)');
      final set = school.startingTechniques.first;
      expect(set.options, ['Fire Invocations']);
      expect(wizard.fixedTechniqueOf(set), isNull);
      final options = wizard.expandTechniqueOptions(set);
      expect(options.length, greaterThan(1));
      for (final name in options) {
        final tech = gameData.techniqueByName(name)!;
        expect(tech.subcategory, 'Fire Invocations');
        expect(tech.rank, 1);
      }
      // 1 invocation + 2 rituals + 2 shūji, all open picks.
      expect(wizard.initialTechChoices(school), ['', '', '', '', '']);
    });

    test('a one-option named technique or pattern stays fixed', () {
      final wizard = WizardState();
      const named = ChoiceSet(size: 1, options: ['Skulk']);
      expect(wizard.fixedTechniqueOf(named), 'Skulk');
      const pattern = ChoiceSet(size: 1, options: ['Kakita Pattern']);
      expect(wizard.fixedTechniqueOf(pattern), 'Kakita Pattern');
      const choice = ChoiceSet(size: 1, options: ['Skulk', 'Cadence']);
      expect(wizard.fixedTechniqueOf(choice), isNull);
      expect(
          wizard.initialTechChoices(schoolNamed('Hida Defender School')),
          hasLength(2));
    });

    test('a set that expands to nothing takes no slot', () {
      final wizard = WizardState();
      // No rank-1 technique exists in this subcategory.
      const empty = ChoiceSet(size: 1, options: ['Nonhuman Kata']);
      final hasRank1 = gameData
          .techniquesByGroup('Nonhuman Kata', minRank: 1, maxRank: 1)
          .isNotEmpty;
      expect(wizard.techniqueSlotsOf(empty), hasRank1 ? 1 : 0);
      const none = ChoiceSet(size: 2, options: []);
      expect(wizard.techniqueSlotsOf(none), 0);
      expect(wizard.fixedTechniqueOf(none), isNull);
    });

    test('a clan-restricted technique is offered only to that clan', () {
      const set = ChoiceSet(size: 1, options: ['Water Invocations']);
      expect(gameData.techniqueByName('Ancestral Army')!.restriction, 'Lion');
      expect(
          (WizardState()..clan = 'Phoenix').expandTechniqueOptions(set),
          isNot(contains('Ancestral Army')));
      expect(WizardState().expandTechniqueOptions(set),
          isNot(contains('Ancestral Army')));
      expect((WizardState()..clan = 'Lion').expandTechniqueOptions(set),
          contains('Ancestral Army'));
      // A named option is never filtered.
      const named = ChoiceSet(size: 1, options: ['Ancestral Army']);
      expect(WizardState().fixedTechniqueOf(named), 'Ancestral Army');
    });

    test('every outfit bundle component is a real item', () {
      for (final entry in WizardState.outfitBundles.entries) {
        for (final name in entry.value) {
          expect(
              gameData.weaponByName(name) != null ||
                  gameData.armorByName(name) != null ||
                  gameData.personalEffectByName(name) != null,
              isTrue,
              reason: '${entry.key}: $name');
        }
      }
      expect(WizardState.outfitItemNames('Katana'), ['Katana']);
    });

    test('Student of the Talon\'s bow bundle yields the listed items', () {
      const bundle = 'Yumi and quiver of arrows with three special arrows';
      final school = schoolNamed('Student of the Talon');
      final wizard = WizardState()
        ..characterType = characterTypeRonin
        ..school = school.name
        ..equipChoices = [bundle]
        ..personalName = 'Taka';
      wizard.assemble();
      final names = [for (final item in character.equipment) item.name];
      expect(
          names,
          containsAll([
            'Yumi',
            'Quiver of Arrows',
            'Armor-Piercing [Arrow]',
            'Flesh-Cutter [Arrow]',
            'Humming-Bulb [Arrow]',
          ]));
      expect(names, isNot(contains(bundle)));
      // Real rows, not bare placeholders: each arrow carries its book data.
      final arrow = character.equipment
          .firstWhere((item) => item.name == 'Flesh-Cutter [Arrow]');
      expect(gameData.personalEffectByName(arrow.name), isNotNull);
    });
  });

  group('Hand of Secrets heritage table (p. 96)', () {
    // hidaBuild without a heritage: honor 50, glory 49, status 30.
    WizardState hos(String ancestor) => hidaBuild()
      ..replacementRings = ['Fire', '']
      ..heritageSource = 'HoS'
      ..ancestor1 = ancestor
      ..chosenAncestor = 1;

    /// A skill's rank in the same build with no heritage at all.
    int baseline(String skill) =>
        (hidaBuild()..replacementRings = ['Fire', '']).calcSkills().skills[
            skill] ??
        0;

    test('the table is offered, and every row has a working effect', () {
      expect(heritageSources.last, 'HoS');
      final rows = gameData.heritagesBySource('HoS');
      expect([for (final r in rows) r.result], [
        'Legacy of the Scorpion',
        'Tragic Romance',
        'Earned a Life Debt',
        'Shadowy Enforcer',
        'Junshin',
        'Traitor',
        'Shadow Branded',
      ]);
      for (final row in rows) {
        expect(WizardState.effectKindOf(row), isNot(HeritageEffectKind.none),
            reason: row.result);
        for (final grant in row.otherEffects.grants) {
          expect(gameData.advDisadvByName(grant), isNotNull, reason: grant);
        }
        if (row.otherEffects.technique.isNotEmpty) {
          expect(gameData.techniqueByName(row.otherEffects.technique),
              isNotNull);
        }
      }
      // The older tables carry no data-driven grants.
      expect(
          gameData.heritageEntries
              .where((h) => h.source != 'HoS')
              .every((h) => h.otherEffects.grants.isEmpty),
          isTrue);
    });

    test('Legacy of the Scorpion: status +3 and Blessed Lineage, once', () {
      // hidaBuild already holds Blessed Lineage: no second copy.
      final wizard = hos('Legacy of the Scorpion');
      expect(wizard.heritageKind, HeritageEffectKind.grant);
      expect(wizard.heritageProblem, isNull);
      wizard.assemble();
      expect(character.status, 33);
      expect(character.heritage, 'Legacy of the Scorpion');
      expect(character.advDisadv.where((t) => t == 'Blessed Lineage'),
          hasLength(1));
    });

    test('Tragic Romance: honor +3, glory +3 and one plain item', () {
      final wizard = hos('Tragic Romance')..q18Secondary = 'Tessen';
      expect(wizard.heritageKind, HeritageEffectKind.itemChoice);
      wizard.assemble();
      expect(character.honor, 53);
      expect(character.glory, 52);
      final tessen =
          character.equipment.where((i) => i.name == 'Tessen').toList();
      expect(tessen, hasLength(1));
      expect(tessen.single.qualities,
          gameData.weaponByName('Tessen')!.qualities);
    });

    test('Earned a Life Debt: glory -3 and Support of [One Group]', () {
      final wizard = hos('Earned a Life Debt');
      wizard.assemble();
      expect(character.glory, 46);
      expect(character.advDisadv, contains('Support of [One Group]'));
    });

    test('Shadowy Enforcer teaches Skulk when the school did not', () {
      // A stale skill pick (made while another school held Skulk) is ignored.
      final wizard = hos('Shadowy Enforcer')..q18OtherEffects = 'Fitness';
      expect(wizard.heritageKind, HeritageEffectKind.techniqueOrSkill);
      expect(wizard.heritageTechniqueHeld, isFalse);
      expect(wizard.heritageProblem, isNull);
      wizard.assemble();
      expect(character.glory, 44);
      expect(character.techniques.where((t) => t == 'Skulk'), hasLength(1));
      expect(character.baseSkills['Fitness'], baseline('Fitness'));
    });

    test('Shadowy Enforcer gives a skill when Skulk is a starting technique',
        () {
      final wizard = hos('Shadowy Enforcer')
        ..techChoices = ['Skulk', 'Striking as Earth'];
      expect(wizard.heritageTechniqueHeld, isTrue);
      expect(wizard.heritageProblem, 'skill');
      expect(wizard.heritageEffectOptions(), ['Fitness', 'Skulduggery']);
      wizard.q18OtherEffects = 'Skulduggery';
      expect(wizard.heritageProblem, isNull);
      wizard.assemble();
      expect(character.techniques.where((t) => t == 'Skulk'), hasLength(1));
      expect(baseline('Skulduggery'), 0);
      expect(character.baseSkills['Skulduggery'], 1);
    });

    test('Junshin: honor +5, glory -3, Famously Honest and an unheld skill',
        () {
      final wizard = hos('Junshin');
      expect(wizard.heritageKind, HeritageEffectKind.unheldSkill);
      expect(wizard.heritageProblem, 'skill');
      wizard.q18OtherEffects = 'Fitness'; // a school skill: has a rank
      expect(wizard.heritageProblem, 'unheld');
      wizard.q18OtherEffects = 'Games';
      expect(wizard.heritageProblem, isNull);
      wizard.assemble();
      expect(character.honor, 55);
      expect(character.glory, 46);
      expect(character.advDisadv, contains('Famously Honest'));
      expect(character.baseSkills['Games'], 1);
    });

    test('Traitor: honor -3, glory -3 and a rolled skill', () {
      final wizard = hos('Traitor')..q18OtherEffects = 'Tactics';
      expect(wizard.heritageKind, HeritageEffectKind.skill);
      expect(wizard.heritageEffectOptions(),
          ['Tactics', 'Government', 'Performance', 'Skulduggery']);
      wizard.assemble();
      expect(character.honor, 47);
      expect(character.glory, 46);
      expect(character.baseSkills['Tactics'], baseline('Tactics') + 1);
    });

    test('Shadow Branded, brand declined: glory -5 and the two traits', () {
      final wizard = hos('Shadow Branded');
      expect(wizard.heritageKind, HeritageEffectKind.shadowBrand);
      expect(wizard.heritageBrandAccepted, isFalse);
      expect(wizard.heritageProblem, isNull);
      wizard.assemble();
      expect(character.honor, 50);
      expect(character.glory, 44);
      expect(character.advDisadv,
          containsAll(['Sixth Sense', 'Cognitive Lapses']));
      expect(character.shadowBrand, isFalse);
      expect(character.techniques,
          ["Lord Hida's Grip", 'Striking as Earth']);
    });

    test('Shadow Branded, brand accepted: honor -3, glory -8 in all, the '
        'brand and its free inversion', () {
      final wizard = hos('Shadow Branded')
        ..q18OtherEffects = heritageEffectShadowBrand;
      expect(wizard.heritageBrandAccepted, isTrue);
      expect(wizard.heritageProblem, 'inversion');
      expect(wizard.heritageInversionOptions(),
          containsAll(['Meld into Shadow', 'One within the Void']));
      wizard.q18Secondary = 'Meld into Shadow';
      expect(wizard.heritageProblem, isNull);
      wizard.assemble();
      expect(character.honor, 47);
      expect(character.glory, 41);
      expect(character.shadowBrand, isTrue);
      expect(character.techniques.last, 'Meld into Shadow');
      expect(character.advDisadv,
          containsAll(['Sixth Sense', 'Cognitive Lapses']));
      // A creation inversion: no advance row, no XP.
      expect(character.advanceStack, isEmpty);
    });

    test('an inversion the school already taught is not offered again', () {
      final wizard = hos('Shadow Branded')
        ..techChoices = ['One within the Void'];
      expect(wizard.heritageInversionOptions(),
          isNot(contains('One within the Void')));
    });

    test('a free inversion later taken as a starting technique must be '
        'chosen again', () {
      // Accept the brand and pick Whispered Blade, then go back to page 2
      // and take Whispered Blade as the school's starting inversion.
      final wizard = hos('Shadow Branded')
        ..q18OtherEffects = heritageEffectShadowBrand
        ..q18Secondary = 'Whispered Blade';
      expect(wizard.heritageProblem, isNull);
      wizard.techChoices = ['Whispered Blade'];
      expect(wizard.heritageProblem, 'inversion');
      wizard.q18Secondary = 'Meld into Shadow';
      expect(wizard.heritageProblem, isNull);
      wizard.assemble();
      expect(character.techniques, ['Whispered Blade', 'Meld into Shadow']);
    });

    test('a ring exchange does not outlive its heritage', () {
      final wizard = hidaBuild()
        ..ancestor1 = 'Mark of the Elements'
        ..chosenAncestor = 1
        ..q18OtherEffects = 'Ring Exchange'
        ..q18Special1 = 'Air'
        ..q18Special2 = 'Water';
      expect(wizard.rawRings()[ringAir], 2);
      // The Legacy option, or a type with no heritage roll, drops it.
      wizard.takeLegacy = true;
      expect(wizard.rawRings()[ringAir], 1);
      wizard
        ..takeLegacy = false
        ..setCharacterType(characterTypeNingyo);
      final rings = wizard.rawRings();
      expect(rings[ringAir], 1);
      // Unicorn lands (+1 Water) and no -1 from the stale exchange.
      expect(rings[ringWater], 3);
      wizard.setCharacterType(characterTypeRonin);
      expect(wizard.rawRings()[ringAir], 1);
    });

    test('the brand answer dies with the heritage that offered it', () {
      // Another ancestor, the Legacy option, or Heroes of Rokugan: a stale
      // "accepted" answer brands no one and costs nothing.
      final other = hos('Traitor')
        ..q18OtherEffects = heritageEffectShadowBrand
        ..q18Secondary = 'Meld into Shadow';
      expect(other.heritageBrandAccepted, isFalse);
      other.assemble();
      expect(character.shadowBrand, isFalse);
      expect(character.honor, 47);
      expect(character.techniques, isNot(contains('Meld into Shadow')));

      final legacy = hos('Shadow Branded')
        ..q18OtherEffects = heritageEffectShadowBrand
        ..q18Secondary = 'Meld into Shadow'
        ..takeLegacy = true
        ..legacy = 'Heroic Life';
      expect(legacy.heritageBrandAccepted, isFalse);
      legacy.assemble();
      expect(character.shadowBrand, isFalse);
      expect(character.honor, 50);

      final campaign = hidaBuild()
        ..horMode = true
        ..ancestor1 = gameData.hor.heritage.first.result
        ..chosenAncestor = 1
        ..q18OtherEffects = heritageEffectShadowBrand
        ..q18Secondary = 'Meld into Shadow';
      expect(campaign.heritageBrandAccepted, isFalse);
      campaign.assemble();
      expect(character.shadowBrand, isFalse);
    });
  });
}

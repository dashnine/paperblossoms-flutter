import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paperblossoms/advance.dart';
import 'package:paperblossoms/character.dart';
import 'package:paperblossoms/derived_stats.dart';
import 'package:paperblossoms/game_data.dart';
import 'package:paperblossoms/rules_constants.dart';
import 'package:paperblossoms/screens/tab_advancement.dart';
import 'package:paperblossoms/screens/tab_techniques.dart';
import 'package:paperblossoms/wizard/wizard_shell.dart';
import 'package:paperblossoms/wizard/wizard_state.dart';

import 'temp_stores.dart';
import 'test_app.dart';

const mistsinger = 'White Shore Ningyo Mistsinger Order';

/// A complete ningyo Mistsinger (Hand of Secrets p. 91, Core p. 306): grew up
/// in Unicorn lands (+1 Water, +1 Survival), peasant family (+1 Air, +1
/// Commerce and Seafaring), status 22.
WizardState ningyoBuild() => WizardState()
  ..setCharacterType(characterTypeNingyo)
  ..ningyoStatus = 22
  ..ningyoRing = 'Air'
  ..ningyoTradeSkills = ['Commerce', 'Seafaring']
  ..school = mistsinger
  ..schoolSkills = ['Courtesy', 'Performance', 'Theology']
  ..ringChoices = ['Earth', 'Water']
  ..schoolSpecialRing = 'Void'
  ..techChoices = [
    'Drinking Deep of Crystalline Waters',
    'Commune with the Spirits',
    'Deceptive Reflection',
    'Shallow Waters',
    'The Rushing Wave', // the free mistsong
  ]
  ..equipChoices = ['Trident']
  ..q5Text = 'Left the kingdom beneath the waves'
  ..q8Choice = 'pos'
  ..distinction = 'Ambidexterity'
  ..adversity = "Bishamon's Curse"
  ..passion = 'Armament'
  ..anxiety = 'Battle Trauma'
  ..q13PickedAdvantage = true
  ..q13Advantage = 'Paragon of Loyalty'
  ..q16Item = 'Blanket'
  ..parentSkill = 'Games'
  ..ningyoHeirloom = 'Knife'
  ..personalName = 'Shiosai';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  useTempStores('pb_ningyo_test');

  setUpAll(() async {
    await gameData.load();
  });

  setUp(() => character.clear());

  group('the Ningyo character type (Core p. 306)', () {
    test('is its own type, taking the samurai side of unaltered questions',
        () {
      final wizard = ningyoBuild();
      expect(wizard.isNingyo, isTrue);
      expect(wizard.isSamurai, isFalse);
      expect(wizard.samuraiRules, isTrue);
      // Defaults to the usual answer to Question 1 (Hand of Secrets p. 91).
      expect(wizard.ningyoClan, 'Unicorn');
      expect((WizardState()..characterType = characterTypeRonin).samuraiRules,
          isFalse);
      // Heroes of Rokugan has no nonhuman PCs.
      expect((ningyoBuild()..horMode = true).isNingyo, isFalse);
    });

    test('Q1-Q2: clan ring and skill, any ring, two Trade skills', () {
      final wizard = ningyoBuild();
      final rings = wizard.calcRings();
      expect(rings.overflow, 0);
      expect(rings.rings, {
        ringAir: 2, // family
        ringEarth: 2, // school
        ringFire: 1,
        ringWater: 3, // Unicorn lands + school
        ringVoid: 2, // Q4
      });
      final skills = wizard.calcSkills().skills;
      expect(skills['Survival'], 1); // Unicorn lands
      expect(skills['Commerce'], 1);
      expect(skills['Seafaring'], 1);
      expect(skills['Courtesy'], 1);
      expect(skills['Games'], 1); // Q17, as for a samurai
      expect(wizard.ningyoTradeSkillOptions(0),
          ['Commerce', 'Labor', 'Skulduggery', 'Survival']);
      expect(wizard.ningyoTradeSkillOptions(1),
          ['Labor', 'Seafaring', 'Skulduggery', 'Survival']);
    });

    test('social stats: chosen status, Glory 25, 10 zeni, school honor', () {
      ningyoBuild().assemble();
      expect(character.status, 22);
      expect(character.glory, 25);
      expect([character.koku, character.bu, character.zeni], [0, 0, 10]);
      expect(character.honor, 45 + 10); // school 45, Q8 orthodox +10
      expect(character.clan, 'Ningyo');
      expect(character.family, '');
      expect(character.heritage, 'None');
      expect(character.school, mistsinger);
      expect(character.hor, isFalse);
      expect(character.shadowBrand, isFalse);
    });

    test('status stays within 20-24 whatever the state holds', () {
      (ningyoBuild()..ningyoStatus = 60).assemble();
      expect(character.status, 24);
      (ningyoBuild()..ningyoStatus = 3).assemble();
      expect(character.status, 20);
    });

    test('rōnin-path answers left over from another type never apply', () {
      final wizard = ningyoBuild()
        // Stale answers from a character first built as a rōnin or samurai.
        ..q7Positive = true
        ..q7Skill = 'Design'
        ..q8Item = 'Katana'
        ..q14Item = 'Jitte'
        ..roninBond = gameData.bonds.first.name
        ..ancestor1 = 'Wondrous Work'
        ..chosenAncestor = 1
        ..q18OtherEffects = 'Smithing';
      expect(wizard.heritage, '');
      wizard.assemble();
      expect(character.glory, 25, reason: 'Question 7 is skipped');
      expect(character.baseSkills.containsKey('Design'), isFalse);
      expect(character.baseSkills.containsKey('Smithing'), isFalse);
      expect(character.bonds, isEmpty);
      final items = [for (final i in character.equipment) i.name];
      expect(items, isNot(contains('Katana')));
      expect(items, isNot(contains('Jitte')));
    });

    test('Q8 follows the samurai rule: +10 honor or a skill, never an item',
        () {
      (ningyoBuild()
            ..q8Choice = 'neg'
            ..q8Skill = 'Medicine')
          .assemble();
      expect(character.honor, 45);
      expect(character.baseSkills['Medicine'], 1);
    });

    test('Q3 and Q18: the school outfit, plus one inherited item', () {
      ningyoBuild().assemble();
      final items = [for (final i in character.equipment) i.name];
      expect(
          items,
          containsAll([
            'Sanctified Robes',
            'Traveling Clothes',
            'Trident',
            'Scroll Satchel',
            'Blanket', // Q16
            'Knife', // Q18
          ]));
      expect(WizardState.ningyoHeirloomOptions(), contains('Knife'));
      for (final name in WizardState.ningyoHeirloomOptions()) {
        final rarity = gameData.weaponByName(name)?.rarity ??
            gameData.armorByName(name)?.rarity ??
            gameData.personalEffectByName(name)?.rarity ??
            99;
        expect(rarity, lessThanOrEqualTo(5), reason: name);
      }
    });

    test('school options: ningyo schools, or everything when unrestricted',
        () {
      final wizard = ningyoBuild();
      expect(wizard.schoolOptions(), [mistsinger]);
      wizard.unrestrictedSchool = true;
      expect(wizard.schoolOptions(), hasLength(gameData.schools.length));
      // No other path is offered the ningyo school.
      final ronin = WizardState()..characterType = characterTypeRonin;
      expect(ronin.schoolOptions(), isNot(contains(mistsinger)));
      final samurai = WizardState()..clan = 'Unicorn';
      expect(samurai.schoolOptions(), isNot(contains(mistsinger)));
    });

    test('switching type clears the ningyo answers and the heritage', () {
      final wizard = ningyoBuild()..setCharacterType(characterTypeSamurai);
      expect(wizard.ningyoClan, '');
      expect(wizard.ningyoRing, '');
      expect(wizard.ningyoTradeSkills, ['', '']);
      expect(wizard.ningyoHeirloom, '');
      expect(wizard.school, '');

      // A samurai's rolled ancestor does not follow them to another type...
      final exSamurai = WizardState()
        ..clan = 'Crab'
        ..ancestor1 = 'Wondrous Work'
        ..chosenAncestor = 1;
      expect(exSamurai.heritage, 'Wondrous Work');
      exSamurai.setCharacterType(characterTypeRonin);
      expect(exSamurai.heritage, '');
      exSamurai.setCharacterType(characterTypeNingyo);
      expect(exSamurai.heritage, '');
      // ...but a Heroes of Rokugan rōnin keeps the campaign heritage.
      final horRonin = WizardState()
        ..horMode = true
        ..characterType = characterTypeRonin
        ..ancestor1 = gameData.hor.heritage.first.result
        ..chosenAncestor = 1;
      expect(horRonin.heritage, gameData.hor.heritage.first.result);
    });

    test('notes: samurai questions, no Question 7, and the ningyo lines', () {
      final notes = ningyoBuild().buildNotes();
      expect(notes, contains('Grew up in: Unicorn lands'));
      expect(notes, contains('Human disguise (Deceptive Reflection):'));
      expect(notes, contains('4. Standing out in school:'));
      expect(notes, contains('17. Parents:'));
      expect(notes, isNot(contains('\n7. ')));
      expect(notes, isNot(contains('Clan Relationship')));
      expect(notes, isNot(contains('Known for')));
      expect(notes, isNot(contains('Shared History')));
      // Only a character who knows the ritual gets the disguise line.
      final other = ningyoBuild()
        ..techChoices = ['Commune with the Spirits'];
      expect(other.buildNotes(),
          isNot(contains('Human disguise (Deceptive Reflection):')));
    });
  });

  group('mistsongs (Hand of Secrets p. 91)', () {
    test('the creation pick is a free Mistsong advance, not a bare technique',
        () {
      ningyoBuild().assemble();
      expect(character.techniques, [
        'Drinking Deep of Crystalline Waters',
        'Commune with the Spirits',
        'Deceptive Reflection',
        'Shallow Waters',
      ]);
      final row = character.advanceStack.single;
      expect(row.name, 'The Rushing Wave');
      expect(row.track, trackMistsong);
      expect(row.cost, 0);
      expect(row.isTechnique, isTrue);
      expect(knownTechniques(character), contains('The Rushing Wave'));
      expect(xpSpent(character), 0);
      expect(hasMistsongs(character), isTrue);
      expect(mistsongs(character), ['The Rushing Wave']);
      expect(mistsongAllowance(character), 1);
    });

    test('the free pick never offers a technique of another clan', () {
      final wizard = ningyoBuild();
      final set = gameData.schoolByName(mistsinger)!.startingTechniques.last;
      final options = wizard.expandTechniqueOptions(set);
      expect(options, contains('The Rushing Wave'));
      expect(options, isNot(contains('Ancestral Army')));
    });

    test('one more per school rank; a lost or deleted one frees its place',
        () {
      ningyoBuild().assemble();
      character.advanceStack.add(Advance(
          type: advanceTypeSkill,
          name: 'Aesthetics', // rank 1 curriculum
          track: trackCurriculum,
          cost: 20));
      expect(recalcRank(character).rank, 2);
      expect(mistsongAllowance(character), 2);
      expect(mistsongs(character), hasLength(1));

      character.advanceStack.add(Advance(
          type: advanceTypeTechnique,
          name: 'Stride the Waves',
          track: trackMistsong,
          cost: 0));
      expect(mistsongs(character), ['The Rushing Wave', 'Stride the Waves']);
      expect(xpSpent(character), 20);
      expect(recalcRank(character).rank, 2, reason: 'free rows earn nothing');
    });

    test('other schools have no mistsongs, whatever their advances say', () {
      character.school = 'Hida Defender School';
      character.advanceStack = [
        Advance(
            type: advanceTypeTechnique,
            name: 'The Rushing Wave',
            track: trackMistsong,
            cost: 0),
      ];
      expect(hasMistsongs(character), isFalse);
      expect(mistsongAllowance(character), 0);
    });

    testWidgets('the Advancement tab counts them and offers the next one',
        (tester) async {
      tester.view.physicalSize = const Size(900, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      ningyoBuild().assemble();
      await tester.pumpWidget(testApp(Scaffold(
        body: ListenableBuilder(
          listenable: character,
          // ignore: prefer_const_constructors
          builder: (context, _) => AdvancementTab(),
        ),
      )));
      await tester.pumpAndSettle();
      expect(find.text('Mistsongs'), findsOneWidget);
      expect(find.textContaining('1 of 1 learned'), findsOneWidget);
      // Nothing to choose at rank 1.
      expect(
          tester
              .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.add).at(1))
              .onPressed,
          isNull);

      character.advanceStack.add(Advance(
          type: advanceTypeSkill,
          name: 'Aesthetics',
          track: trackCurriculum,
          cost: 20));
      character.touch();
      await tester.pumpAndSettle();
      expect(find.textContaining('1 of 2 learned'), findsOneWidget);

      await tester.tap(find.byTooltip('Choose mistsong'));
      await tester.pumpAndSettle();
      // Preset to a free Water invocation; rank 2 is now open.
      await tester.enterText(find.byType(TextField).first, 'Stride');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stride the Waves'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
          find.widgetWithText(FilledButton, 'Add Advance'));
      await tester.tap(find.widgetWithText(FilledButton, 'Add Advance'));
      await tester.pumpAndSettle();

      expect(mistsongs(character), ['The Rushing Wave', 'Stride the Waves']);
      expect(character.advanceStack.last.cost, 0);
      expect(find.textContaining('2 of 2 learned'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('"Choose mistsong" on the rank-up snackbar still works after '
        'leaving the Advancement tab', (tester) async {
      tester.view.physicalSize = const Size(900, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      ningyoBuild().assemble();
      // 18 of the 20 XP to rank 2; Fitness (rank 1 curriculum) costs 2.
      character.advanceStack.add(Advance(
          type: advanceTypeSkill,
          name: 'Aesthetics',
          track: trackCurriculum,
          cost: 18));
      final showTab = ValueNotifier(true);
      await tester.pumpWidget(testApp(Scaffold(
        body: ListenableBuilder(
          listenable: Listenable.merge([character, showTab]),
          // The editor disposes tabs that are off screen.
          // ignore: prefer_const_constructors
          builder: (context, _) => showTab.value
              // ignore: prefer_const_constructors
              ? AdvancementTab()
              : const Center(child: Text('another tab')),
        ),
      )));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Fitness'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
          find.widgetWithText(FilledButton, 'Add Advance'));
      await tester.tap(find.widgetWithText(FilledButton, 'Add Advance'));
      await tester.pumpAndSettle();
      expect(find.textContaining('school rank is now 2'), findsOneWidget);
      expect(find.text('Choose mistsong'), findsOneWidget);

      showTab.value = false;
      await tester.pump();
      expect(find.text('another tab'), findsOneWidget);
      await tester.tap(find.text('Choose mistsong'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // The purchase page opened, preset to a free Water invocation.
      await tester.enterText(find.byType(TextField).first, 'Stride');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stride the Waves'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
          find.widgetWithText(FilledButton, 'Add Advance'));
      await tester.tap(find.widgetWithText(FilledButton, 'Add Advance'));
      await tester.pumpAndSettle();
      expect(mistsongs(character), ['The Rushing Wave', 'Stride the Waves']);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('the Techniques tab tags them', (tester) async {
      tester.view.physicalSize = const Size(900, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      ningyoBuild().assemble();
      await tester
          .pumpWidget(testApp(const Scaffold(body: TechniquesTab())));
      await tester.pumpAndSettle();
      expect(find.textContaining('Mistsong'), findsOneWidget);
      final card = find.ancestor(
          of: find.textContaining('Mistsong'), matching: find.byType(Card));
      expect(
          find.descendant(of: card, matching: find.text('The Rushing Wave')),
          findsOneWidget);
    });
  });

  group('the wizard pages', () {
    Future<void> pump(WidgetTester tester, WizardState wizard,
        {int page = 0}) async {
      tester.view.physicalSize = const Size(1400, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(
          NewCharacterWizard(initialState: wizard, initialPage: page)));
      await tester.pumpAndSettle();
    }

    testWidgets('a complete ningyo walks every page and finishes',
        (tester) async {
      await pump(tester, ningyoBuild());
      expect(
          find.text("1. Which clan's lands did your character grow up in?"),
          findsOneWidget);
      expect(find.text('2. Who is your family?'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      // The lone "Water Invocations" set is the mistsong pick.
      expect(find.text('Choose a starting technique: Water Invocations'),
          findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      // Page 3: a past instead of giri, Question 7 skipped.
      expect(find.text('5. What is your past, and how does it affect you?'),
          findsOneWidget);
      expect(find.text('7. Skipped for this character (Core p. 306).'),
          findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
      }
      // Page 6: an inherited item instead of a heritage roll.
      expect(find.text('Inherited item'), findsOneWidget);
      expect(find.text('Heritage table'), findsNothing);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Part 7: Death'), findsOneWidget);
      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();
      expect(character.clan, 'Ningyo');
      expect(mistsongs(character), ['The Rushing Wave']);
    });

    testWidgets('page 1 will not advance without the family picks',
        (tester) async {
      await pump(tester, ningyoBuild()..ningyoTradeSkills = ['Commerce', '']);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Part 1: Clan and Family'), findsOneWidget);
      expect(find.text('Choose two different Trade skills (Question 2).'),
          findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('page 6 requires the inherited item', (tester) async {
      await pump(tester, ningyoBuild()..ningyoHeirloom = '', page: 5);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Part 6: Ancestry and Family'), findsOneWidget);
      expect(find.text('Choose the item you inherited (Question 18).'),
          findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });
  });
}

import 'dart:convert';

import 'package:flutter/material.dart' hide Title;
import 'package:flutter_test/flutter_test.dart';
import 'package:paperblossoms/character.dart';
import 'package:paperblossoms/derived_stats.dart';
import 'package:paperblossoms/game_data.dart';
import 'package:paperblossoms/game_data_models.dart';
import 'package:paperblossoms/l10n/app_localizations.dart';
import 'package:paperblossoms/rules_constants.dart';
import 'package:paperblossoms/screens/add_title_page.dart';
import 'package:paperblossoms/screens/tab_advancement.dart';
import 'package:paperblossoms/shadow_brand.dart';
import 'package:paperblossoms/title_effects.dart';

import 'test_app.dart';

SocialAward award(String attribute, int base, [String? type, dynamic value]) =>
    SocialAward(
        awardAttribute: attribute,
        baseAward: base,
        constraint: type == null
            ? null
            : SocialAwardConstraint(type: type, value: value));

String saved() => jsonEncode(character.toJson());

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await gameData.load();
  });

  setUp(() {
    character.clear();
    character.school = 'Hida Defender School';
    character.techniques = ['Striking as Earth'];
    character.honor = 40;
    character.glory = 30;
    character.status = 35;
  });

  group('immediate effects', () {
    test('every granted trait and technique resolves', () {
      for (final entry in titleGrants.entries) {
        expect(gameData.titleByName(entry.key), isNotNull, reason: entry.key);
        expect(gameData.advDisadvByName(entry.value), isNotNull,
            reason: entry.value);
      }
      for (final entry in titleTechniqueGrants.entries) {
        expect(gameData.titleByName(entry.key), isNotNull, reason: entry.key);
        for (final name in entry.value) {
          expect(gameData.techniqueByName(name), isNotNull, reason: name);
        }
      }
    });

    test('Kagenari Master teaches two invocations at no cost', () {
      applyTitle(character, gameData.titleByName('Kagenari Master')!);
      expect(character.titles, ['Kagenari Master']);
      expect({
        for (final a in character.advanceStack) a.name: '${a.track}/${a.cost}'
      }, {
        'Cloak of Night': 'Kagenari Master/0',
        'Summon Fog': 'Kagenari Master/0',
      });
      expect(knownTechniques(character),
          containsAll(['Cloak of Night', 'Summon Fog']));
      // Free rows: no XP, no rank credit, no title credit.
      expect(xpSpent(character), 0);
      expect(recalcRank(character).curriculumXP, 0);
      expect(recalcTitle(character).titleXP, 0);
      expect(character.advanceStack.every((a) => a.isFree), isTrue);
    });

    test('a technique already known is not granted twice', () {
      character.techniques.add('Summon Fog');
      applyTitle(character, gameData.titleByName('Kagenari Master')!);
      expect(character.advanceStack.map((a) => a.name), ['Cloak of Night']);
      expect(knownTechniques(character).where((n) => n == 'Summon Fog'),
          hasLength(1));
    });

    test('the book\'s Jade Magistrate and Shadow Watch grant Dark Secret; '
        'the campaign Jade Magistrate does not', () {
      applyTitle(character, gameData.titleByName('Jade Magistrate')!);
      expect(character.titles, ['Jade Magistrate']);
      expect(character.advDisadv, isEmpty);

      applyTitle(character, gameData.titleByName('Jade Magistrate (HoS)')!);
      expect(character.advDisadv, ['Dark Secret']);
      // Held already: not added twice.
      applyTitle(character, gameData.titleByName('Shadow Watch')!);
      expect(character.advDisadv, ['Dark Secret']);
      expect(character.titles,
          ['Jade Magistrate', 'Jade Magistrate (HoS)', 'Shadow Watch']);
    });

    test('adding a title twice does nothing the second time', () {
      final title = gameData.titleByName('Kagenari Master')!;
      applyTitle(character, title);
      final once = saved();
      applyTitle(character, title);
      expect(saved(), once);
    });

    test('applyTitle leaves honor, glory and status alone', () {
      applyTitle(character, gameData.titleByName('Justicar')!);
      expect([character.honor, character.glory, character.status],
          [40, 30, 35]);
    });
  });

  group('awards', () {
    test('a gain with a ceiling stops there and never lowers', () {
      final a = award('glory', 5, 'max', 40);
      expect(awardedValue(30, a), 35);
      expect(awardedValue(38, a), 40);
      expect(awardedValue(45, a), 45);
    });

    test('a gain with a floor raises to at least the floor', () {
      final a = award('status', 10, 'min', 45);
      expect(awardedValue(30, a), 45);
      expect(awardedValue(40, a), 50);
    });

    test('a penalty with a floor stops there and never raises', () {
      final a = award('glory', -10, 'min', 20);
      expect(awardedValue(35, a), 25);
      expect(awardedValue(25, a), 20);
      expect(awardedValue(15, a), 15);
    });

    test('unconstrained, equals, between, and a capped penalty', () {
      expect(awardedValue(30, award('glory', 5)), 35);
      expect(awardedValue(60, award('status', 0, 'equals', 25)), 25);
      // The data keeps a range under the key "range", not "value".
      final between = SocialAward.fromJson({
        'award_attribute': 'status',
        'base_award': 15,
        'constraint': {
          'type': 'between',
          'range': [30, 40]
        },
      });
      expect(between.constraint!.range, (low: 30, high: 40));
      expect(between.toJson()['constraint'], {
        'type': 'between',
        'range': [30, 40]
      });
      expect(awardedValue(10, between), 30);
      expect(awardedValue(20, between), 35);
      expect(awardedValue(30, between), 40);
      final capped = award('status', -20, 'max', 30);
      expect(awardedValue(60, capped), 30);
      expect(awardedValue(40, capped), 20);
      // Never below zero or above 100.
      expect(awardedValue(5, award('status', -20)), 0);
      expect(awardedValue(95, award('glory', 20)), 100);
    });

    test('every bundled award parses to something appliable', () {
      for (final title in gameData.titles) {
        for (final a in effectiveAwards(title)) {
          expect(const ['honor', 'glory', 'status'],
              contains(a.awardAttribute.toLowerCase()),
              reason: title.name);
          expect(
              const [null, 'min', 'max', 'equals', 'between'],
              contains(a.constraint?.type),
              reason: title.name);
          expect(awardedValue(50, a), inInclusiveRange(0, 100),
              reason: title.name);
        }
      }
    });

    test('Twenty-Goblin Crab: the bundled between-range award is bounded',
        () {
      // The one "between" award in the data (Status +15, between 30 and 40).
      final title = gameData.titleByName('Twenty-Goblin Crab')!;
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(titleAwardsLabel(l10n, title), 'Status +15, between 30 and 40');
      character.status = 35;
      expect(titleAwardChanges(character, title),
          {'status': (from: 35, to: 40)});
      character.status = 10;
      expect(titleAwardChanges(character, title),
          {'status': (from: 10, to: 30)});
      applyTitleAwards(character, title);
      expect(character.status, 30);
    });

    test('every constrained award in the data carries its bound', () {
      for (final title in [...gameData.titles, ...gameData.hor.titles]) {
        for (final a in title.socialAwards) {
          final c = a.constraint;
          if (c == null) continue;
          if (c.type == 'between') {
            expect(c.range, isNotNull, reason: title.name);
          } else {
            expect(c.value, isA<num>(), reason: title.name);
          }
        }
      }
    });

    test('Justicar: Glory +5 and Status +10 to a minimum of 45', () {
      final title = gameData.titleByName('Justicar')!;
      expect(titleAwardChanges(character, title), {
        'glory': (from: 30, to: 35),
        'status': (from: 35, to: 45),
      });
      // Previewing changes nothing.
      expect([character.glory, character.status], [30, 35]);
      applyTitleAwards(character, title);
      expect([character.honor, character.glory, character.status],
          [40, 35, 45]);
    });

    test('an award that moves nothing reports nothing', () {
      character.glory = 45;
      final title = gameData.titleByName('Firebreaker')!; // glory +5 max 40
      expect(titleAwardChanges(character, title), isEmpty);
      expect(applyTitleAwards(character, title), isEmpty);
      expect(character.glory, 45);
      expect(effectiveAwards(gameData.titleByName('Kagenari Master')!),
          isEmpty);
    });

    test('labels read as the books print them', () {
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(awardLabel(l10n, award('status', 10, 'min', 45)),
          'Status +10, to a minimum of 45');
      expect(awardLabel(l10n, award('glory', -10, 'min', 20)),
          'Glory −10, to a minimum of 20');
      expect(awardLabel(l10n, award('glory', 5, 'max', 40)),
          'Glory +5, to a maximum of 40');
      expect(awardLabel(l10n, award('honor', 5)), 'Honor +5');
      expect(awardLabel(l10n, award('status', 0, 'equals', 25)),
          'Status set to 25');
      expect(
          titleAwardsLabel(l10n, gameData.titleByName('Justicar')!),
          'Glory +5; Status +10, to a minimum of 45');
      expect(titleAwardsLabel(l10n, gameData.titleByName('Kagenari Master')!),
          '');
    });
  });

  group('adding a title', () {
    Future<void> pumpTab(WidgetTester tester) async {
      tester.view.physicalSize = const Size(900, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(Scaffold(
        body: ListenableBuilder(
          listenable: character,
          // ignore: prefer_const_constructors
          builder: (context, _) => AdvancementTab(),
        ),
      )));
      await tester.pumpAndSettle();
    }

    Future<void> pickTitle(WidgetTester tester, String name) async {
      await tester.tap(find.byTooltip('Add title'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), name);
      await tester.pumpAndSettle();
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
    }

    Future<void> drainSnackbar(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }

    testWidgets('the picker shows each title\'s award', (tester) async {
      await pumpTab(tester);
      await tester.tap(find.byTooltip('Add title'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Justicar');
      await tester.pumpAndSettle();
      expect(
          find.textContaining('Glory +5; Status +10, to a minimum of 45'),
          findsOneWidget);
    });

    testWidgets('declining the award changes no values; Undo removes the '
        'title', (tester) async {
      await pumpTab(tester);
      final before = saved();
      await pickTitle(tester, 'Justicar');
      expect(find.text('Glory 30 → 35, Status 35 → 45'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();

      expect(character.titles, ['Justicar']);
      expect([character.glory, character.status], [30, 35]);
      expect(find.text('Added Justicar.'), findsOneWidget);
      // The row keeps the award in view for applying by hand.
      expect(find.textContaining('Award: Glory +5; Status +10'),
          findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(saved(), before);
      await drainSnackbar(tester);
    });

    testWidgets('Apply award moves the values as printed; Undo puts them back',
        (tester) async {
      await pumpTab(tester);
      final before = saved();
      await pickTitle(tester, 'Justicar');
      await tester.tap(find.text('Apply award'));
      await tester.pumpAndSettle();

      expect([character.honor, character.glory, character.status],
          [40, 35, 45]);
      expect(find.textContaining('Award applied: Glory 30 → 35, Status 35 → 45.'),
          findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(saved(), before);
      await drainSnackbar(tester);
    });

    testWidgets('Kagenari Master: no award to ask about, two free techniques',
        (tester) async {
      await pumpTab(tester);
      await pickTitle(tester, 'Kagenari Master');
      expect(find.byType(AlertDialog), findsNothing);
      expect(
          find.text('Added Kagenari Master. Learned at no cost: Cloak of '
              'Night, Summon Fog.'),
          findsOneWidget);
      expect(character.advanceStack, hasLength(2));
      expect(xpSpent(character), 0);
      await drainSnackbar(tester);
    });

    testWidgets('Shadow Branded: backing out of the brand adds no title',
        (tester) async {
      await pumpTab(tester);
      final before = saved();
      await pickTitle(tester, 'Shadow Branded');
      expect(find.text('Gain a shadow brand?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(saved(), before);
      expect(find.textContaining('Shadow Branded not added'), findsOneWidget);
      await drainSnackbar(tester);

      // ...and so does backing out of the inversion picker.
      await pickTitle(tester, 'Shadow Branded');
      await tester.tap(find.text('Choose inversion'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(saved(), before);
      await drainSnackbar(tester);
    });

    testWidgets('Shadow Branded: title, brand and free inversion arrive '
        'together and leave together', (tester) async {
      await pumpTab(tester);
      final before = saved();
      await pickTitle(tester, 'Shadow Branded');
      await tester.tap(find.text('Choose inversion'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Meld into Shadow'));
      await tester.pumpAndSettle();

      expect(character.titles, [titleShadowBranded]);
      expect(character.shadowBrand, isTrue);
      expect(knownInversions(character), ['Meld into Shadow']);
      expect(xpSpent(character), 0);
      expect(
          find.text('Added Shadow Branded. Shadow brand gained. Learned Meld '
              'into Shadow.'),
          findsOneWidget);
      expect(find.text('Buy inversion'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(saved(), before);
      await drainSnackbar(tester);
    });

    testWidgets('Shadow Branded while already branded: no second free '
        'inversion', (tester) async {
      gainShadowBrand(character, freeInversion: 'Meld into Shadow');
      await pumpTab(tester);
      await pickTitle(tester, 'Shadow Branded');
      expect(find.text('Gain a shadow brand?'), findsNothing);
      expect(character.titles, [titleShadowBranded]);
      expect(character.advanceStack, hasLength(1));
      expect(find.textContaining('Already shadow branded'), findsOneWidget);
      await drainSnackbar(tester);
    });
  });
}

import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paperblossoms/advance.dart';
import 'package:paperblossoms/character.dart';
import 'package:paperblossoms/derived_stats.dart';
import 'package:paperblossoms/game_data.dart';
import 'package:paperblossoms/rules_constants.dart';
import 'package:paperblossoms/screens/add_advance_page.dart';
import 'package:paperblossoms/screens/shadow_brand_flows.dart';
import 'package:paperblossoms/screens/tab_advancement.dart';
import 'package:paperblossoms/screens/tab_character_data.dart';
import 'package:paperblossoms/shadow_brand.dart';

import 'test_app.dart';

Advance inversion(String name, {String track = trackCurriculum}) => Advance(
    type: advanceTypeTechnique, name: name, track: track, cost: inversionXp);

Advance skill(String name, int cost) => Advance(
    type: advanceTypeSkill, name: name, track: trackCurriculum, cost: cost);

String saved() => jsonEncode(character.toJson());

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await gameData.load();
  });

  setUp(() {
    character.clear();
    character.school = 'Hida Defender School';
    // Earth 3 + Water 2: composure 10.
    character.baseRings = {
      ringAir: 1,
      ringEarth: 3,
      ringFire: 1,
      ringWater: 2,
      ringVoid: 1,
    };
    character.techniques = ['Striking as Earth'];
  });

  Future<void> pumpAdvancement(WidgetTester tester,
      {Size size = const Size(900, 2400)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(Scaffold(
      body: ListenableBuilder(
        listenable: character,
        // NOT const: an identical const child would skip the rebuild.
        // ignore: prefer_const_constructors
        builder: (context, _) => AdvancementTab(),
      ),
    )));
    await tester.pumpAndSettle();
  }

  /// Lets a snackbar's timer run out so the test can end.
  Future<void> drainSnackbar(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  /// The brand section's "Add…" button (unbranded characters).
  Future<void> openAddBrand(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Add…'));
    await tester.tap(find.text('Add…'));
    await tester.pumpAndSettle();
  }

  /// An item of the brand section's own menu (branded characters).
  Future<void> openMenu(WidgetTester tester, String item) async {
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(item));
    await tester.pumpAndSettle();
  }

  group('gaining a brand', () {
    testWidgets('an unbranded character sees the section and its Add button',
        (tester) async {
      await pumpAdvancement(tester);
      // Its own section, not something tucked under Titles.
      expect(find.text('Shadow brand'), findsOneWidget);
      expect(find.textContaining('No shadow brand.'), findsOneWidget);
      expect(find.text('Add…'), findsOneWidget);
      expect(find.text('Buy inversion'), findsNothing);
      expect(find.byTooltip('More'), findsNothing);
    });

    testWidgets('a brand can be added while a title is in progress',
        (tester) async {
      character.titles = ['Deathseeker'];
      await pumpAdvancement(tester);
      // The Titles "+" is blocked; the brand section is not.
      expect(
          tester
              .widget<IconButton>(
                  find.widgetWithIcon(IconButton, Icons.add).last)
              .onPressed,
          isNull);
      await openAddBrand(tester);
      expect(find.text('Gain a shadow brand?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    });

    testWidgets('cancelling at the first step changes nothing', (tester) async {
      await pumpAdvancement(tester);
      final before = saved();
      await openAddBrand(tester);
      expect(find.text('Gain a shadow brand?'), findsOneWidget);
      // First brand: no restore offer.
      expect(find.text('Restore previous brand'), findsNothing);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(saved(), before);
      expect(character.dirty, isFalse);
    });

    testWidgets('backing out of the inversion picker leaves no brand',
        (tester) async {
      await pumpAdvancement(tester);
      final before = saved();
      await openAddBrand(tester);
      await tester.tap(find.text('Choose inversion'));
      await tester.pumpAndSettle();
      expect(find.text('Free rank 1 inversion'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(saved(), before);
      expect(find.text('Buy inversion'), findsNothing);
    });

    testWidgets('brand and free inversion are committed together, with Undo',
        (tester) async {
      await pumpAdvancement(tester);
      final before = saved();
      await openAddBrand(tester);
      await tester.tap(find.text('Choose inversion'));
      await tester.pumpAndSettle();
      // Only rank 1 inversions are offered.
      expect(find.text('Shadow Separation'), findsNothing);
      await tester.tap(find.text('Meld into Shadow'));
      await tester.pumpAndSettle();

      expect(character.shadowBrand, isTrue);
      expect(knownInversions(character), ['Meld into Shadow']);
      expect(xpSpent(character), 0);
      expect(find.text('Shadow brand gained. Learned Meld into Shadow.'),
          findsOneWidget);
      // The section now shows the brand instead of the Add button.
      expect(find.text('Shadow brand'), findsOneWidget);
      expect(find.text('Add…'), findsNothing);
      expect(find.text('1 inversion known'), findsOneWidget);
      expect(
          find.text('Inversions up to rank 1 can be bought (6 XP each).'),
          findsOneWidget);
      expect(find.text('Technique · Shadow Brand · 0 XP'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(saved(), before);
      expect(find.text('Buy inversion'), findsNothing);
      await drainSnackbar(tester);
    });
  });

  group('Undo belongs to the state the action left', () {
    testWidgets('a later edit closes the snackbar instead of being reverted',
        (tester) async {
      await pumpAdvancement(tester);
      await openAddBrand(tester);
      await tester.tap(find.text('Choose inversion'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Meld into Shadow'));
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsOneWidget);

      // Saving does not count as a change: the Undo stays.
      character.markSaved();
      await tester.pump();
      expect(find.text('Undo'), findsOneWidget);

      // An edit elsewhere (here: Glory on the Character tab).
      character.glory = 55;
      character.touch();
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsNothing);
      expect(character.shadowBrand, isTrue);
      expect(character.glory, 55);
    });

    testWidgets('opening another character retires the Undo', (tester) async {
      await pumpAdvancement(tester);
      await openAddBrand(tester);
      await tester.tap(find.text('Choose inversion'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Meld into Shadow'));
      await tester.pumpAndSettle();

      character.loadFromJson({
        'name': 'Someone Else',
        'school': 'Hida Defender School',
        'titles': ['Deathseeker'],
      });
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsNothing);
      expect(character.name, 'Someone Else');
      expect(character.titles, ['Deathseeker']);
      expect(character.shadowBrand, isFalse);
    });
  });

  group('losing a brand', () {
    void branded() {
      gainShadowBrand(character, freeInversion: 'Meld into Shadow');
      character.advanceStack.add(inversion('Shadow Limbs'));
      character.dirty = false;
    }

    Future<void> openLoseDialog(WidgetTester tester) async {
      await openMenu(tester, 'Lose brand…');
      expect(find.text('Lose the shadow brand?'), findsOneWidget);
    }

    testWidgets('GM waives the penalty: inversions kept, Undo restores',
        (tester) async {
      branded();
      await pumpAdvancement(tester);
      final before = saved();
      await openLoseDialog(tester);
      await tester.tap(find.text('GM waives the penalty'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove brand'));
      await tester.pumpAndSettle();

      expect(character.shadowBrand, isFalse);
      expect(knownInversions(character), ['Meld into Shadow', 'Shadow Limbs']);
      expect(find.text('Shadow brand removed. Inversions kept.'),
          findsOneWidget);
      expect(find.text('Buy inversion'), findsNothing);
      expect(find.text('Add…'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(saved(), before);
      await drainSnackbar(tester);
    });

    testWidgets('added by mistake removes only the free inversion',
        (tester) async {
      branded();
      await pumpAdvancement(tester);
      await openLoseDialog(tester);
      await tester.tap(find.text('Added by mistake'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove brand'));
      await tester.pumpAndSettle();

      expect(character.shadowBrand, isFalse);
      expect(character.advanceStack.map((a) => a.name), ['Shadow Limbs']);
      expect(xpSpent(character), 6);
      expect(find.text('Shadow brand removed.'), findsOneWidget);
      await drainSnackbar(tester);
    });

    testWidgets('lost in play pre-fills the critical strike; cancelling it '
        'keeps the loss and says so', (tester) async {
      branded();
      await pumpAdvancement(tester);
      final spent = xpSpent(character);
      await openLoseDialog(tester);
      // The book's rule is the default choice and names the numbers.
      expect(find.textContaining('severity 12'), findsOneWidget);
      await tester.tap(find.text('Remove brand'));
      await tester.pumpAndSettle();

      expect(find.text('Critical strike'), findsOneWidget);
      expect(find.textContaining('Final severity 12'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(character.shadowBrand, isFalse);
      expect(knownInversions(character), isEmpty);
      expect(xpSpent(character), spent);
      expect(
          find.text(
              'Shadow brand lost. Critical strike (severity 12) not applied.'),
          findsOneWidget);
      // The rows say what they are and offer the way back.
      expect(find.text('Lost Technique · Curriculum · 6 XP'), findsOneWidget);
      expect(find.text('Lost Technique · Shadow Brand · 0 XP'), findsOneWidget);
      expect(find.byTooltip('Restore'), findsNWidgets(2));
      await drainSnackbar(tester);
    });

    testWidgets('applying the strike records it; Undo reverts loss and strike',
        (tester) async {
      branded();
      await pumpAdvancement(tester);
      final before = saved();
      await openLoseDialog(tester);
      await tester.tap(find.text('Remove brand'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      // A band that leaves a scar opens the scar picker; leave it unpicked.
      if (find.text('Undo').evaluate().isEmpty) {
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
      expect(character.shadowBrand, isFalse);
      expect(find.textContaining('Shadow brand lost. Severity 12'),
          findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(saved(), before);
      await drainSnackbar(tester);
    });
  });

  group('restoring', () {
    void lostBrand() {
      gainShadowBrand(character, freeInversion: 'Meld into Shadow');
      character.advanceStack.add(inversion('Shadow Limbs'));
      loseShadowBrand(character, BrandLossReason.lostInPlay);
    }

    testWidgets('Restore on a row gives one technique back, brand or not',
        (tester) async {
      lostBrand();
      await pumpAdvancement(tester);
      final spent = xpSpent(character);
      // Newest first: the first Restore belongs to Shadow Limbs.
      await tester.tap(find.byTooltip('Restore').first);
      await tester.pumpAndSettle();
      expect(character.shadowBrand, isFalse);
      expect(knownInversions(character), ['Shadow Limbs']);
      expect(xpSpent(character), spent);
      expect(find.text('Shadow Limbs restored.'), findsOneWidget);
      expect(find.byTooltip('Restore'), findsOneWidget);
      await drainSnackbar(tester);
    });

    testWidgets('Restore previous brand undoes a loss sessions later',
        (tester) async {
      lostBrand();
      await pumpAdvancement(tester);
      await openAddBrand(tester);
      expect(find.text('New brand'), findsOneWidget);
      await tester.tap(find.text('Restore previous brand'));
      await tester.pumpAndSettle();

      expect(character.shadowBrand, isTrue);
      expect(knownInversions(character), ['Meld into Shadow', 'Shadow Limbs']);
      expect(lostTechniques(character), isEmpty);
      expect(find.textContaining('Shadow brand restored with 2 inversions.'),
          findsOneWidget);
      expect(find.text('2 inversions known'), findsOneWidget);
      await drainSnackbar(tester);
    });

    testWidgets('a re-bought technique asks before swapping, and refunds the '
        'later purchase', (tester) async {
      lostBrand();
      character.shadowBrand = true;
      character.advanceStack.add(inversion('Shadow Limbs')); // bought again
      await pumpAdvancement(tester);
      expect(xpSpent(character), 12);

      // Rows newest first: re-buy (no Restore), lost Shadow Limbs, lost Meld.
      await tester.tap(find.byTooltip('Restore').first);
      await tester.pumpAndSettle();
      expect(find.text('Restore Shadow Limbs?'), findsOneWidget);
      expect(find.textContaining('bought again for 6 XP'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
      await tester.pumpAndSettle();

      expect(xpSpent(character), 6);
      expect(
          character.advanceStack.where((a) => a.name == 'Shadow Limbs').length,
          1);
      expect(knownInversions(character), ['Shadow Limbs']);
      await drainSnackbar(tester);
    });
  });

  group('deleting an advance', () {
    testWidgets('a delete that changes nothing needs no confirmation',
        (tester) async {
      character.advanceStack = [skill('Command', 2), skill('Courtesy', 2)];
      await pumpAdvancement(tester);
      await tester.tap(find.byTooltip('Remove').first); // newest: Courtesy
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(character.advanceStack.map((a) => a.name), ['Command']);
      expect(find.text('Removed Courtesy'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(character.advanceStack.map((a) => a.name), ['Command', 'Courtesy']);
      await drainSnackbar(tester);
    });

    testWidgets('a delete that lowers the school rank says so first',
        (tester) async {
      character.advanceStack = [skill('Command', 18), skill('Command', 2)];
      await pumpAdvancement(tester);
      expect(recalcRank(character).rank, 2);

      await tester.tap(find.byTooltip('Remove').last); // oldest: 18 XP
      await tester.pumpAndSettle();
      expect(find.text('Remove Command?'), findsOneWidget);
      expect(find.textContaining('Refunds 18 XP.'), findsOneWidget);
      expect(find.textContaining('School rank 2 → 1.'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(character.advanceStack, hasLength(2));

      await tester.tap(find.byTooltip('Remove').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();
      expect(character.advanceStack.single.cost, 2);
      expect(recalcRank(character).rank, 1);
      await drainSnackbar(tester);
    });

    testWidgets('refunding a lost title-track row warns the title reopens',
        (tester) async {
      character.shadowBrand = true;
      character.titles = [titleShadowBranded];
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
      await pumpAdvancement(tester);

      await tester.tap(find.byTooltip('Remove').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Refunds 6 XP.'), findsOneWidget);
      expect(
          find.textContaining('Shadow Branded reopens (18 of 24 XP); its '
              'ability is suspended until completed.'),
          findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(recalcTitle(character).currentTitle, '');
    });
  });

  group('buying', () {
    Future<void> pumpAddPage(WidgetTester tester,
        {String? type, String? option, String? track}) async {
      tester.view.physicalSize = const Size(900, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(AddAdvancePage(
          initialType: type, initialOption: option, initialTrack: track)));
      await tester.pumpAndSettle();
    }

    testWidgets('the purchase page says where the XP counts', (tester) async {
      character.shadowBrand = true;
      await pumpAddPage(tester,
          type: advanceTypeTechnique, option: 'Eyes of the Abyss');
      expect(find.text('Cost: 6 XP'), findsOneWidget);
      expect(
          find.text('Counts 3 XP toward school rank 1 (not in your '
              'curriculum).'),
          findsOneWidget);
    });

    testWidgets('an in-curriculum skill counts in full', (tester) async {
      await pumpAddPage(tester, type: advanceTypeSkill, option: 'Command');
      expect(find.text('Counts in full toward school rank 1.'), findsOneWidget);
    });

    testWidgets('the Title track with no title in progress is flagged',
        (tester) async {
      character.shadowBrand = true;
      await pumpAddPage(tester,
          type: advanceTypeTechnique,
          option: 'Eyes of the Abyss',
          track: trackTitle);
      expect(find.textContaining('No title in progress'), findsOneWidget);
    });

    testWidgets('a title in progress takes full or half credit', (tester) async {
      character.shadowBrand = true;
      character.titles = [titleShadowBranded];
      await pumpAddPage(tester,
          type: advanceTypeTechnique,
          option: 'Eyes of the Abyss',
          track: trackTitle);
      expect(find.text('Counts in full toward Shadow Branded.'), findsOneWidget);
    });

    testWidgets('re-buying a lost technique points at Restore', (tester) async {
      character.shadowBrand = true;
      character.advanceStack = [
        Advance(
            type: advanceTypeLostTechnique,
            name: 'Eyes of the Abyss',
            track: trackCurriculum,
            cost: 6),
      ];
      await pumpAddPage(tester,
          type: advanceTypeTechnique, option: 'Eyes of the Abyss');
      expect(find.textContaining('You lost this technique earlier'),
          findsOneWidget);
      // It is a pointer, not a block: the purchase stays available.
      final button = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Add Advance'));
      expect(button.onPressed, isNotNull);
    });

    testWidgets('Buy inversion uses the Title track only while Shadow '
        'Branded is in progress', (tester) async {
      character.shadowBrand = true;
      await pumpAdvancement(tester);
      await tester.tap(find.text('Buy inversion'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Meld into Shadow'));
      await tester.pumpAndSettle();
      expect(find.textContaining('toward school rank 1'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      character.titles = [titleShadowBranded];
      character.touch();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buy inversion'));
      await tester.pumpAndSettle();
      // The title opens ranks 1-3, so the list is longer: filter to it.
      await tester.enterText(find.byType(TextField).first, 'Meld');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Meld into Shadow'));
      await tester.pumpAndSettle();
      expect(find.text('Counts in full toward Shadow Branded.'), findsOneWidget);
    });
  });

  group('layout', () {
    testWidgets('the unbranded section fits a 320 px phone', (tester) async {
      await pumpAdvancement(tester, size: const Size(320, 3200));
      expect(tester.takeException(), isNull);
      expect(find.text('Add…'), findsOneWidget);
    });

    testWidgets('the brand section fits a 320 px phone', (tester) async {
      gainShadowBrand(character, freeInversion: 'Meld into Shadow');
      character.advanceStack.add(inversion('Shadow Limbs'));
      loseShadowBrand(character, BrandLossReason.lostInPlay);
      character.shadowBrand = true;
      await pumpAdvancement(tester, size: const Size(320, 3200));
      expect(tester.takeException(), isNull);
      expect(find.text('Buy inversion'), findsOneWidget);
      expect(find.byTooltip('Restore'), findsNWidgets(2));
    });
  });

  group('Unstable Imprint', () {
    Future<void> pumpCharacterTab(WidgetTester tester) async {
      tester.view.physicalSize = const Size(2000, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(Scaffold(
        body: ListenableBuilder(
          listenable: character,
          // ignore: prefer_const_constructors
          builder: (context, _) => CharacterDataTab(),
        ),
      )));
      await tester.pumpAndSettle();
    }

    testWidgets('no banner unless branded AND Compromised', (tester) async {
      character.strife = 11; // composure 10
      await pumpCharacterTab(tester);
      expect(find.text('Compromised'), findsOneWidget);
      expect(find.byType(UnstableImprintBanner), findsNothing);

      character.shadowBrand = true;
      character.strife = 10;
      character.touch();
      await tester.pumpAndSettle();
      expect(find.byType(UnstableImprintBanner), findsNothing);
    });

    testWidgets('with no inversions it says nothing happens', (tester) async {
      character.shadowBrand = true;
      character.strife = 11;
      await pumpCharacterTab(tester);
      expect(
          find.text('Unstable Imprint: you know no inversions, so nothing '
              'happens.'),
          findsOneWidget);
      expect(find.text('Roll'), findsNothing);
    });

    testWidgets('with one inversion it names it', (tester) async {
      gainShadowBrand(character, freeInversion: 'Meld into Shadow');
      character.strife = 11;
      await pumpCharacterTab(tester);
      expect(
          find.text('Unstable Imprint: Meld into Shadow occurs at '
              'magnitude 3.'),
          findsOneWidget);
      expect(find.text('Roll'), findsNothing);
    });

    testWidgets('with several it rolls, accepts a real die, and keeps the '
        'result until unmasked', (tester) async {
      gainShadowBrand(character, freeInversion: 'Meld into Shadow');
      character.advanceStack
          .addAll([inversion('Shadow Limbs'), inversion('Eyes of the Abyss')]);
      character.strife = 11;
      await pumpCharacterTab(tester);
      expect(
          find.text('Unstable Imprint: a random inversion you know occurs at '
              'magnitude 3.'),
          findsOneWidget);

      await tester.tap(find.text('Roll'));
      await tester.pumpAndSettle();
      // A numbered list in the order the sheet prints it.
      Finder inDialog(Finder f) =>
          find.descendant(of: find.byType(AlertDialog), matching: f);
      expect(inDialog(find.text('1')), findsOneWidget);
      expect(inDialog(find.text('3')), findsOneWidget);
      expect(find.textContaining('rolled'), findsOneWidget);
      // The player rolled a real die: tap that row instead.
      await tester.tap(find.descendant(
          of: find.byType(AlertDialog), matching: find.text('Shadow Limbs')));
      await tester.pumpAndSettle();
      expect(find.textContaining('rolled'), findsNothing);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(
          find.text('Unstable Imprint: Shadow Limbs occurs at magnitude 3.'),
          findsOneWidget);
      expect(find.text('Roll again'), findsOneWidget);
      // Nothing about the roll is saved.
      expect(jsonEncode(character.toJson()), isNot(contains('Imprint')));

      await tester.tap(find.text('Unmask'));
      await tester.pumpAndSettle();
      expect(find.byType(UnstableImprintBanner), findsNothing);
      // Compromised again later: a fresh banner, no stale result.
      character.strife = 11;
      character.touch();
      await tester.pumpAndSettle();
      expect(find.text('Roll'), findsOneWidget);
    });

    testWidgets('a seeded roll picks the same row every time', (tester) async {
      gainShadowBrand(character, freeInversion: 'Meld into Shadow');
      character.advanceStack.add(inversion('Shadow Limbs'));
      final expected = knownInversions(character)[rollImprint(2, Random(4))];
      String? result;
      await tester.pumpWidget(testApp(Builder(
        builder: (context) => ElevatedButton(
          onPressed: () async =>
              result = await unstableImprintFlow(context, rng: Random(4)),
          child: const Text('go'),
        ),
      )));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(result, expected);
    });

    testWidgets('the brand shows among the abilities with its summary',
        (tester) async {
      character.shadowBrand = true;
      await pumpCharacterTab(tester);
      expect(find.textContaining('Shadow Brand'), findsWidgets);
      expect(find.text('HoS p.107'), findsOneWidget);
      expect(find.textContaining('a random known inversion occurs at magnitude 3'),
          findsOneWidget);
    });
  });
}

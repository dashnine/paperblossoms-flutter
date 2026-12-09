import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paperblossoms/advance.dart';
import 'package:paperblossoms/character.dart';
import 'package:paperblossoms/derived_stats.dart';
import 'package:paperblossoms/game_data.dart';
import 'package:paperblossoms/item.dart';
import 'package:paperblossoms/rules_constants.dart';
import 'package:paperblossoms/screens/tab_advancement.dart';
import 'package:paperblossoms/screens/tab_bonds.dart';
import 'package:paperblossoms/screens/tab_equipment.dart';
import 'package:paperblossoms/screens/tab_personal_traits.dart';

import 'test_app.dart';

// Every trash can on the editor tabs: on a phone-width layout it asks first
// (a delete button sits under the scrolling thumb); on wider layouts it stays
// one click. Either way an Undo snackbar follows.

const phone = Size(390, 1600);
const desktop = Size(1200, 1600);

String saved() => jsonEncode(character.toJson());

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await gameData.load();
  });

  setUp(() {
    character.clear();
    character.school = 'Hida Defender School';
    character.clan = 'Crab';
    character.baseRings = {
      ringAir: 1,
      ringEarth: 3,
      ringFire: 2,
      ringWater: 1,
      ringVoid: 1,
    };
  });

  Future<void> pump(WidgetTester tester, Widget Function() tab, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(Scaffold(
      body: ListenableBuilder(
        listenable: character,
        builder: (context, _) => tab(),
      ),
    )));
    await tester.pumpAndSettle();
  }

  Future<void> drainSnackbar(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  /// Taps the first trash can and expects the phone confirmation for [name].
  Future<void> tapRemoveExpectingDialog(
      WidgetTester tester, String name) async {
    await tester.ensureVisible(find.byTooltip('Remove').first);
    await tester.tap(find.byTooltip('Remove').first);
    await tester.pumpAndSettle();
    expect(find.text('Remove $name?'), findsOneWidget);
    expect(find.text('You can undo this right afterwards.'), findsOneWidget);
  }

  group('traits', () {
    // ignore: prefer_const_constructors
    Widget tab() => PersonalTraitsTab();

    testWidgets('desktop: one click, and now an Undo that restores the place',
        (tester) async {
      character.advDisadv = ['Bluntness', 'Large Stature', 'Battle Trauma'];
      await pump(tester, tab, desktop);
      final before = saved();
      // Distinctions come first on the tab: Large Stature.
      await tester.tap(find.byTooltip('Remove').first);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(character.advDisadv, ['Bluntness', 'Battle Trauma']);
      expect(find.text('Removed Large Stature'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(character.advDisadv,
          ['Bluntness', 'Large Stature', 'Battle Trauma']);
      expect(saved(), before);
      await drainSnackbar(tester);
    });

    testWidgets('a priced trait takes its XP advance with it, and back',
        (tester) async {
      // Student of Akodo: 3 XP for a non-Lion, recorded as an advance.
      character.advanceStack = [
        Advance(
            type: advanceTypeSkill,
            name: 'Command',
            track: trackCurriculum,
            cost: 2),
      ];
      character.addTrait(gameData.advDisadvByName('Student of Akodo')!);
      character.advanceStack.add(Advance(
          type: advanceTypeSkill,
          name: 'Command',
          track: trackCurriculum,
          cost: 4));
      await pump(tester, tab, desktop);
      final before = saved();
      expect(xpSpent(character), 9);

      await tester.tap(find.byTooltip('Remove').first);
      await tester.pumpAndSettle();
      expect(character.advDisadv, isEmpty);
      expect(xpSpent(character), 6);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(xpSpent(character), 9);
      // The advance is back in its place in the purchase order.
      expect(character.advanceStack[1].name, 'Student of Akodo');
      expect(saved(), before);
      await drainSnackbar(tester);
    });

    testWidgets('phone: asks first; Cancel keeps the trait', (tester) async {
      character.advDisadv = ['Large Stature'];
      await pump(tester, tab, phone);
      final before = saved();
      await tapRemoveExpectingDialog(tester, 'Large Stature');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(saved(), before);
      expect(character.dirty, isFalse);

      await tapRemoveExpectingDialog(tester, 'Large Stature');
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();
      expect(character.advDisadv, isEmpty);
      expect(find.text('Undo'), findsOneWidget);
      await drainSnackbar(tester);
    });
  });

  group('equipment', () {
    // ignore: prefer_const_constructors
    Widget tab() => EquipmentTab();

    // The first bundled personal effect (a Bottle of Sake).
    String itemName() => gameData.personalEffects.first.name;

    void seed() {
      character.equipment = [
        Item.fromPersonalEffect(gameData.personalEffects.first),
      ];
    }

    testWidgets('desktop: one click with Undo, as before', (tester) async {
      seed();
      await pump(tester, tab, desktop);
      await tester.tap(find.byTooltip('Remove').first);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(character.equipment, isEmpty);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(character.equipment.single.name, itemName());
      await drainSnackbar(tester);
    });

    testWidgets('phone: asks first', (tester) async {
      seed();
      await pump(tester, tab, phone);
      await tapRemoveExpectingDialog(tester, itemName());
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(character.equipment, hasLength(1));

      await tapRemoveExpectingDialog(tester, itemName());
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();
      expect(character.equipment, isEmpty);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(character.equipment, hasLength(1));
      await drainSnackbar(tester);
    });
  });

  group('bonds', () {
    // ignore: prefer_const_constructors
    Widget tab() => BondsTab();

    testWidgets('phone asks; desktop does not', (tester) async {
      final name = gameData.bonds.first.name;
      character.bonds = [CharacterBond(name: name)];
      await pump(tester, tab, phone);
      await tapRemoveExpectingDialog(tester, name);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(character.bonds, hasLength(1));

      await pump(tester, tab, desktop);
      await tester.tap(find.byTooltip('Remove').first);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(character.bonds, isEmpty);
      await drainSnackbar(tester);
    });
  });

  group('advances', () {
    // ignore: prefer_const_constructors
    Widget tab() => AdvancementTab();

    Advance skill(String name, int cost) => Advance(
        type: advanceTypeSkill, name: name, track: trackCurriculum, cost: cost);

    testWidgets('phone: a plain delete asks once', (tester) async {
      character.advanceStack = [skill('Command', 2), skill('Courtesy', 2)];
      await pump(tester, tab, phone);
      await tapRemoveExpectingDialog(tester, 'Courtesy');
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(character.advanceStack.map((a) => a.name), ['Command']);
      await drainSnackbar(tester);
    });

    testWidgets('phone: a delete that changes the rank asks once, with the '
        'progress warning rather than the plain question', (tester) async {
      character.advanceStack = [skill('Command', 20)];
      await pump(tester, tab, phone);
      expect(recalcRank(character).rank, 2);
      await tester.ensureVisible(find.byTooltip('Remove').first);
      await tester.tap(find.byTooltip('Remove').first);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.textContaining('School rank 2 → 1.'), findsOneWidget);
      expect(find.text('You can undo this right afterwards.'), findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();
      // Straight to the removal: no second question.
      expect(find.byType(AlertDialog), findsNothing);
      expect(character.advanceStack, isEmpty);
      await drainSnackbar(tester);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paperblossoms/character.dart';
import 'package:paperblossoms/game_data.dart';
import 'package:paperblossoms/game_data_models.dart' as gm;
import 'package:paperblossoms/item.dart';
import 'package:paperblossoms/item_group.dart';
import 'package:paperblossoms/item_profile.dart';
import 'package:paperblossoms/screens/tab_equipment.dart';

import 'test_app.dart';

// The Equipment tab's item flows: edit, patterns, the book check. The rules
// behind them are tested without widgets in item_patterns_test.dart and
// item_editor_state_test.dart; these check the screens reach them.

const phone = Size(390, 1600);
const desktop = Size(1400, 1600);

List<Item> book(String name) {
  final weapon = gameData.weaponByName(name);
  if (weapon != null) {
    return [for (final grip in weapon.grips) Item.fromWeapon(weapon, grip)];
  }
  final armor = gameData.armorByName(name);
  if (armor != null) return [Item.fromArmor(armor)];
  return [Item.fromPersonalEffect(gameData.personalEffectByName(name)!)];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await gameData.load();
  });

  setUp(character.clear);

  Future<void> pump(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(Scaffold(
      body: ListenableBuilder(
        listenable: character,
        // ignore: prefer_const_constructors
        builder: (context, _) => EquipmentTab(),
      ),
    )));
    await tester.pumpAndSettle();
  }

  Future<void> drainSnackbar(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  Finder done() => find.widgetWithText(FilledButton, 'Done');

  testWidgets('cards offer Edit and Patterns…; a personal effect only gets '
      'Patterns… when one is made for it', (tester) async {
    character.equipment = [...book('Katana'), ...book('Chopsticks')];
    await pump(tester, phone);
    expect(find.text('Edit'), findsNWidgets(2));
    expect(find.text('Patterns…'), findsOneWidget);

    character.equipment = book('Blasting Powder (1 Charge)');
    character.touch();
    await tester.pumpAndSettle();
    expect(find.text('Patterns…'), findsOneWidget);
    // A personal effect now shows the qualities the book gives it.
    expect(find.text('Ceremonial, Forbidden to non-shugenja'), findsOneWidget);
  });

  testWidgets('a pattern goes on from the Patterns page, shows what it did, '
      'and Undo takes it off', (tester) async {
    character.equipment = book('Katana');
    final plain = character.equipment.first.deadliness;
    await pump(tester, phone);
    await tap(tester, find.text('Patterns…'));
    expect(find.text('Patterns: Katana'), findsOneWidget);

    await tap(tester, find.text('Add pattern…'));
    await tap(tester, find.text('Kakita Pattern'));
    // Made for a bladed weapon, the first on it: nothing to confirm.
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Deadliness +1, Rarity +4'), findsOneWidget);
    await tap(tester, done());

    expect(character.equipment.every((row) => row.deadliness > 0), isTrue);
    expect(character.equipment.first.deadliness, plain + 1);
    expect(find.text('Kakita Pattern: Deadliness +1, Rarity +4'),
        findsOneWidget);
    expect(find.text('Changed Katana'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(character.equipment.first.deadliness, plain);
    expect(character.equipment.first.patternBase, isNull);
    await drainSnackbar(tester);
  });

  testWidgets('an unusual pattern asks once, says why, and can still go on',
      (tester) async {
    character.equipment = book('Folding Fan');
    await pump(tester, phone);
    await tap(tester, find.text('Edit'));
    expect(find.text('Edit Item'), findsOneWidget);
    await tap(tester, find.text('Add pattern…'));
    await tap(tester, find.text('Kakita Pattern'));

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('It is made for bladed weapons, not for this item.'),
        findsOneWidget);
    expect(find.textContaining('apply it yourself'), findsOneWidget);
    await tap(tester, find.widgetWithText(FilledButton, 'Add'));
    await tap(tester, done());

    final fan = character.equipment.single;
    expect(fan.qualities, ['Resplendent', 'Kakita Pattern']);
    expect(fan.rarity, book('Folding Fan').single.rarity + 4);
    await drainSnackbar(tester);
  });

  testWidgets('an item can be renamed and annotated; leaving half way asks',
      (tester) async {
    character.equipment = book('Katana');
    await pump(tester, phone);
    await tap(tester, find.text('Edit'));
    expect(find.textContaining('it stays linked to its book entry'),
        findsOneWidget);
    await tester.enterText(
        find.widgetWithText(TextField, 'Notes'), 'Carried on the Wall.');
    await tester.pumpAndSettle();

    // Back out: it asks, and keeps editing.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Unsaved changes'), findsOneWidget);
    await tap(tester, find.text('Keep editing'));
    expect(find.text('Edit Item'), findsOneWidget);

    await tap(tester, done());
    expect(character.equipment.map((row) => row.description).toSet(),
        {'Carried on the Wall.'});
    expect(find.text('Carried on the Wall.'), findsOneWidget);
    await drainSnackbar(tester);
  });

  testWidgets('opening an item and tapping Done changes nothing and says '
      'nothing', (tester) async {
    character.equipment = book('Nagamaki');
    final before = [for (final row in character.equipment) row.toJson()];
    final rows = [...character.equipment];
    await pump(tester, phone);
    await tap(tester, find.text('Edit'));
    await tap(tester, done());
    expect(find.byType(SnackBar), findsNothing);
    expect(character.equipment, rows);
    expect([for (final row in character.equipment) row.toJson()], before);
  });

  testWidgets('the book check: a badge, never a popup; only ticked items '
      'are reset, with one Undo', (tester) async {
    final shuriken = book('Shuriken');
    shuriken.firstWhere((row) => row.grip.contains('thrown'))
      ..skill = 'Melee'
      ..rangeMin = 0
      ..rangeMax = 0;
    final katana = book('Katana')..first.damage = 9; // changed on purpose
    character.equipment = [...shuriken, ...katana];
    await pump(tester, phone);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(MaterialBanner), findsNothing);
    expect(find.byTooltip('2 items differ from the book'), findsOneWidget);

    await tap(tester, find.byTooltip('2 items differ from the book'));
    expect(find.text('Items that differ from the book'), findsOneWidget);
    expect(find.textContaining('Skill Melee → Ranged'), findsOneWidget);
    expect(tester.widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
        .every((tile) => tile.value == false), isTrue);
    await tap(tester, find.text('Shuriken'));
    await tap(tester, find.widgetWithText(FilledButton, 'Reset ticked items'));

    final thrown = character.equipment
        .firstWhere((row) => row.name == 'Shuriken' && row.grip.contains('thrown'));
    expect(thrown.skill, 'Ranged');
    expect((thrown.rangeMin, thrown.rangeMax), (1, 3));
    expect(character.equipment.firstWhere((row) => row.name == 'Katana').damage,
        9, reason: 'not ticked, not touched');
    expect(find.byTooltip('1 item differs from the book'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(
        character.equipment
            .firstWhere((row) => row.grip.contains('thrown'))
            .skill,
        'Melee');
    await drainSnackbar(tester);
  });

  testWidgets('a clean character has no badge', (tester) async {
    character.equipment = [...book('Katana'), ...book('Ashigaru Armor')];
    await pump(tester, phone);
    expect(find.byTooltip('Check items against the book'), findsOneWidget);
    expect(find.textContaining('differ'), findsNothing);
  });

  testWidgets('numbers the patterns no longer give: the item opens on the '
      'choice, and keeping them sticks', (tester) async {
    final rows = patternedRows(book('Katana'),
        const [OwnedPattern('Kakita Pattern', PatternMode.workedOut)]);
    for (final row in rows) {
      row.deadliness += 2;
    }
    character.equipment = rows;
    final saved = rows.first.deadliness;
    await pump(tester, phone);
    await tap(tester, find.text('Patterns…'));
    expect(find.text('These stats are not what the patterns give now'),
        findsOneWidget);
    expect(find.text('Add pattern…'), findsNothing);
    await tap(tester, find.text('Keep these stats'));
    expect(find.text('Label only: it does not change this item’s stats'),
        findsOneWidget);
    await tap(tester, done());
    expect(character.equipment.first.deadliness, saved);
    expect(ItemGroup(character.equipment).isOutOfDate, isFalse);
    await drainSnackbar(tester);
  });

  testWidgets('desktop: the table keeps patterns and notes in view and has '
      'the same actions', (tester) async {
    character.equipment = patternedRows([
      for (final row in book('Nagamaki')) row..description = 'A gift.',
    ], const [
      OwnedPattern('Kakita Pattern', PatternMode.workedOut)
    ]);
    await pump(tester, desktop);
    expect(find.byType(DataTable), findsOneWidget);
    expect(find.textContaining('Kakita Pattern: Deadliness +1'),
        findsOneWidget);
    expect(find.text('A gift.'), findsOneWidget);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byTooltip('Patterns…'), findsOneWidget);
    expect(find.byTooltip('Remove'), findsOneWidget);
    // What only one grip has stays on that grip's row.
    final oneHand =
        character.equipment.firstWhere((row) => row.grip == '1-hand');
    expect(hasQuality(oneHand.qualities, 'Cumbersome'), isTrue);
    expect(find.textContaining('Cumbersome'), findsOneWidget);
  });

  testWidgets('every language lays the edit page out at phone width',
      (tester) async {
    for (final locale in const ['en', 'fr', 'de', 'es']) {
      character.equipment = patternedRows(book('Nagamaki'), const [
        OwnedPattern('Kökejin\'s Heart of the Wind Pattern',
            PatternMode.workedOut),
        OwnedPattern('Fearsome Snarl Pattern', PatternMode.label),
      ]);
      tester.view.physicalSize = const Size(360, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(
        Scaffold(
          body: ListenableBuilder(
            listenable: character,
            // ignore: prefer_const_constructors
            builder: (context, _) => EquipmentTab(),
          ),
        ),
        locale: Locale(locale),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$locale tab');
      await tap(tester, find.byIcon(Icons.edit_outlined));
      expect(tester.takeException(), isNull, reason: '$locale edit page');
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('changing qualities keeps a quality\'s value, and a quality '
      'typed in the box can be unticked', (tester) async {
    character.equipment = book('Ballista');
    expect(character.equipment.first.qualities, contains('Prepare (2)'));
    await pump(tester, phone);
    await tap(tester, find.text('Edit'));
    await tap(tester, find.text('Change'));
    expect(find.widgetWithText(FilterChip, 'Prepare (2)'), findsOneWidget);
    await tap(tester, find.widgetWithText(FilterChip, 'Sacred'));
    await tap(tester, done());
    expect(character.equipment.first.qualities,
        containsAll(['Prepare (2)', 'Sacred']));
    await drainSnackbar(tester);

    await tap(tester, find.text('Edit'));
    await tap(tester, find.text('Change'));
    await tester.enterText(
        find.widgetWithText(TextField, 'Other qualities'),
        'wargear, Glows, Prepare (3)');
    await tester.pumpAndSettle();
    FilterChip chip(String label) =>
        tester.widget(find.widgetWithText(FilterChip, label));
    expect(chip('Wargear').selected, isTrue);
    expect(chip('Prepare (3)').selected, isTrue);
    await tap(tester, find.widgetWithText(FilterChip, 'Wargear'));
    expect(chip('Wargear').selected, isFalse);
    await tap(tester, done());
    final qualities = character.equipment.first.qualities;
    expect(qualities, containsAll(['Prepare (3)', 'Sacred', 'Glows']));
    expect(hasQuality(qualities, 'Wargear'), isFalse);
    await drainSnackbar(tester);
  });

  testWidgets('the auto-adjust switch: off gives the item its own stats back '
      'and the card says the pattern is a label', (tester) async {
    character.equipment = patternedRows(book('Wakizashi'),
        const [OwnedPattern('Ichirō Pattern', PatternMode.workedOut)]);
    final bookPrice = book('Wakizashi').first.price;
    await pump(tester, phone);
    expect(character.equipment.any((row) => row.qualities.contains('Ceremonial')),
        isFalse);
    await tap(tester, find.text('Patterns…'));
    expect(find.text('Auto-adjust item stats'), findsOneWidget);
    await tap(tester, find.byType(Switch));
    expect(find.text('Label only: it does not change this item’s stats'),
        findsOneWidget);
    await tap(tester, done());

    final rows = character.equipment;
    expect(rows.every((row) => hasQuality(row.qualities, 'Ceremonial')), isTrue);
    expect(rows.first.price, bookPrice);
    expect(rows.first.patternBase, isNull);
    expect(find.text('Ichirō Pattern (label only)'), findsOneWidget);
    await drainSnackbar(tester);

    // Removing the label changes nothing else.
    await tap(tester, find.text('Patterns…'));
    await tap(tester, find.byTooltip('Remove'));
    await tap(tester, done());
    expect(
        [for (final row in character.equipment) row.toJson()],
        [for (final row in book('Wakizashi')) row.toJson()]);
    await drainSnackbar(tester);
  });

  testWidgets('editing an auto-adjusted item says the fields are its base '
      'stats and shows what each becomes', (tester) async {
    final plain = book('Wakizashi');
    character.equipment = [
      ...patternedRows(book('Wakizashi'),
          const [OwnedPattern('Ichirō Pattern', PatternMode.workedOut)]),
      ...patternedRows(book('Katana'),
          const [OwnedPattern('Kakita Pattern', PatternMode.label)]),
    ];
    await pump(tester, phone);
    await tap(tester, find.text('Edit'));
    // Said at the top of the page and again beside the switch.
    expect(find.textContaining('You are editing its base stats'),
        findsNWidgets(2));
    // The fields hold the base; "Now" holds the result.
    expect(find.widgetWithText(TextField, '${plain.first.price}'),
        findsOneWidget);
    expect(find.text('Now ${(plain.first.price / 2).ceil()}'), findsOneWidget);
    expect(find.text('Now ${plain.first.rarity - 1}'), findsOneWidget);
    expect(find.text('Ceremonial, Razor-edged'), findsOneWidget);
    expect(find.text('Now Razor-edged'), findsOneWidget);

    // Switched off, there is nothing to explain.
    await tap(tester, find.byType(Switch));
    expect(find.textContaining('You are editing its base stats'), findsNothing);
    expect(find.textContaining('Now '), findsNothing);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    // A label adjusts nothing, so its item has no notice either.
    await tap(tester, find.text('Edit').last);
    expect(find.text('Edit Item'), findsOneWidget);
    expect(find.textContaining('You are editing its base stats'), findsNothing);
  });

  testWidgets('a patterned item can be added in one step, and Undo takes it '
      'away', (tester) async {
    await pump(tester, phone);
    await tap(tester, find.byTooltip('Add item'));
    await tap(tester, find.text('Choose from book…'));
    await tester.enterText(find.byType(TextField).first, 'Katana');
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(ListTile, 'Katana'));
    await tap(tester, find.text('Add pattern…'));
    await tap(tester, find.text('Kakita Pattern'));
    expect(find.textContaining('You are editing its base stats'),
        findsNWidgets(2));
    await tap(tester, find.widgetWithText(FilledButton, 'Add (2 grips)'));

    expect(character.equipment, hasLength(2));
    expect(character.equipment.first.deadliness,
        book('Katana').first.deadliness + 1);
    expect(find.text('Added Katana'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(character.equipment, isEmpty);
    await drainSnackbar(tester);
  });

  testWidgets('a pattern\'s rules text shows on the item: its imported '
      'description, or where the book has it when none is imported',
      (tester) async {
    character.equipment = patternedRows(book('Wakizashi'),
        const [OwnedPattern('Ichirō Pattern', PatternMode.workedOut)]);
    await pump(tester, phone);
    // Nothing imported: the pointer to the book.
    expect(find.text('Also has effects in play: see FoV p.94'), findsOneWidget);

    gameData.descriptions.add(const gm.Description(
        name: 'Ichirō Pattern',
        shortDesc: 'Badger mass production.',
        description: 'Made in half the usual crafting time.'));
    addTearDown(() => gameData.descriptions
        .removeWhere((d) => d.name == 'Ichirō Pattern'));
    character.touch();
    await tester.pumpAndSettle();
    expect(find.text('Made in half the usual crafting time.'), findsOneWidget);
    expect(find.textContaining('Also has effects in play'), findsNothing);

    // The pattern's own card carries the whole description too.
    await tap(tester, find.text('Patterns…'));
    expect(find.text('Badger mass production.'), findsOneWidget);
    expect(find.text('Made in half the usual crafting time.'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    // The wide table keeps to one line and puts the rest on hover.
    tester.view.physicalSize = desktop;
    await tester.pumpAndSettle();
    expect(find.text('Badger mass production.'), findsOneWidget);
    expect(
        tester
            .widgetList<Tooltip>(find.byType(Tooltip))
            .any((tip) => (tip.message ?? '')
                .contains('Made in half the usual crafting time.')),
        isTrue);
  });

  testWidgets('flipping the switch on the edit page does not move it: the '
      'notice appearing above keeps the page where it was', (tester) async {
    character.equipment = patternedRows(book('Wakizashi'),
        const [OwnedPattern('Ichirō Pattern', PatternMode.label)]);
    await pump(tester, const Size(390, 844));
    await tap(tester, find.text('Edit'));
    expect(find.textContaining('You are editing its base stats'), findsNothing);
    await tester.ensureVisible(find.byType(Switch));
    await tester.pumpAndSettle();
    final before = tester.getTopLeft(find.byType(Switch)).dy;
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(tester.getTopLeft(find.byType(Switch)).dy, closeTo(before, 1.0));
    // And what the switch means for the fields is said right beside it.
    expect(find.textContaining('You are editing its base stats'),
        findsNWidgets(2));
  });

  testWidgets('a pattern\'s line says what it does beside the others, and a '
      'label card says what switching it on would do', (tester) async {
    character.equipment = patternedRows(book('Katana'), const [
      OwnedPattern('Kenzō Blade', PatternMode.workedOut),
      OwnedPattern('Yasunori Steel', PatternMode.workedOut),
      OwnedPattern('Kakita Pattern', PatternMode.label),
    ]);
    await pump(tester, phone);
    // Yasunori Steel says the blade can never be Resplendent.
    expect(
        character.equipment
            .any((row) => hasQuality(row.qualities, 'Resplendent')),
        isFalse);
    expect(find.textContaining('Kenzō Blade:'), findsOneWidget);
    expect(find.textContaining('gains Resplendent'), findsNothing);
    expect(find.textContaining('Resplendent cancelled by Yasunori Steel'),
        findsOneWidget);

    await tap(tester, find.text('Patterns…'));
    expect(find.text('Label only: it does not change this item’s stats'),
        findsOneWidget);
    expect(find.text('Switched on, it applies: Deadliness +1, Rarity +4'),
        findsOneWidget);
  });

  testWidgets('a sword given a name of its own is still its book item: the '
      'card says what it is and keeps the book description', (tester) async {
    gameData.descriptions.add(const gm.Description(
        name: 'Katana', description: 'The soul of a samurai.'));
    addTearDown(
        () => gameData.descriptions.removeWhere((d) => d.name == 'Katana'));
    character.equipment = book('Katana');
    await pump(tester, phone);
    await tap(tester, find.text('Edit'));
    await tester.enterText(
        find.widgetWithText(TextField, 'Name'), "Grandfather's Sword");
    await tester.pumpAndSettle();
    expect(find.text('Book item: Katana, under a name of its own.'),
        findsOneWidget);
    expect(find.text('Reset to book values'), findsOneWidget);
    await tap(tester, done());

    expect(character.equipment.map((row) => row.name).toSet(),
        {"Grandfather's Sword"});
    expect(character.equipment.first.toJson()['book_name'], 'Katana');
    expect(find.text("Grandfather's Sword"), findsOneWidget);
    expect(find.text('Katana'), findsOneWidget);
    expect(find.text('The soul of a samurai.'), findsOneWidget);
    await drainSnackbar(tester);
  });

  testWidgets('the book check says which book entry a renamed item is '
      'measured against', (tester) async {
    final rows = [
      for (final row in book('Katana'))
        Item.fromJson(row.toJson()
          ..['name'] = "Grandfather's Sword"
          ..['book_name'] = 'Katana')
    ];
    rows.first.damage = 9;
    character.equipment = rows;
    await pump(tester, phone);
    await tap(tester, find.byTooltip('1 item differs from the book'));
    expect(find.text("Grandfather's Sword"), findsOneWidget);
    expect(find.text('Katana'), findsOneWidget);
    expect(find.textContaining('Damage 9 →'), findsOneWidget);
  });
}

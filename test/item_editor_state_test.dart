import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:paperblossoms/game_data.dart';
import 'package:paperblossoms/item.dart';
import 'package:paperblossoms/item_group.dart';
import 'package:paperblossoms/item_patterns.dart';
import 'package:paperblossoms/item_profile.dart';
import 'package:paperblossoms/rules_constants.dart';
import 'package:paperblossoms/screens/item_editor_state.dart';

List<Item> bookItem(String name) {
  final weapon = gameData.weaponByName(name);
  if (weapon != null) {
    return [for (final grip in weapon.grips) Item.fromWeapon(weapon, grip)];
  }
  final armor = gameData.armorByName(name);
  if (armor != null) return [Item.fromArmor(armor)];
  return [Item.fromPersonalEffect(gameData.personalEffectByName(name)!)];
}

List<Map<String, dynamic>> json(List<Item> rows) =>
    [for (final row in rows) row.toJson()];

ItemEditorState editing(List<Item> rows) =>
    ItemEditorState.editing(ItemGroup(rows));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await gameData.load();
  });

  group('opening and closing without a change', () {
    test('is not dirty and rebuilds the very same rows, grip for grip', () {
      for (final name in ['Katana', 'Nagamaki', 'Jian', 'Shuriken',
          'Ashigaru Armor', 'Folding Fan', 'Kakita Katana']) {
        final rows = bookItem(name);
        final state = editing(rows);
        expect(state.isDirty, isFalse, reason: name);
        expect(json(state.result), json(rows), reason: name);
      }
    });

    test('a patterned item too', () {
      final rows = patternedRows(bookItem('Nagamaki'),
          const [OwnedPattern('Kakita Pattern', PatternMode.workedOut)]);
      final state = editing(rows);
      expect(state.isDirty, isFalse);
      expect(json(state.result), json(rows));
    });
  });

  group('what only one grip has', () {
    test('a grip quality stays on its grip when a shared one is toggled', () {
      final rows = bookItem('Nagamaki'); // Cumbersome one-handed only
      final oneHand = rows.firstWhere((r) => r.grip == '1-hand');
      final twoHand = rows.firstWhere((r) => r.grip == '2-hand');
      expect(hasQuality(oneHand.qualities, 'Cumbersome'), isTrue);
      expect(hasQuality(twoHand.qualities, 'Cumbersome'), isFalse);

      final state = editing(rows);
      expect(hasQuality(state.qualities, 'Cumbersome'), isFalse);
      state.setQualities([...state.qualities, 'Sacred']);
      state.setQualities(withoutQuality(state.qualities, 'Sacred'));
      expect(json(state.result), json(rows));

      state.setQualities([...state.qualities, 'Sacred']);
      final result = state.result;
      expect(result.every((r) => hasQuality(r.qualities, 'Sacred')), isTrue);
      expect(hasQuality(result[rows.indexOf(twoHand)].qualities, 'Cumbersome'),
          isFalse);
    });

    test('a thrown grip keeps its own skill when the weapon skill changes',
        () {
      final state = editing(bookItem('Shuriken'));
      state.skill = 'Unarmed';
      state.skill = 'Melee';
      final thrown =
          state.result.firstWhere((row) => row.grip.contains('thrown'));
      expect(thrown.skill, 'Ranged');
    });
  });

  group('editing', () {
    test('a name, notes and a number change the item and nothing else', () {
      final rows = bookItem('Katana');
      final state = editing(rows)
        ..name = "Grandfather's Sword"
        ..notes = 'Returned from the Wall.';
      state.grips.first.stats[ItemStat.damage] = 9;
      expect(state.isDirty, isTrue);
      final result = state.result;
      expect(result.map((r) => r.name).toSet(), {"Grandfather's Sword"});
      expect(result.first.description, 'Returned from the Wall.');
      expect(result.first.damage, 9);
      expect(result.last.damage, rows.last.damage);
      expect(rows.first.name, 'Katana', reason: 'the owned rows are copies');
    });

    test('numbers typed on a patterned item are the item before its patterns',
        () {
      final rows = patternedRows(bookItem('Katana'),
          const [OwnedPattern('Kenzō Blade', PatternMode.workedOut)]);
      final state = editing(rows);
      final plain = bookItem('Katana').first;
      expect(state.grips.first.stats[ItemStat.damage], plain.damage);
      state.grips.first.stats[ItemStat.damage] = plain.damage + 2;
      expect(state.result.first.damage, plain.damage + 1);
    });

    test('free-typed qualities and a made-up item survive', () {
      final state = ItemEditorState.adding(
          [Item(type: itemTypeWeapon, name: '', grip: '1-hand')])
        ..name = 'Sky Cutter'
        ..notes = 'Sings in the rain.';
      state.setQualities(['Sacred', 'Sings', 'sacred', 'Glows (dimly)']);
      final item = state.result.single;
      expect(item.qualities, ['Sacred', 'Sings', 'Glows (dimly)']);
      expect(item.description, 'Sings in the rain.');
      expect(Item.fromJson(item.toJson()).toJson(), item.toJson());
      expect(editing([item]).isDirty, isFalse);
    });

    test('a pattern name typed among the qualities is a label', () {
      final state = editing(bookItem('Katana'));
      state.setQualities([...state.qualities, 'Kakita Pattern']);
      expect(state.qualities, isNot(contains('Kakita Pattern')));
      final group = state.resultGroup;
      expect(group.patterns.single.mode, PatternMode.label);
      expect(group.first.deadliness, bookItem('Katana').first.deadliness);
    });
  });

  group('patterns', () {
    test('adding works the numbers out; removing restores them exactly', () {
      final rows = bookItem('Katana');
      final state = editing(rows)..addPattern('Kakita Pattern');
      expect(state.isDirty, isTrue);
      expect(state.result.first.deadliness, rows.first.deadliness + 1);
      expect(state.result.first.rarity, rows.first.rarity + 4);
      state.removePattern('Kakita Pattern');
      expect(state.isDirty, isFalse);
      expect(json(state.result), json(rows));
    });

    test('a label changes no number, and the same pattern is not added twice',
        () {
      final rows = bookItem('Katana');
      final state = editing(rows)
        ..addPattern('Kakita Pattern', workedOut: false)
        ..addPattern('Kakita Pattern');
      expect(state.patterns.length, 1);
      expect(state.result.first.deadliness, rows.first.deadliness);
      expect(state.result.first.patternBase, isNull);
    });

  });

  group('reset to book values', () {
    test('a made-up item has nothing to reset to', () {
      final state = ItemEditorState.adding(
          [Item(type: itemTypeWeapon, name: 'Sky Cutter', grip: '1-hand')]);
      expect(state.canReset, isFalse);
    });

    test('puts back the book numbers and keeps name, notes, an heirloom '
        'quality and the pattern', () {
      final rows = bookItem('Nagamaki');
      for (final row in rows) {
        // As the Add page used to save it: one list on every grip.
        row.qualities = withQualities(
            [for (final r in rows) ...r.qualities], ['Sacred']);
        row.damage = 1;
        row.description = 'Heirloom.';
      }
      final state = editing(rows)..addPattern('Kakita Pattern');
      expect(state.canReset, isTrue);
      state.resetToBook();
      final book = bookItem('Nagamaki');
      final result = state.result;
      for (var i = 0; i < book.length; i++) {
        expect(result[i].damage, book[i].damage);
        expect(result[i].deadliness, book[i].deadliness + 1);
        expect(result[i].description, 'Heirloom.');
        expect(hasQuality(result[i].qualities, 'Sacred'), isTrue);
        expect(hasQuality(result[i].qualities, 'Cumbersome'),
            hasQuality(book[i].qualities, 'Cumbersome'));
      }
      expect(state.resultGroup.patterns.single.mode, PatternMode.workedOut);
    });

  });

  group('numbers the patterns no longer give', () {
    List<Item> stale() {
      final rows = patternedRows(bookItem('Katana'),
          const [OwnedPattern('Kakita Pattern', PatternMode.workedOut)]);
      return [for (final row in rows) row..deadliness = row.deadliness + 2];
    }

    test('nothing changes until the player chooses', () {
      final rows = stale();
      final state = editing(rows);
      expect(state.needsChoice, isTrue);
      expect(state.isDirty, isFalse);
      expect(state.result, same(rows));
    });

    test('keeping them makes the patterns labels, and the choice sticks', () {
      final rows = stale();
      final state = editing(rows)..keepNumbers();
      final kept = state.result;
      expect(kept.first.deadliness, rows.first.deadliness);
      expect(kept.first.patternBase, isNull);
      expect(ItemGroup(kept).patterns.single.mode, PatternMode.label);
      // A later edit of something else does not bring the update back.
      state.notes = 'Chipped.';
      expect(state.result.first.deadliness, rows.first.deadliness);
      expect(editing(state.result).needsChoice, isFalse);
    });

    test('updating gives what the patterns give today', () {
      final state = editing(stale())..update();
      expect(state.result.first.deadliness,
          bookItem('Katana').first.deadliness + 1);
      expect(editing(state.result).needsChoice, isFalse);
    });
  });

  group('found in review', () {
    test('independent patterns stay worked out when another becomes a label',
        () {
      final state = editing(bookItem('Katana'))
        ..addPattern('Kakita Pattern')
        ..addPattern('Agasha Pattern');
      state.setWorkedOut('Kakita Pattern', false);
      expect(
          state.resultGroup.patterns
              .firstWhere((p) => p.name == 'Agasha Pattern')
              .mode,
          PatternMode.workedOut);
    });

    test('notes are the item\'s: rows that disagree do not make an untouched '
        'item dirty', () {
      final rows = bookItem('Katana');
      rows.last.description = 'Only on the second row.';
      expect(editing(rows).isDirty, isFalse);
    });
  });

  group('the auto-adjust switch', () {
    const ichiro = 'Ichirō Pattern';

    test('off gives back what the pattern took: an Ichirō wakizashi is '
        'Ceremonial again, at its own price and rarity', () {
      final rows = bookItem('Wakizashi');
      expect(hasQuality(rows.first.qualities, 'Ceremonial'), isTrue);
      final state = editing(rows)..addPattern(ichiro);
      expect(hasQuality(state.result.first.qualities, 'Ceremonial'), isFalse);
      expect(state.result.first.price, (rows.first.price / 2).ceil());

      state.setWorkedOut(ichiro, false);
      final off = state.result;
      expect(sameProfiles(off, rows), isTrue);
      expect(off.first.qualities.last, ichiro, reason: 'still on, as a label');
      expect(off.first.patternBase, isNull);

      state.removePattern(ichiro);
      expect(json(state.result), json(rows));
    });

    test('off, saved, reopened and on again applies the pattern once', () {
      final rows = bookItem('Wakizashi');
      final once = (editing(rows)..addPattern(ichiro)).result;
      final off = (editing(once)..setWorkedOut(ichiro, false)).result;
      final on = (editing(off)..setWorkedOut(ichiro, true)).result;
      expect(json(on), json(once));
      expect(on.first.price, (rows.first.price / 2).ceil());
    });

    test('a label whose stats already include the pattern (a save that went '
        'through an older build) is counted once when switched on, and '
        'taking it off gives the book item back', () {
      final rows = bookItem('Wakizashi');
      final once = (editing(rows)..addPattern(ichiro)).result;
      final older = [
        for (final row in once)
          Item.fromJson(row.toJson()..remove('pattern_base'))
      ];
      final state = editing(older);
      expect(state.patterns.single.mode, PatternMode.label);
      state.setWorkedOut(ichiro, true);
      expect(sameProfiles(state.result, once), isTrue);
      state.removePattern(ichiro);
      expect(sameProfiles(state.result, rows), isTrue);
    });

    test('on a made-up item it is applied to the stats as typed', () {
      final custom = Item(
          type: itemTypeWeapon,
          name: 'Sky Cutter',
          grip: '1-hand',
          deadliness: 4,
          rarity: 5,
          qualities: ['Kakita Pattern']);
      final state = editing([custom])..setWorkedOut('Kakita Pattern', true);
      expect(state.result.single.deadliness, 5);
      state.setWorkedOut('Kakita Pattern', false);
      expect(state.result.single.deadliness, 4);
    });

    test('with two patterns, switching one off leaves exactly the other', () {
      final rows = bookItem('Nagamaki');
      const a = "Kökejin's Heart of the Wind Pattern";
      const b = 'Yasunori Steel';
      final both = editing(rows)
        ..addPattern(a)
        ..addPattern(b);
      both.setWorkedOut(a, false);
      final onlyB = (editing(rows)..addPattern(b)).result;
      expect(sameProfiles(both.result, onlyB), isTrue);
      both.setWorkedOut(a, true);
      expect(
          sameProfiles(both.result,
              (editing(rows)..addPattern(a)..addPattern(b)).result),
          isTrue);
    });

    test('a reset to book values leaves each switch as it was', () {
      final rows = bookItem('Katana');
      final state = editing(rows)
        ..addPattern('Kakita Pattern', workedOut: false)
        ..addPattern('Agasha Pattern');
      state.grips.first.stats[ItemStat.damage] = 9;
      state.resetToBook();
      final modes = {
        for (final p in state.resultGroup.patterns) p.name: p.mode
      };
      expect(modes, {
        'Kakita Pattern': PatternMode.label,
        'Agasha Pattern': PatternMode.workedOut,
      });
      expect(state.result.first.damage, rows.first.damage);
      expect(state.result.first.deadliness, rows.first.deadliness);
    });
  });

  // Every pattern on every book weapon, armor and a few personal effects:
  // whatever is done with a pattern, taking it off gives the item back.
  group('every pattern on every book item', () {
    late List<List<Item>> items;
    setUpAll(() {
      items = [
        for (final weapon in gameData.weapons)
          [for (final grip in weapon.grips) Item.fromWeapon(weapon, grip)],
        for (final armor in gameData.armor) [Item.fromArmor(armor)],
        for (final name in ['Blasting Powder (1 Charge)', 'Folding Fan',
            'Chopsticks', 'Drafting Paper'])
          bookItem(name),
      ];
    });

    void forAll(void Function(List<Item> rows, String pattern, String where) f) {
      for (final rows in items) {
        for (final pattern in gameData.itemPatterns) {
          f(rows, pattern.name, '${rows.first.name} + ${pattern.name}');
        }
      }
    }

    test('add then remove is the item again', () {
      forAll((rows, pattern, where) {
        final state = editing(rows)..addPattern(pattern);
        state.removePattern(pattern);
        expect(state.isDirty, isFalse, reason: where);
        expect(sameProfiles(state.result, rows), isTrue, reason: where);
      });
    });

    test('saved, reopened and removed is the item again', () {
      forAll((rows, pattern, where) {
        final saved = (editing(rows)..addPattern(pattern)).result;
        final copies = [for (final row in saved) Item.fromJson(row.toJson())];
        final state = editing(copies);
        expect(state.needsChoice, isFalse, reason: where);
        expect(state.isDirty, isFalse, reason: where);
        state.removePattern(pattern);
        expect(sameProfiles(state.result, rows), isTrue, reason: where);
      });
    });

    test('off is the item as typed; off then on is the same as on; no '
        'sequence of switches and saves applies a pattern twice', () {
      forAll((rows, pattern, where) {
        final once = (editing(rows)..addPattern(pattern)).result;
        final off = (editing(once)..setWorkedOut(pattern, false)).result;
        expect(sameProfiles(off, rows), isTrue, reason: '$where: off');
        var current = off;
        for (var i = 0; i < 2; i++) {
          current = (editing(current)..setWorkedOut(pattern, true)).result;
          expect(sameProfiles(current, once), isTrue, reason: '$where: on');
          current = (editing(current)..setWorkedOut(pattern, false)).result;
          expect(sameProfiles(current, rows), isTrue, reason: '$where: off');
        }
      });
    });

    test('as a label it changes nothing', () {
      forAll((rows, pattern, where) {
        final state = editing(rows)..addPattern(pattern, workedOut: false);
        expect(sameProfiles(state.result, rows), isTrue, reason: where);
        state.removePattern(pattern);
        expect(state.isDirty, isFalse, reason: where);
      });
    });

    test('after an older build dropped the base, switching on does not '
        'apply it again and removing it gives the book item', () {
      forAll((rows, pattern, where) {
        final once = (editing(rows)..addPattern(pattern)).result;
        final older = [
          for (final row in once)
            Item.fromJson(row.toJson()..remove('pattern_base'))
        ];
        final state = editing(older)..setWorkedOut(pattern, true);
        expect(sameProfiles(state.result, once), isTrue, reason: where);
        state.removePattern(pattern);
        // Where a quality is the only mark the pattern leaves (Shirogane's
        // Sacred on a personal effect with no listed rarity), nothing says
        // whether it was the pattern's or the item's own, and the item
        // keeps it rather than lose an heirloom's.
        final changes = recomputeProfile(
                rows.first, [gameData.itemPatternByName(pattern)!])
            .changes;
        final onlyAQuality = changes.isNotEmpty &&
            changes.every((change) => change is QualityGained);
        expect(sameProfiles(state.result, onlyAQuality ? once : rows), isTrue,
            reason: where);
      });
    });

    test('a reset to book values of a patterned, hand-changed item is the '
        'book item made in the pattern', () {
      forAll((rows, pattern, where) {
        final once = (editing(rows)..addPattern(pattern)).result;
        final state = editing(once);
        state.price = state.price + 7;
        for (final grip in state.grips) {
          grip.stats[ItemStat.damage] = grip.stats[ItemStat.damage]! + 3;
          grip.stats[ItemStat.physicalResistance] =
              grip.stats[ItemStat.physicalResistance]! + 3;
        }
        state.resetToBook();
        expect(sameProfiles(state.result, once), isTrue, reason: where);
      });
    });
  });

  // The invariant behind every pattern control: as long as the player does
  // not type new stats, the item is always its book entry made in whichever
  // patterns are switched on, however the controls were used to get there.
  test('any sequence of add, remove, switch, save and reopen leaves the item '
      'equal to its book entry made in the patterns that are switched on',
      () {
    final random = Random(20261210);
    final names = [for (final p in gameData.itemPatterns) p.name];
    for (final item in ['Katana', 'Nagamaki', 'Wakizashi', 'Tetsubō', 'Yumi',
        'Shuriken', 'Ashigaru Armor', 'Plated Armor', 'Folding Fan']) {
      for (var run = 0; run < 60; run++) {
        final book = bookItem(item);
        var state = editing(bookItem(item));
        final model = <String, PatternMode>{};
        final steps = <String>[];
        for (var step = 0; step < 14; step++) {
          final pattern = names[random.nextInt(names.length)];
          switch (random.nextInt(5)) {
            case 0:
              final on = random.nextBool();
              state.addPattern(pattern, workedOut: on);
              model.putIfAbsent(pattern,
                  () => on ? PatternMode.workedOut : PatternMode.label);
              steps.add('add $pattern ${on ? 'on' : 'label'}');
            case 1:
              state.removePattern(pattern);
              model.remove(pattern);
              steps.add('remove $pattern');
            case 2 || 3:
              if (model.isEmpty) continue;
              final target = model.keys.elementAt(random.nextInt(model.length));
              final on = random.nextBool();
              state.setWorkedOut(target, on);
              model[target] = on ? PatternMode.workedOut : PatternMode.label;
              steps.add('switch $target ${on ? 'on' : 'off'}');
            default:
              state = editing([
                for (final row in state.result) Item.fromJson(row.toJson())
              ]);
              expect(state.needsChoice, isFalse, reason: '$item: $steps');
              steps.add('save and reopen');
          }
          final expected = patternedRows(book, [
            for (final MapEntry(:key, :value) in model.entries)
              OwnedPattern(key, value)
          ]);
          expect(sameProfiles(state.result, expected), isTrue,
              reason: '$item: $steps');
          expect({
            for (final p in state.resultGroup.patterns) p.name: p.mode
          }, model, reason: '$item: $steps');
        }
      }
    }
  });

  group('found in the second review', () {
    const ichiro = 'Ichirō Pattern';

    test('a base stat changed under a pattern is an edit, even when the '
        'adjusted stat comes to the same', () {
      final saved = (editing(bookItem('Wakizashi'))..addPattern(ichiro)).result;
      final state = editing(saved);
      expect(state.isDirty, isFalse);
      state.price = 16; // halves to 8, as 15 did
      expect(state.result.first.price, saved.first.price);
      expect(state.isDirty, isTrue);
      expect(state.result.first.patternBase!.profile.price, 16);

      // Likewise a quality the pattern takes off anyway.
      final other = editing(saved);
      other.setQualities(withoutQuality(other.qualities, 'Ceremonial'));
      expect(other.isDirty, isTrue);
      other.setWorkedOut(ichiro, false);
      expect(hasQuality(other.result.first.qualities, 'Ceremonial'), isFalse);
    });

    test('two patterns saved by an older build are each counted once, in '
        'either order, with or without a save between', () {
      final rows = bookItem('Wakizashi');
      const kakita = 'Kakita Pattern';
      final both = (editing(rows)
            ..addPattern(ichiro)
            ..addPattern(kakita))
          .result;
      List<Item> older() => [
            for (final row in both)
              Item.fromJson(row.toJson()..remove('pattern_base'))
          ];
      for (final order in [
        [ichiro, kakita],
        [kakita, ichiro]
      ]) {
        for (final saveBetween in [false, true]) {
          var state = editing(older());
          state.setWorkedOut(order[0], true);
          expect(sameProfiles(state.result, both), isTrue,
              reason: '$order first');
          if (saveBetween) state = editing(state.result);
          state.setWorkedOut(order[1], true);
          expect(sameProfiles(state.result, both), isTrue,
              reason: '$order both, saved between: $saveBetween');
          state
            ..removePattern(ichiro)
            ..removePattern(kakita);
          expect(sameProfiles(state.result, rows), isTrue,
              reason: '$order removed');
        }
      }
    });

    test('an older-build label on a book item keeps the item\'s name, notes, '
        'category and unknown keys when it is switched on', () {
      final once = (editing(bookItem('Wakizashi'))..addPattern(ichiro)).result;
      final older = [
        for (final (i, row) in once.indexed)
          Item.fromJson(row.toJson()
            ..remove('pattern_base')
            ..['later_key'] = i
            ..['description'] = 'Heirloom.')
      ];
      final state = editing(older)..setWorkedOut(ichiro, true);
      final result = state.result;
      expect([for (final row in result) row.extra['later_key']], [0, 1]);
      expect(result.first.description, 'Heirloom.');
      expect(sameProfiles(result, once), isTrue);
    });

    test('an heirloom\'s own quality is not taken for a pattern\'s when the '
        'pattern leaves no other mark', () {
      final satchel = bookItem('Scroll Satchel').single;
      expect(satchel.rarity, 0);
      satchel.qualities = [...satchel.qualities, 'Sacred', 'Shirogane Jade Inlay'];
      final state = editing([satchel])
        ..setWorkedOut('Shirogane Jade Inlay', true)
        ..removePattern('Shirogane Jade Inlay');
      expect(hasQuality(state.result.single.qualities, 'Sacred'), isTrue);
    });

    test('a katana made in the Kakita pattern and renamed "Kakita Katana" '
        'keeps showing and applying the pattern it carries', () {
      final rows = bookItem('Katana');
      final state = editing(rows)
        ..addPattern('Kakita Pattern')
        ..name = 'Kakita Katana';
      final group = state.resultGroup;
      expect(group.patterns.single.mode, PatternMode.workedOut);
      expect(group.first.deadliness, rows.first.deadliness + 1);
      expect(group.isOutOfDate, isFalse);
      expect(ItemGroup([
        for (final row in state.result) Item.fromJson(row.toJson())
      ]).isOutOfDate, isFalse);
    });

    test('a book Kakita Katana renamed, its pattern switched on, and named '
        'back is the book item again', () {
      final rows = bookItem('Kakita Katana');
      final state = editing(rows)..name = 'Grandfather';
      state.setWorkedOut('Kakita Pattern', true);
      state.name = 'Kakita Katana';
      expect(state.isDirty, isFalse);
      expect(json(state.result), json(rows));
    });

    test('a base left on one grip only, or one that adjusts nothing, does '
        'not make an untouched item dirty or out of date', () {
      final rows = patternedRows(bookItem('Katana'),
          const [OwnedPattern('Kakita Pattern', PatternMode.workedOut)]);
      final half = [
        rows.first,
        Item.fromJson(rows.last.toJson()..remove('pattern_base')),
      ];
      final state = editing(half);
      expect(state.needsChoice, isFalse);
      expect(state.isDirty, isFalse);

      final empty = [
        for (final row in rows)
          Item.fromJson(row.toJson()
            ..['pattern_base'] = {
              ...(row.toJson()['pattern_base'] as Map),
              'applied': <String>[],
            })
      ];
      expect(empty.first.patternBase, isNull);
      expect(ItemGroup(empty).isOutOfDate, isFalse);
      expect(editing(empty).isDirty, isFalse);
    });
  });

  group('an item given a name of its own', () {
    const named = "Grandfather's Sword";

    test('stays the book item it was made from, and the save says so only '
        'then', () {
      final rows = bookItem('Katana');
      expect(rows.first.toJson().containsKey('book_name'), isFalse);
      final state = editing(rows)..name = named;
      final result = state.result;
      expect(result.first.bookName, 'Katana');
      expect(result.first.toJson()['book_name'], 'Katana');
      final loaded = [for (final r in result) Item.fromJson(r.toJson())];
      expect(loaded.first.bookName, 'Katana');
      expect(ItemGroup(loaded).bookRows, isNotNull);

      // Named back, the key goes and the save is the book item's again.
      final back = editing(loaded)..name = 'Katana';
      expect(json(back.result), json(rows));
    });

    test('made up, or given another book item\'s name, it has no book item '
        'of its own', () {
      final custom = ItemEditorState.adding(
          [Item(type: itemTypeWeapon, name: '', grip: '1-hand')])
        ..name = named;
      expect(custom.result.single.toJson().containsKey('book_name'), isFalse);
      expect(custom.canReset, isFalse);

      final other = editing(bookItem('Katana'))..name = 'Wakizashi';
      expect(other.result.first.toJson().containsKey('book_name'), isFalse);
      expect(other.result.first.bookName, 'Wakizashi');
    });

    test('a new item named before it is added keeps the link too', () {
      final state = ItemEditorState.adding(bookItem('Katana'))..name = named;
      expect(state.result.first.bookName, 'Katana');
    });

    test('can be reset to its book values and is covered by the book check, '
        'under its own name', () {
      final rows = (editing(bookItem('Katana'))..name = named).result;
      expect(ItemGroup(rows).differsFromBook, isFalse);
      rows.first.damage = 9;
      final group = ItemGroup(rows);
      expect(group.differsFromBook, isTrue);
      final reset = group.resetToBook!;
      expect(reset.first.name, named);
      expect(reset.first.bookName, 'Katana');
      expect(reset.first.damage, bookItem('Katana').first.damage);

      final state = editing(rows);
      expect(state.canReset, isTrue);
      state.resetToBook();
      expect(state.name, named);
      expect(state.result.first.damage, bookItem('Katana').first.damage);
      expect(state.result.first.bookName, 'Katana');
    });

    test('is judged for patterns as the book item it is', () {
      final ono = (editing(bookItem('Ono'))..name = 'Splitter').result.first;
      final bokken =
          (editing(bookItem('Bokken'))..name = 'Old Oak').result.first;
      final kakita = gameData.itemPatternByName('Kakita Pattern')!;
      expect(isBookItem(ono), isTrue);
      expect(patternFits(kakita, ono), isTrue, reason: 'an ax, by name');
      expect(patternFits(kakita, bokken), isFalse, reason: 'wooden');
    });

    test('a label whose stats already include its pattern is counted once '
        'when switched on, because the item still knows its book entry', () {
      final rows = bookItem('Wakizashi');
      final once = (editing(rows)
            ..name = named
            ..addPattern('Ichirō Pattern'))
          .result;
      final older = [
        for (final row in once)
          Item.fromJson(row.toJson()..remove('pattern_base'))
      ];
      final state = editing(older)..setWorkedOut('Ichirō Pattern', true);
      expect(sameProfiles(state.result, once), isTrue);
      state.removePattern('Ichirō Pattern');
      expect(sameProfiles(state.result, rows), isTrue);
      expect(state.result.first.name, named);
    });

    test('without the key (a save an older build re-saved) it is a made-up '
        'item, as it was before this work', () {
      final rows = (editing(bookItem('Katana'))..name = named).result;
      final older = [
        for (final row in rows) Item.fromJson(row.toJson()..remove('book_name'))
      ];
      final group = ItemGroup(older);
      expect(group.bookRows, isNull);
      expect(group.differsFromBook, isFalse);
      expect(editing(older).isDirty, isFalse);
      expect(older.first.damage, rows.first.damage);
    });
  });

  group('found in the review of the book link', () {
    const named = "Grandfather's Sword";
    List<Item> reload(List<Item> rows) =>
        [for (final row in rows) Item.fromJson(row.toJson())];

    test('a renamed item whose book entry is not in the data just now opens '
        'unchanged and keeps its link', () {
      final rows = [
        for (final row in bookItem('Katana'))
          Item.fromJson(row.toJson()
            ..['name'] = 'GS'
            ..['book_name'] = 'Gone Homebrew Sword')
      ];
      final state = editing(rows);
      expect(state.isDirty, isFalse);
      expect(state.result.first.toJson()['book_name'], 'Gone Homebrew Sword');
      state.notes = 'Still mine.';
      expect(state.result.first.toJson()['book_name'], 'Gone Homebrew Sword');
      expect(state.canReset, isFalse);
    });

    test('the link follows a reset: a Katana named "Wakizashi" and reset to '
        'book values is a Wakizashi under whatever name comes next', () {
      final state = editing(bookItem('Katana'))..name = 'Wakizashi';
      expect(state.origin, '');
      state.resetToBook();
      expect(state.result.first.damage, bookItem('Wakizashi').first.damage);
      state.name = 'Wakizashi of Doom';
      expect(state.origin, 'Wakizashi');
      expect(ItemGroup(state.result).differsFromBook, isFalse);

      // Without the reset it is still the Katana it was.
      final kept = editing(bookItem('Katana'))..name = 'Wakizashi';
      kept.name = 'Wakizashi of Doom';
      expect(kept.origin, 'Katana');
      expect(ItemGroup(kept.result).differsFromBook, isFalse);
    });

    test('typing a book name does not link a made-up item, and the hint '
        'promises a link only where a rename would keep one', () {
      final custom = ItemEditorState.adding(
          [Item(type: itemTypeWeapon, name: '', grip: '1-hand')])
        ..name = 'Katana';
      expect(custom.keepsBookLink, isFalse);
      custom.name = 'Katana of Doom';
      expect(custom.origin, '');

      final katana = editing(bookItem('Katana'));
      expect(katana.keepsBookLink, isTrue);
      katana.name = 'Wakizashi';
      expect(katana.keepsBookLink, isFalse);
      katana.name = named;
      expect(katana.keepsBookLink, isFalse);
      expect(katana.origin, 'Katana');
    });

    test('a Kakita Katana under a name of its own is still made in its '
        'pattern: built in, written on the item for older builds, and gone '
        'from it when the item is named back, even in a later edit', () {
      final book = bookItem('Kakita Katana');
      for (final state in [
        editing(bookItem('Kakita Katana'))..name = named,
        ItemEditorState.adding(bookItem('Kakita Katana'))..name = named,
      ]) {
        final saved = reload(state.result);
        expect(saved.first.qualities, contains('Kakita Pattern'));
        final group = ItemGroup(saved);
        expect(group.patterns.single.name, 'Kakita Pattern');
        expect(group.patterns.single.mode, PatternMode.builtIn,
            reason: 'not a second pattern, and not one to switch on');
        expect(group.differsFromBook, isFalse);
        expect(editing(saved).isDirty, isFalse);
        // It counts toward the two the rules allow, and cannot be re-added.
        final again = editing(saved)..addPattern('Kakita Pattern');
        expect(again.isDirty, isFalse);

        final back = editing(saved)..name = 'Kakita Katana';
        expect(json(back.result), json(book));
      }
    });

    test('renamed within one edit, switched on by the player and named back, '
        'it is the book item again', () {
      final rows = bookItem('Kakita Katana');
      final state = editing(rows)..name = 'Grandfather';
      state.setWorkedOut('Kakita Pattern', true);
      state.name = 'Kakita Katana';
      expect(state.isDirty, isFalse);
      expect(json(state.result), json(rows));
    });

    test('what an older build really leaves: it drops the base and the book '
        'link together, and the item is a made-up one with a label', () {
      final rows = bookItem('Wakizashi');
      final once = (editing(rows)
            ..name = named
            ..addPattern('Ichirō Pattern'))
          .result;
      final older = [
        for (final row in once)
          Item.fromJson(row.toJson()
            ..remove('pattern_base')
            ..remove('book_name'))
      ];
      final group = ItemGroup(older);
      expect(group.patterns.single.mode, PatternMode.label);
      expect(group.bookRows, isNull);
      expect(sameProfiles(older, once), isTrue, reason: 'stats intact');
      expect(editing(older).isDirty, isFalse);
      // With no book entry to explain the stats, switching on applies the
      // pattern to them as they are: the documented limit of this case.
      final state = editing(older)..setWorkedOut('Ichirō Pattern', true);
      expect(state.result.first.price, (once.first.price / 2).ceil());

      // The same for a renamed Kakita Katana: its pattern is then a label.
      final kakita = (editing(bookItem('Kakita Katana'))..name = named).result;
      final plain = [
        for (final row in kakita)
          Item.fromJson(row.toJson()..remove('book_name'))
      ];
      expect(ItemGroup(plain).patterns.single.mode, PatternMode.label);
      expect(plain.first.deadliness, bookItem('Kakita Katana').first.deadliness);
    });
  });
}

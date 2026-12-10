import 'package:flutter_test/flutter_test.dart';
import 'package:paperblossoms/game_data.dart';
import 'package:paperblossoms/game_data_models.dart';
import 'package:paperblossoms/item.dart';
import 'package:paperblossoms/item_group.dart';
import 'package:paperblossoms/item_patterns.dart';
import 'package:paperblossoms/item_profile.dart';
import 'package:paperblossoms/rules_constants.dart';

// Every expectation here is the printed rule: Shadowlands pp. 29 and 109,
// Path of Waves p. 117, Celestial Realms p. 105, Fields of Victory
// pp. 93-94, Hand of Secrets p. 99, and Core p. 241 for qualities.

ItemPattern pattern(String name) => gameData.itemPatternByName(name)!;

/// The first grip row of a book weapon, or a book armor / personal effect.
Item book(String name) => bookItem(name).first;

List<Item> bookItem(String name) {
  final weapon = gameData.weaponByName(name);
  if (weapon != null) {
    return [for (final grip in weapon.grips) Item.fromWeapon(weapon, grip)];
  }
  final armor = gameData.armorByName(name);
  if (armor != null) return [Item.fromArmor(armor)];
  return [Item.fromPersonalEffect(gameData.personalEffectByName(name)!)];
}

ItemProfile made(Item base, List<String> names) =>
    recomputeProfile(base, [for (final n in names) pattern(n)]).profile;

List<OwnedPattern> worked(List<String> names) =>
    [for (final n in names) OwnedPattern(n, PatternMode.workedOut)];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await gameData.load();
  });

  group('each pattern on an item it is made for', () {
    test('Kakita: +1 deadliness, rarity +4, and exactly the book Kakita Katana',
        () {
      final katana = book('Katana');
      final result = made(katana, ['Kakita Pattern']);
      expect(result[ItemStat.deadliness], katana.deadliness + 1);
      expect(result.rarity, katana.rarity + 4);
      expect(result.price, katana.price);
      expect(result, profileOf(book('Kakita Katana')));
    });

    test('Kenzō Blade: +1 deadliness, -1 damage, Resplendent', () {
      final katana = book('Katana');
      final result = made(katana, ['Kenzō Blade']);
      expect(result[ItemStat.deadliness], katana.deadliness + 1);
      expect(result[ItemStat.damage], katana.damage - 1);
      expect(hasQuality(result.qualities, 'Resplendent'), isTrue);
      expect(result.rarity, katana.rarity + 5);
    });

    test('Shirogane Jade Inlay: Sacred; a weapon loses deadliness, armor '
        'loses physical resistance, and neither reports a missing number', () {
      final katana = book('Katana');
      final blade = recomputeProfile(katana, [pattern('Shirogane Jade Inlay')]);
      expect(blade.profile[ItemStat.deadliness], katana.deadliness - 1);
      expect(hasQuality(blade.profile.qualities, 'Sacred'), isTrue);
      expect(blade.changes.whereType<NotShown>(), isEmpty);

      final armor = book('Ashigaru Armor');
      final plate = recomputeProfile(armor, [pattern('Shirogane Jade Inlay')]);
      expect(plate.profile[ItemStat.physicalResistance],
          armor.physicalResistance - 1);
      expect(plate.changes.whereType<NotShown>(), isEmpty);
    });

    test("Uchema's Technique: loses Cumbersome and 1 physical resistance", () {
      final armor = bookItem('Plated Armor').first;
      expect(hasQuality(armor.qualities, 'Cumbersome'), isTrue);
      final result = made(armor, ["Uchema's Technique"]);
      expect(hasQuality(result.qualities, 'Cumbersome'), isFalse);
      expect(result[ItemStat.physicalResistance], armor.physicalResistance - 1);
    });

    test('Yasunori Steel: Durable, or +1 deadliness when already Durable; '
        'never Ceremonial, Cumbersome or Resplendent', () {
      final katana = book('Katana'); // Ceremonial, Razor-edged
      expect(hasQuality(katana.qualities, 'Durable'), isFalse);
      final plain = made(katana, ['Yasunori Steel']);
      expect(hasQuality(plain.qualities, 'Durable'), isTrue);
      expect(hasQuality(plain.qualities, 'Ceremonial'), isFalse);
      expect(plain[ItemStat.deadliness], katana.deadliness);

      final tetsubo = book('Tetsubō'); // Cumbersome, Durable, Wargear
      expect(hasQuality(tetsubo.qualities, 'Durable'), isTrue);
      final sturdy = made(tetsubo, ['Yasunori Steel']);
      expect(sturdy[ItemStat.deadliness], tetsubo.deadliness + 1);
      expect(hasQuality(sturdy.qualities, 'Cumbersome'), isFalse);
      expect(sturdy.qualities.where((q) => sameQuality(q, 'Durable')).length, 1);
    });

    test('Pit-Forged Obsidian: +1 damage, +1 deadliness, Unholy', () {
      final katana = book('Katana');
      final result = made(katana, ['Pit-Forged Obsidian']);
      expect(result[ItemStat.damage], katana.damage + 1);
      expect(result[ItemStat.deadliness], katana.deadliness + 1);
      expect(hasQuality(result.qualities, 'Unholy'), isTrue);
      expect(result.rarity, katana.rarity + 4);
    });

    test('Spirit of the Qamarist: +1 supernatural resistance', () {
      final armor = book('Ashigaru Armor');
      expect(
          made(armor, ['Spirit of the Qamarist Pattern'])[
              ItemStat.supernaturalResistance],
          armor.supernaturalResistance + 1);
    });

    test('Ghostlands Yodhaniya: +1 damage', () {
      final club = book('Tetsubō');
      expect(made(club, ['Ghostlands Yodhaniya Pattern'])[ItemStat.damage],
          club.damage + 1);
    });

    test("Kökejin's Heart of the Wind: Razor-edged and Durable", () {
      final yari = book('Yari');
      final result = made(yari, ["Kökejin's Heart of the Wind Pattern"]);
      expect(hasQuality(result.qualities, 'Razor-edged'), isTrue);
      expect(hasQuality(result.qualities, 'Durable'), isTrue);
      expect(result.rarity, yari.rarity + 5);
    });

    test('Concealment: Wargear, no Ceremonial or Resplendent, -1 '
        'supernatural resistance to a minimum of 0', () {
      final armor = book('Ashigaru Armor');
      expect(armor.supernaturalResistance, 0);
      final result = made(armor, ['Concealment Pattern']);
      expect(hasQuality(result.qualities, 'Wargear'), isTrue);
      expect(result[ItemStat.supernaturalResistance], 0);
    });

    test('Deadly Fangs: Cumbersome and +1 deadliness', () {
      final yari = book('Yari');
      final result = made(yari, ['Deadly Fangs Pattern']);
      expect(hasQuality(result.qualities, 'Cumbersome'), isTrue);
      expect(result[ItemStat.deadliness], yari.deadliness + 1);
    });

    test('Fearsome Snarl: loses Concealable, gains Wargear', () {
      final knife = book('Knife');
      expect(hasQuality(knife.qualities, 'Concealable'), isTrue);
      final result = made(knife, ['Fearsome Snarl Pattern']);
      expect(hasQuality(result.qualities, 'Concealable'), isFalse);
      expect(hasQuality(result.qualities, 'Wargear'), isTrue);
    });

    test('Ichirō: price halved rounding up in its own unit, rarity -1 to a '
        'minimum of 1, never Ceremonial or Resplendent', () {
      final katana = book('Katana');
      final result = made(katana, ['Ichirō Pattern']);
      expect(result.price, (katana.price / 2).ceil());
      expect(result.unit, katana.unit);
      expect(result.rarity, katana.rarity - 1);
      expect(hasQuality(result.qualities, 'Ceremonial'), isFalse);

      final odd = Item(
          type: itemTypeWeapon, name: 'Odd', price: 15, unit: 'koku', rarity: 1);
      final cheap = made(odd, ['Ichirō Pattern']);
      expect(cheap.price, 8);
      expect(cheap.rarity, 1, reason: 'to a minimum of 1');
      expect(made(odd..price = 1, ['Ichirō Pattern']).price, 1);
    });

    test('Mountain Silk: light armor loses Cumbersome and gains Durable; '
        'armor of physical resistance 3+ gains Durable and loses 1', () {
      final light = Item(
          type: itemTypeArmor,
          name: 'Light',
          physicalResistance: 2,
          qualities: ['Cumbersome'],
          rarity: 3);
      final soft = made(light, ['Mountain Silk Pattern']);
      expect(soft.qualities, ['Durable']);
      expect(soft[ItemStat.physicalResistance], 2);

      final heavy = Item(
          type: itemTypeArmor,
          name: 'Heavy',
          physicalResistance: 3,
          qualities: ['Cumbersome'],
          rarity: 3);
      final hard = made(heavy, ['Mountain Silk Pattern']);
      expect(hasQuality(hard.qualities, 'Cumbersome'), isTrue);
      expect(hasQuality(hard.qualities, 'Durable'), isTrue);
      expect(hard[ItemStat.physicalResistance], 2);
    });

    test('Woodwasp: +1 damage, -1 deadliness', () {
      final yumi = book('Yumi');
      final result = made(yumi, ['Woodwasp Pattern']);
      expect(result[ItemStat.damage], yumi.damage + 1);
      expect(result[ItemStat.deadliness], yumi.deadliness - 1);
      expect(result.rarity, yumi.rarity + 2);
    });

    test('the five with no profile change move only the rarity', () {
      for (final (name, item) in [
        ('Agasha Pattern', 'Katana'),
        ('Akodo Pattern', 'Katana'),
        ('Burning Water Pattern', 'Blasting Powder (1 Charge)'),
        ('Screaming Fire Pattern', 'Blasting Powder (1 Charge)'),
        ("Toriyama's Endurance Pattern", 'Drafting Paper'),
      ]) {
        final base = book(item);
        final result = made(base, [name]);
        expect(
            result,
            profileOf(base).copyWith(
                rarity: base.rarity == 0
                    ? 0
                    : base.rarity + pattern(name).rarityModifier),
            reason: name);
        expect(pattern(name).situational, isTrue, reason: name);
      }
    });
  });

  group('rulings', () {
    test('a rarity of 0 is not listed and stays 0', () {
      final custom = Item(type: itemTypeWeapon, name: 'Custom', deadliness: 3);
      expect(made(custom, ['Kakita Pattern']).rarity, 0);
    });

    test('every number floors at 0', () {
      final custom = Item(type: itemTypeWeapon, name: 'Custom', rarity: 2);
      expect(made(custom, ['Woodwasp Pattern'])[ItemStat.deadliness], 0);
    });

    test('numbers are summed, then floored once', () {
      final armor = book('Ashigaru Armor'); // supernatural 0
      expect(
          made(armor, ['Concealment Pattern', 'Spirit of the Qamarist Pattern'])[
              ItemStat.supernaturalResistance],
          0);
      final clothes = Item(type: itemTypeArmor, name: 'Clothes', rarity: 1);
      expect(made(clothes, ['Ichirō Pattern', 'Akodo Pattern']).rarity, 4);
      expect(made(clothes, ['Akodo Pattern', 'Ichirō Pattern']).rarity, 4);
    });

    test('gaining a quality opposed to one the item has removes that one '
        'instead (Core p. 241)', () {
      final subtle = Item(
          type: itemTypeWeapon,
          name: 'Flute',
          qualities: ['Durable', 'Mundane', 'Subtle']);
      final result = recomputeProfile(subtle, [pattern('Kenzō Blade')]);
      expect(result.profile.qualities, ['Durable', 'Mundane']);
      expect(
          result.changes.whereType<GainCancelled>().single,
          isA<GainCancelled>()
              .having((c) => c.quality, 'quality', 'Resplendent')
              .having((c) => c.by, 'by', 'Subtle'));
    });

    test('a "can never gain" from one pattern stops another', () {
      final katana = book('Katana');
      final result =
          recomputeProfile(katana, [pattern('Kenzō Blade'), pattern('Yasunori Steel')]);
      expect(hasQuality(result.profile.qualities, 'Resplendent'), isFalse);
      expect(result.changes.whereType<GainCancelled>().single.by,
          'Yasunori Steel');
    });

    test('two gains that cannot share an item cancel each other', () {
      final katana = book('Katana');
      final result = made(katana, ['Shirogane Jade Inlay', 'Pit-Forged Obsidian']);
      expect(hasQuality(result.qualities, 'Sacred'), isFalse);
      expect(hasQuality(result.qualities, 'Unholy'), isFalse);
    });

    test('a number the item does not have is reported, not applied', () {
      final fan = book('Folding Fan');
      final result = recomputeProfile(fan, [pattern('Kakita Pattern')]);
      expect(result.profile.copyWith(rarity: fan.rarity), profileOf(fan));
      expect(result.changes.whereType<NotShown>().single.stat,
          ItemStat.deadliness);
    });

    test('any two patterns give the same item in either order, on every '
        'book weapon and armor', () {
      final patterns = gameData.itemPatterns;
      final items = [
        for (final weapon in gameData.weapons)
          for (final grip in weapon.grips) Item.fromWeapon(weapon, grip),
        for (final armor in gameData.armor) Item.fromArmor(armor),
      ];
      for (final item in items) {
        for (final a in patterns) {
          for (final b in patterns) {
            if (identical(a, b)) continue;
            expect(recomputeProfile(item, [a, b]).profile,
                recomputeProfile(item, [b, a]).profile,
                reason: '${item.name} (${item.grip}): ${a.name} + ${b.name}');
          }
        }
      }
    });
  });

  group('what a pattern is made for', () {
    bool fits(String name, String item) => patternFits(pattern(name), book(item));

    test('bladed weapons', () {
      expect(fits('Kakita Pattern', 'Katana'), isTrue);
      expect(fits('Kakita Pattern', 'Knife'), isTrue, reason: 'Razor-edged');
      expect(fits('Kakita Pattern', 'Ono'), isTrue);
      expect(fits('Kakita Pattern', 'Bokken'), isFalse, reason: 'wooden');
      expect(fits('Kakita Pattern', 'Tetsubō'), isFalse);
      expect(fits('Kakita Pattern', 'Ashigaru Armor'), isFalse);
    });

    test('polearms, blunt weapons, bows, armor', () {
      expect(fits('Deadly Fangs Pattern', 'Yari'), isTrue);
      expect(fits('Deadly Fangs Pattern', 'Fire Lance (Polearm)'), isTrue);
      expect(fits('Deadly Fangs Pattern', 'Katana'), isFalse);
      expect(fits('Ghostlands Yodhaniya Pattern', 'Tetsubō'), isTrue);
      expect(fits('Woodwasp Pattern', 'Yumi'), isTrue);
      expect(fits('Woodwasp Pattern', 'Shinjo Horsebow'), isTrue);
      expect(fits("Uchema's Technique", 'Ashigaru Armor'), isTrue);
      expect(fits("Uchema's Technique", 'Katana'), isFalse);
    });

    test('blasting powder, parchment, and anything at all', () {
      expect(fits('Burning Water Pattern', 'Blasting Powder (1 Charge)'), isTrue);
      expect(fits('Burning Water Pattern', 'Chopsticks'), isFalse);
      expect(fits("Toriyama's Endurance Pattern", 'Drafting Paper'), isTrue);
      expect(fits('Pit-Forged Obsidian', 'Chopsticks'), isTrue);
      expect(fits('Pit-Forged Obsidian', 'Katana'), isTrue);
    });

    test('a made-up item is taken at its type', () {
      final custom = Item(type: itemTypeWeapon, name: 'Sky Cutter');
      expect(patternFits(pattern('Kakita Pattern'), custom), isTrue);
      expect(patternFits(pattern("Uchema's Technique"), custom), isFalse);
    });
  });

  group('an owned item', () {
    test('patterns on a weapon change every grip and come off exactly', () {
      final base = bookItem('Katana');
      final before = [for (final row in base) row.toJson()];
      final rows = patternedRows(base, worked(['Kakita Pattern']));
      expect(rows.length, base.length);
      for (var i = 0; i < rows.length; i++) {
        expect(rows[i].deadliness, base[i].deadliness + 1);
        expect(rows[i].qualities.last, 'Kakita Pattern');
        expect(rows[i].patternBase!.applied, ['Kakita Pattern']);
      }
      final group = ItemGroup(rows);
      expect(group.patterns.single.mode, PatternMode.workedOut);
      expect(group.isOutOfDate, isFalse);
      final plain = patternedRows(group.baseRows, const []);
      expect([for (final row in plain) row.toJson()], before);
    });

    test('an ordinary item saves exactly as before', () {
      final katana = book('Katana');
      expect(katana.toJson().containsKey('pattern_base'), isFalse);
      expect(Item.fromJson(katana.toJson()).toJson(), katana.toJson());
    });

    test('a patterned item survives the save file, unknown keys and all', () {
      final rows = patternedRows(bookItem('Katana'), worked(['Kakita Pattern']));
      final json = rows.first.toJson()..['from_a_newer_build'] = {'a': 1};
      (json['pattern_base'] as Map)['later'] = true;
      final loaded = Item.fromJson(json);
      expect(loaded.toJson(), json);
      expect(ItemGroup([loaded]).patterns.single.mode, PatternMode.workedOut);
    });

    test('a round trip through an older build leaves a label: the numbers '
        'and the name stay, and nothing can be applied twice', () {
      final rows = patternedRows(bookItem('Katana'), worked(['Kakita Pattern']));
      final older = [
        for (final row in rows)
          Item.fromJson(row.toJson()..remove('pattern_base'))
      ];
      final group = ItemGroup(older);
      expect(group.patterns.single.mode, PatternMode.label);
      expect(group.isOutOfDate, isFalse);
      expect(older.first.deadliness, rows.first.deadliness);
      // Re-saving it changes nothing.
      final again = patternedRows(group.baseRows, group.patterns);
      expect([for (final r in again) r.toJson()],
          [for (final r in older) r.toJson()]);
    });

    test('a half-written base is not guessed at', () {
      final row = patternedRows(bookItem('Katana'), worked(['Kakita Pattern'])).first;
      final json = row.toJson();
      (json['pattern_base'] as Map).remove('damage');
      final loaded = Item.fromJson(json);
      expect(loaded.patternBase, isNull);
      expect(ItemGroup([loaded]).patterns.single.mode, PatternMode.label);
      expect(loaded.deadliness, row.deadliness);
    });

    test('the book Kakita Katana carries its pattern built in', () {
      final group = ItemGroup(bookItem('Kakita Katana'));
      expect(group.patterns.single.name, 'Kakita Pattern');
      expect(group.patterns.single.mode, PatternMode.builtIn);
      // It counts toward the two the rules allow.
      expect(
          ItemGroup(patternedRows(group.baseRows, worked(['Agasha Pattern'])))
              .warningsFor(pattern('Akodo Pattern')),
          contains(PatternWarning.moreThanTwo));
    });

    test('a pattern whose data is gone freezes the numbers until the player '
        'chooses', () {
      final rows = patternedRows(bookItem('Katana'), worked(['Kakita Pattern']));
      final json = rows.first.toJson();
      json['qualities'] = [...realQualities(rows.first), 'Lost Homebrew Pattern'];
      (json['pattern_base'] as Map)['applied'] = ['Lost Homebrew Pattern'];
      final group = ItemGroup([Item.fromJson(json)]);
      expect(group.isOutOfDate, isTrue);
      expect(group.patterns.single.name, 'Lost Homebrew Pattern');

      final kept = ItemGroup(group.asLabels);
      expect(kept.first.deadliness, rows.first.deadliness);
      expect(kept.isOutOfDate, isFalse, reason: 'the choice sticks');

      final updated = group.updated.first;
      expect(updated.deadliness, book('Katana').deadliness);
      expect(updated.qualities, isNot(contains('Lost Homebrew Pattern')));
      expect(updated.patternBase, isNull);
    });

    test('warnings name what is unusual and stop nothing', () {
      final fan = ItemGroup(bookItem('Folding Fan'));
      expect(fan.warningsFor(pattern('Kakita Pattern')),
          [PatternWarning.notMadeForThis, PatternWarning.partlyNotShown]);
      final katana = ItemGroup(bookItem('Katana'));
      expect(katana.warningsFor(pattern('Kakita Pattern')), isEmpty);
      final two = ItemGroup(patternedRows(
          katana.baseRows, worked(['Kakita Pattern', 'Agasha Pattern'])));
      expect(two.warningsFor(pattern('Akodo Pattern')),
          [PatternWarning.moreThanTwo]);
    });
  });

  group('the book check', () {
    test('a fresh book item matches the book', () {
      for (final name in ['Katana', 'Nagamaki', 'Shuriken', 'Ashigaru Armor',
          'Folding Fan', 'Kakita Katana']) {
        expect(ItemGroup(bookItem(name)).differsFromBook, isFalse, reason: name);
      }
    });

    test('a made-up item has no book to differ from', () {
      final group = ItemGroup([Item(type: itemTypeWeapon, name: 'Sky Cutter')]);
      expect(group.bookRows, isNull);
      expect(group.differsFromBook, isFalse);
      expect(group.resetToBook, isNull);
    });

    test('a shuriken saved before the grip fix is found and reset; its '
        'heirloom quality and its pattern stay', () {
      final old = bookItem('Shuriken');
      final thrown = old.firstWhere((row) => row.grip.contains('thrown'))
        ..skill = 'Melee'
        ..rangeMin = 0
        ..rangeMax = 0;
      for (final row in old) {
        row.qualities = [...row.qualities, 'Sacred'];
      }
      final owned = ItemGroup(patternedRows(old, worked(['Akodo Pattern'])));
      expect(owned.differsFromBook, isTrue);

      final reset = ItemGroup(owned.resetToBook!);
      final fixed = reset.rows.firstWhere((row) => row.grip.contains('thrown'));
      expect(fixed.skill, 'Ranged');
      expect((fixed.rangeMin, fixed.rangeMax), (1, 3));
      expect(hasQuality(fixed.qualities, 'Sacred'), isTrue);
      expect(reset.patterns.single.name, 'Akodo Pattern');
      expect(reset.differsFromBook, isFalse);
      expect(thrown.skill, 'Melee', reason: 'the owned rows are untouched');
    });

    test('a label does not hide an item from the check: a hand-changed '
        'stat shows, and a reset leaves the label a label', () {
      final rows = patternedRows(bookItem('Katana'),
          const [OwnedPattern('Kakita Pattern', PatternMode.label)]);
      expect(ItemGroup(rows).differsFromBook, isFalse);
      rows.first.deadliness = 9;
      final group = ItemGroup(rows);
      expect(group.differsFromBook, isTrue);
      final reset = ItemGroup(group.resetToBook!);
      expect(reset.first.deadliness, book('Katana').deadliness);
      expect(reset.patterns.single.mode, PatternMode.label);
    });

    test('a reset keeps each grip\'s own unknown keys', () {
      final rows = bookItem('Katana');
      rows[0].extra = {'from_a_newer_build': 1};
      rows[1].extra = {'from_a_newer_build': 2};
      rows[0].damage = 9;
      final reset = ItemGroup(rows).resetToBook!;
      expect([for (final row in reset) row.extra['from_a_newer_build']], [1, 2]);
    });
  });

  group('catalog fixes', () {
    test('a grip that prints its own range and skill gets them', () {
      final thrown =
          bookItem('Shuriken').firstWhere((row) => row.grip.contains('thrown'));
      expect(thrown.skill, 'Ranged');
      expect((thrown.rangeMin, thrown.rangeMax), (1, 3));
      final bisento = bookItem('Bisentō').firstWhere((r) => r.grip == '1-hand');
      expect((bisento.rangeMin, bisento.rangeMax), (1, 1));
    });

    test('every grip effect in the data is one Item.fromWeapon reads', () {
      for (final weapon in gameData.weapons) {
        for (final grip in weapon.grips) {
          for (final effect in grip.effects) {
            final ok = switch (effect.attribute) {
              'damage' || 'deadliness' => effect.value is int,
              'range' => effect.value is int ||
                  (effect.value is Map &&
                      effect.value['min'] is int &&
                      effect.value['max'] is int),
              'skill' || 'quality' => effect.value is String,
              _ => false,
            };
            expect(ok, isTrue,
                reason: '${weapon.name} ${grip.name}: ${effect.attribute}');
          }
        }
      }
    });

    test('a personal effect carries its book qualities', () {
      expect(book('Folding Fan').qualities, ['Resplendent']);
      expect(book('Blasting Powder (1 Charge)').qualities,
          ['Ceremonial', 'Forbidden to non-shugenja']);
    });
  });

  group('quality names', () {
    test('case and a trailing value do not make a different quality', () {
      expect(sameQuality('Razor-Edged', 'Razor-edged'), isTrue);
      expect(sameQuality('Prepare (2)', 'Prepare'), isTrue);
      expect(sameQuality('Forbidden', 'Forbidden to non-shugenja'), isFalse);
      expect(withQualities(['Sacred'], ['sacred', 'Durable']),
          ['Sacred', 'Durable']);
      final polearm = Item(
          type: itemTypeWeapon, name: 'Old', qualities: ['Razor-Edged'], rarity: 4);
      expect(
          made(polearm, ["Kökejin's Heart of the Wind Pattern"]).qualities,
          ['Razor-Edged', 'Durable']);
    });
  });

  group('found in review', () {
    test('a number that stays at its floor is not reported as changed', () {
      final armor = book('Ashigaru Armor'); // supernatural 0
      final result = recomputeProfile(armor, [pattern('Concealment Pattern')]);
      expect(result.profile[ItemStat.supernaturalResistance], 0);
      expect(result.changes.whereType<StatChange>(), isEmpty);
      // And one that moves is reported as what it became.
      final custom = Item(
          type: itemTypeWeapon, name: 'Custom', deadliness: 1, rarity: 2);
      final change = recomputeProfile(custom, [pattern('Woodwasp Pattern')])
          .changes
          .whereType<StatChange>()
          .firstWhere((c) => c.stat == ItemStat.deadliness);
      expect((change.from, change.to), (1, 0));
    });

    test('a book item is looked up in its own type: the personal-effect '
        'Umbrella shares its name with a weapon', () {
      final umbrella =
          Item.fromPersonalEffect(gameData.personalEffectByName('Umbrella')!);
      expect(gameData.weaponByName('Umbrella'), isNotNull);
      expect(isBookItem(umbrella), isTrue);
      expect(patternFits(pattern('Burning Water Pattern'), umbrella), isFalse);
      expect(ItemGroup([umbrella]).hasPatternMadeForIt, isFalse);
    });
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:paperblossoms/game_data.dart';
import 'package:paperblossoms/game_data_models.dart';
import 'package:paperblossoms/item.dart';
import 'package:paperblossoms/item_group.dart';
import 'package:paperblossoms/item_patterns.dart';
import 'package:paperblossoms/item_profile.dart';
import 'package:paperblossoms/rules_constants.dart';

// The bundled pattern data, and the rules that keep patterns data: adding
// pattern #21 from a new book should fail here if any part is forgotten.

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await gameData.load();
  });

  bool isQuality(String name) =>
      gameData.qualities.any((quality) => sameQuality(quality.name, name));
  bool isItem(String name) => gameData.itemTypeOf(name).isNotEmpty;

  void expectKnown(ItemMatcher matcher, String where) {
    const types = {itemTypeWeapon, itemTypeArmor, itemTypePersonalEffect};
    expect(matcher.unsupported, isFalse, reason: where);
    expect(types.containsAll(matcher.types), isTrue, reason: where);
    for (final category in matcher.categories) {
      expect(gameData.weaponCategories(), contains(category), reason: where);
    }
    for (final item in [...matcher.items, ...matcher.except]) {
      expect(isItem(item), isTrue, reason: '$where: $item');
    }
    for (final q in [...matcher.has, ...matcher.lacks, ...matcher.hasAny]) {
      expect(isQuality(q), isTrue, reason: '$where: $q');
    }
  }

  test('every bundled pattern says what it is made for and what it does, '
      'in terms this build knows', () {
    for (final pattern in gameData.itemPatterns) {
      final name = pattern.name;
      expect(pattern.declaresEffects, isTrue,
          reason: '$name needs applies_to and effects (an empty list if it '
              'changes no number)');
      expect(pattern.partlyUnsupported, isFalse, reason: name);
      expect(pattern.kind, isNot(PatternKind.other), reason: name);
      expectKnown(pattern.appliesTo, name);
      for (final effect in pattern.effects) {
        expectKnown(effect.when, name);
        final qualities = switch (effect) {
          GainQualities() => effect.qualities,
          LoseQualities() => effect.qualities,
          _ => const <String>[],
        };
        for (final quality in qualities) {
          expect(isQuality(quality), isTrue, reason: '$name: $quality');
        }
      }
      // Sold as a technique, like every pattern (Shadowlands p. 109).
      final technique = gameData.techniqueByName(name)!;
      expect(technique.category, categoryItemPatterns, reason: name);
      expect(technique.xp, pattern.xpCost, reason: name);
    }
  });

  test('the patterns of each book', () {
    List<String> of(String book) => [
          for (final pattern in gameData.itemPatterns)
            if (pattern.reference.book == book) pattern.name
        ]..sort();
    expect(of('SL'), [
      'Kakita Pattern',
      'Kenzō Blade',
      'Pit-Forged Obsidian',
      'Shirogane Jade Inlay',
      "Uchema's Technique",
      'Yasunori Steel',
    ]);
    expect(of('PoW'), [
      'Ghostlands Yodhaniya Pattern',
      "Kökejin's Heart of the Wind Pattern",
      'Spirit of the Qamarist Pattern',
    ]);
    expect(of('CR'), ['Agasha Pattern']);
    expect(of('FoV'), [
      'Akodo Pattern',
      'Burning Water Pattern',
      'Concealment Pattern',
      'Deadly Fangs Pattern',
      'Fearsome Snarl Pattern',
      'Ichirō Pattern',
      'Mountain Silk Pattern',
      'Screaming Fire Pattern',
      "Toriyama's Endurance Pattern",
    ]);
    expect(of('HoS'), ['Woodwasp Pattern']);
    expect(gameData.itemPatterns.length, 20);
  });

  test('Pit-Forged Obsidian (Shadowlands p. 29)', () {
    final pattern = gameData.itemPatternByName('Pit-Forged Obsidian')!;
    expect(pattern.xpCost, 4);
    expect(pattern.rarityModifier, 4);
    expect('${pattern.reference}', 'SL p.29');
    expect(pattern.situational, isTrue);
  });

  test('the rule constants name things the data has', () {
    builtInItemPatterns.forEach((item, patterns) {
      expect(gameData.weaponByName(item), isNotNull, reason: item);
      for (final pattern in patterns) {
        expect(gameData.itemPatternByName(pattern), isNotNull, reason: pattern);
      }
    });
    for (final ability in twoPatternAbilities.values) {
      expect(gameData.schools.any((s) => s.masteryAbility == ability), isTrue,
          reason: ability);
    }
    for (final (a, b) in opposedQualityPairs) {
      expect(isQuality(a) && isQuality(b), isTrue, reason: '$a / $b');
    }
  });

  test('no pattern is decided by its name: none is named in the code', () {
    final names = [for (final p in gameData.itemPatterns) p.name];
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final path = file.path.replaceAll('\\', '/');
      // The one name-keyed rule, the generated strings, the preview seed.
      if (path.endsWith('rules_constants.dart') ||
          path.contains('/l10n/') ||
          path.contains('/dev/')) {
        continue;
      }
      for (final line in file.readAsLinesSync()) {
        if (line.trimLeft().startsWith('//')) continue;
        for (final name in names) {
          if (line.contains("'$name'") || line.contains('"$name"')) {
            offenders.add('$path: $name');
          }
        }
      }
    }
    expect(offenders, isEmpty);
  });

  group('data this build was not written for', () {
    test('a pattern with only a name, a cost and a rarity is a label that '
        'moves the rarity', () {
      final old = ItemPattern.fromJson({
        'name': 'Old Homebrew Pattern',
        'xp_cost': 3,
        'rarity_modifier': 2,
        'reference': {'book': 'HB', 'page': 1},
      });
      expect(old.declaresEffects, isFalse);
      expect(old.partlyUnsupported, isFalse);
      final katana = Item.fromWeapon(gameData.weaponByName('Katana')!,
          gameData.weaponByName('Katana')!.grips.first);
      expect(patternFits(old, katana), isTrue);
      expect(recomputeProfile(katana, [old]).profile,
          profileOf(katana).copyWith(rarity: katana.rarity + 2));
      expect(old.toJson().containsKey('effects'), isFalse);
    });

    test('an effect or a guard from a newer build is reported, the rest '
        'applied, and nothing throws', () {
      final newer = ItemPattern.fromJson({
        'name': 'Newer Pattern',
        'xp_cost': 'three',
        'rarity_modifier': 1,
        'reference': 'somewhere',
        'applies_to': {'kind': 'starlit', 'label': 'starlit blades'},
        'effects': [
          {'add': {'deadliness': 1, 'sharpness': 2}},
          {'when': {'phase_of_moon': 'full'}, 'gain': ['Sacred']},
          {'add_grip': '2-hand (thrown)'},
          'nonsense',
          {'gain': 'Durable'},
        ],
      });
      expect(newer.partlyUnsupported, isTrue);
      expect(newer.kind, PatternKind.other);
      expect(newer.madeForLabel, 'starlit blades');
      expect(newer.xpCost, 0);
      final katana = Item.fromWeapon(gameData.weaponByName('Katana')!,
          gameData.weaponByName('Katana')!.grips.first);
      final result = recomputeProfile(katana, [newer]);
      expect(result.profile[ItemStat.deadliness], katana.deadliness + 1);
      expect(hasQuality(result.profile.qualities, 'Durable'), isTrue);
      expect(hasQuality(result.profile.qualities, 'Sacred'), isFalse);
      expect(result.changes.whereType<PartUnsupported>(), isNotEmpty);
      expect(ItemGroup([katana]).warningsFor(newer),
          contains(PatternWarning.partlyUnsupported));
      // Written back, it keeps what this build did not understand.
      expect((newer.toJson()['effects'] as List).length, 5);
    });
  });
}

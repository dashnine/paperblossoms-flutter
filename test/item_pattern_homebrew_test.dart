import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:paperblossoms/game_data.dart';
import 'package:paperblossoms/item.dart';
import 'package:paperblossoms/item_patterns.dart';
import 'package:paperblossoms/item_profile.dart';
import 'package:paperblossoms/user_data_store.dart';

import 'temp_stores.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  useTempStores('pb_pattern_homebrew_test');

  setUpAll(() async {
    await gameData.load();
  });

  test('a homebrew pattern with a stock name replaces it once; a new one is '
      'added; an entry that is not a pattern does not fail the file',
      () async {
    final dir = await userDataStore.homebrewDir();
    await File('${dir.path}/item_patterns.json').writeAsString(jsonEncode([
      {
        'name': 'Kakita Pattern',
        'xp_cost': 9,
        'rarity_modifier': 1,
        'reference': {'book': 'HB', 'page': 1},
        'applies_to': {'kind': 'weapon', 'types': ['Weapon']},
        'effects': [
          {'add': {'deadliness': 2}}
        ],
      },
      'not a pattern',
      {'effects': []},
      {'name': 'House Pattern', 'xp_cost': 2, 'rarity_modifier': 3},
    ]));
    final count = gameData.itemPatterns.length;
    await userDataStore.loadHomebrew();
    expect(userDataStore.loadedHomebrewFiles, contains('item_patterns.json'));
    expect(userDataStore.failedHomebrewFiles, isEmpty);
    expect(gameData.itemPatterns.length, count + 1);

    final kakita =
        gameData.itemPatterns.where((p) => p.name == 'Kakita Pattern');
    expect(kakita.single.xpCost, 9);
    final rows =
        gameData.techniques.where((t) => t.name == 'Kakita Pattern');
    expect(rows.single.xp, 9);

    final weapon = gameData.weaponByName('Katana')!;
    final katana = Item.fromWeapon(weapon, weapon.grips.first);
    final result = recomputeProfile(katana, [kakita.single]).profile;
    expect(result[ItemStat.deadliness], katana.deadliness + 2);
    expect(result.rarity, katana.rarity + 1);

    // A pattern with no effects of its own labels the item, moves its
    // rarity, and can be bought.
    final house = gameData.itemPatternByName('House Pattern')!;
    expect(recomputeProfile(katana, [house]).profile,
        profileOf(katana).copyWith(rarity: katana.rarity + 3));
    expect(gameData.techniqueByName('House Pattern')!.xp, 2);

    // Loading the folder again does not double anything.
    await userDataStore.loadHomebrew();
    expect(gameData.itemPatterns.where((p) => p.name == 'Kakita Pattern'),
        hasLength(1));
    expect(gameData.itemPatterns.length, count + 1);
  });
}

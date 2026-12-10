import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:paperblossoms/advance.dart';
import 'package:paperblossoms/character.dart';
import 'package:paperblossoms/item.dart';
import 'package:paperblossoms/item_profile.dart';
import 'package:paperblossoms/rules_constants.dart';

void main() {
  test('character JSON roundtrips through save format', () {
    character.clear();
    character.name = 'Tetsu';
    character.clan = 'Crab';
    character.family = 'Hida';
    character.school = 'Hida Defender School';
    character.ninjo = 'Protect the weak';
    character.giri = 'Guard the Wall';
    character.heritage = 'Glorious Sacrifice';
    character.notes = 'Some notes';
    character.titles = ['Deathseeker'];
    character.techniques = ['Striking as Earth'];
    character.advDisadv = ['Blunt'];
    character.baseSkills = {'Command': 1, 'Fitness': 2};
    character.baseRings = {ringAir: 1, ringEarth: 3};
    character.honor = 40;
    character.glory = 44;
    character.status = 30;
    character.koku = 3;
    character.bu = 1;
    character.zeni = 5;
    character.totalXP = 10;
    character.fatigue = 5;
    character.strife = 3;
    character.conditions = ['Bleeding', 'Lightly Wounded (Fire)'];
    character.advanceStack = [
      Advance(
          type: advanceTypeSkill,
          name: 'Command',
          track: trackCurriculum,
          cost: 4),
      Advance(
          type: advanceTypeTechnique,
          name: 'Striking as Water',
          track: 'GM award',
          cost: 0),
    ];
    character.equipment = [
      Item(
          type: itemTypeWeapon,
          name: 'Katana',
          category: 'Swords',
          skill: 'Melee',
          grip: '1-hand',
          rangeMin: 1,
          rangeMax: 1,
          damage: 4,
          deadliness: 5,
          qualities: ['Ceremonial', 'Razor-Edged'],
          price: 15,
          unit: 'koku',
          rarity: 7),
    ];
    character.bonds = [CharacterBond(name: 'Companion', rank: 2)];
    character.portraitB64 = 'aGVsbG8=';
    character.identityLocked = true;

    final json = jsonEncode(character.toJson());
    final saved = character.toJson();
    character.clear();
    character.loadFromJson(jsonDecode(json));

    expect(character.toJson(), saved);
    expect(character.name, 'Tetsu');
    expect(character.identityLocked, isTrue);
    expect(character.advanceStack[1].track, 'GM award');
    expect(character.advanceStack[1].isFree, isTrue);
    expect(character.equipment.single.qualities, ['Ceremonial', 'Razor-Edged']);
    expect(character.bonds.single.rank, 2);
    expect(character.fatigue, 5);
    expect(character.strife, 3);
    expect(character.conditions, ['Bleeding', 'Lightly Wounded (Fire)']);
  });

  test('bonus curriculum skills round-trip; omitted from stock saves', () {
    character.clear();
    character.school = 'Worldly Rōnin Path';
    character.bonusCurriculumSkills = ['Fitness', 'Commerce'];
    final json = jsonEncode(character.toJson());
    character.clear();
    character.loadFromJson(jsonDecode(json));
    expect(character.bonusCurriculumSkills, ['Fitness', 'Commerce']);

    // A stock character with no picks omits the key entirely so existing
    // save files stay byte-identical.
    character.clear();
    expect(character.toJson().containsKey('bonus_curriculum_skills'), isFalse);
  });

  test('portraitBytes decodes valid data and nulls out corrupt data', () {
    character.clear();
    expect(character.portraitBytes, isNull);
    character.portraitB64 = 'aGVsbG8=';
    expect(character.portraitBytes, [104, 101, 108, 108, 111]);
    character.portraitB64 = 'not valid base64!!';
    expect(character.portraitBytes, isNull);
  });

  test('missing fields fall back to defaults', () {
    character.loadFromJson({'name': 'Lonely'});
    expect(character.name, 'Lonely');
    expect(character.advanceStack, isEmpty);
    expect(character.baseRings, isEmpty);
    expect(character.honor, 0);
    expect(character.fatigue, 0);
    expect(character.strife, 0);
    expect(character.conditions, isEmpty);
    expect(character.uuid, isNotEmpty);
    // Loading always locks identity, regardless of the saved/absent flag.
    expect(character.identityLocked, isTrue);
  });


  test('a Foreheshu family in an old save loads as Fureheshu (#82)', () {
    character.clear();
    character.loadFromJson({'clan': 'Badger', 'family': 'Foreheshu'});
    expect(character.family, 'Fureheshu');
    character.loadFromJson({'clan': 'Crab', 'family': 'Hida'});
    expect(character.family, 'Hida');
  });

  test('an Advantage-type advance round-trips through the save format', () {
    character.clear();
    character.advanceStack = [
      Advance(
          type: advanceTypeAdvantage,
          name: 'Student of Akodo',
          track: trackTitle,
          cost: 3),
    ];
    final json = jsonEncode(character.toJson());
    character.clear();
    character.loadFromJson(jsonDecode(json));
    final advance = character.advanceStack.single;
    expect(advance.isAdvantage, isTrue);
    expect(advance.onTitleTrack, isTrue);
    expect(advance.track, trackTitle);
    expect(advance.cost, 3);
  });

  test('an item made in a pattern round-trips; an ordinary one saves as it '
      'always did', () {
    final plain = Item(
        type: itemTypeWeapon,
        name: 'Katana',
        grip: '1-hand',
        damage: 4,
        deadliness: 5,
        rarity: 7,
        qualities: ['Ceremonial', 'Razor-edged']);
    expect(plain.toJson().keys, isNot(contains('pattern_base')));
    expect(plain.toJson().length, 19, reason: 'the 19 keys of every save');

    final patterned = Item.fromJson(plain.toJson())
      ..deadliness = 6
      ..rarity = 11
      ..qualities = ['Ceremonial', 'Razor-edged', 'Kakita Pattern']
      ..patternBase = PatternBase(
          profile: ItemProfile(
            stats: {ItemStat.damage: 4, ItemStat.deadliness: 5},
            qualities: ['Ceremonial', 'Razor-edged'],
            rarity: 7,
          ),
          applied: ['Kakita Pattern']);
    final character = Character()..equipment = [plain, patterned];
    final saved = jsonDecode(jsonEncode(character.toJson()));
    final loaded = Character()..loadFromJson(saved);
    expect(jsonDecode(jsonEncode(loaded.toJson())), saved);
    expect(loaded.equipment.first.patternBase, isNull);
    expect(loaded.equipment.last.patternBase!.applied, ['Kakita Pattern']);
    expect(loaded.equipment.last.patternBase!.profile[ItemStat.deadliness], 5);

    // An older build reads the same file: the numbers and the pattern's
    // name are in the keys it has always had.
    final older = saved['equipment'][1] as Map;
    expect(older['deadliness'], 6);
    expect(older['qualities'], contains('Kakita Pattern'));
  });
}

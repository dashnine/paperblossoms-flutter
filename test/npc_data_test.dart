import 'package:flutter_test/flutter_test.dart';
import 'package:paperblossoms/game_data.dart';
import 'package:paperblossoms/npc_math.dart';

/// Validates the bundled Chapter 8 GM data (assets/data/npc/): counts,
/// cross-references, and structural invariants. Derived attributes are
/// deliberately NOT checked against the PC formulas — the sidebar on Core
/// p. 312 says NPC values are set by design, and nearly every sample
/// diverges; the transcription was verified against two independent PDF
/// extractions instead.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await gameData.load();
  });

  // Core Chapter 8 (31 / 7 / 19) plus the Hand of Secrets NPC Tool Kit,
  // pp. 148-152 (4 / 4 / 2).
  test('bundled counts: 35 samples, 11 templates, 21 demeanors', () {
    expect(gameData.npc.samples.length, 35);
    expect(gameData.npc.templates.length, 11);
    expect(gameData.npc.demeanors.length, 21);
  });

  /// The pages each book's NPC content sits on.
  const npcPages = {
    'Core': (312, 327),
    'HoS': (148, 152),
  };

  test('sample names are unique and types valid', () {
    final names = [for (final n in gameData.npc.samples) n.name];
    expect(names.toSet().length, names.length);
    for (final n in gameData.npc.samples) {
      expect(['minion', 'adversary'], contains(n.type), reason: n.name);
    }
  });

  test('every sample field is well-formed', () {
    for (final n in gameData.npc.samples) {
      expect(n.name, isNotEmpty);
      expect(n.blurb, isNotEmpty, reason: n.name);
      expect(n.crCombat, greaterThanOrEqualTo(0), reason: n.name);
      expect(n.crIntrigue, greaterThanOrEqualTo(0), reason: n.name);
      expect(n.rings.keys.toSet(),
          {'Air', 'Earth', 'Fire', 'Water', 'Void'},
          reason: n.name);
      expect(n.skillGroups.keys.toSet(),
          {'Artisan', 'Martial', 'Scholar', 'Social', 'Trade'},
          reason: n.name);
      for (final value in [
        n.derived.endurance,
        n.derived.composure,
        n.derived.focus,
        n.derived.vigilance,
      ]) {
        // Numeric, or the book's literal ∞ (undead composure).
        expect(value == '∞' || int.tryParse(value) != null, isTrue,
            reason: '${n.name}: derived "$value"');
      }
      for (final trait in [...n.advantages, ...n.disadvantages]) {
        expect(trait.name, isNotEmpty, reason: n.name);
        expect(['Air', 'Earth', 'Fire', 'Water', 'Void'],
            contains(trait.ring),
            reason: '${n.name}: ${trait.name}');
        expect(trait.groups, isNotEmpty,
            reason: '${n.name}: ${trait.name}');
        expect(trait.types, isNotEmpty,
            reason: '${n.name}: ${trait.name}');
      }
      for (final a in n.abilities) {
        expect(a.name, isNotEmpty, reason: n.name);
        expect(a.text, isNotEmpty, reason: '${n.name}: ${a.name}');
        expect(a.reference.book, n.reference.book,
            reason: '${n.name}: ${a.name}');
      }
      expect(npcPages.keys, contains(n.reference.book), reason: n.name);
      final (first, last) = npcPages[n.reference.book]!;
      final page = int.parse(n.reference.page);
      expect(page, inInclusiveRange(first, last), reason: n.name);
    }
  });

  test('every sample demeanor resolves', () {
    for (final n in gameData.npc.samples) {
      expect(gameData.npc.demeanorByName(n.demeanor), isNotNull,
          reason: '${n.name}: demeanor "${n.demeanor}"');
    }
  });

  test('demeanors have modifiers; the five generic ones have unmasking', () {
    for (final d in gameData.npc.demeanors) {
      expect(d.modifiers, isNotEmpty, reason: d.name);
      for (final ring in d.modifiers.keys) {
        expect(['Air', 'Earth', 'Fire', 'Water', 'Void'], contains(ring),
            reason: d.name);
      }
    }
    for (final name in [
      'Ambitious',
      'Assertive',
      'Detached',
      'Gruff',
      'Shrewd'
    ]) {
      final d = gameData.npc.demeanorByName(name);
      expect(d, isNotNull, reason: name);
      expect(d!.unmasking, isNotEmpty, reason: name);
      expect(d.reference.page, '310', reason: name);
    }
  });

  test('templates: default techniques exist, belong to listed categories,'
      ' and fit under max', () {
    for (final t in gameData.npc.templates) {
      if (t.reference.book == 'Core') {
        expect(t.reference.page, '311', reason: t.name);
      } else {
        expect(t.reference.book, 'HoS', reason: t.name);
        expect(int.parse(t.reference.page), inInclusiveRange(148, 149),
            reason: t.name);
      }
      expect(t.defaultTechniques.length, lessThanOrEqualTo(t.techniqueMax),
          reason: t.name);
      for (final name in t.defaultTechniques) {
        final technique = gameData.techniqueByName(name);
        expect(technique, isNotNull, reason: '${t.name}: $name');
        expect(t.techniqueCategories, contains(technique!.category),
            reason: '${t.name}: $name is ${technique.category}');
      }
      expect(t.demeanorOptions, contains(t.defaultDemeanor), reason: t.name);
      for (final option in t.demeanorOptions) {
        expect(gameData.npc.demeanorByName(option), isNotNull,
            reason: '${t.name}: $option');
      }
      for (final trait in [
        ...t.suggestedAdvantages,
        ...t.suggestedDisadvantages
      ]) {
        expect(trait.name, isNotEmpty, reason: t.name);
        expect(trait.groups, isNotEmpty, reason: '${t.name}: ${trait.name}');
      }
      expect(t.rings, isNotEmpty, reason: t.name);
      for (final ring in t.rings) {
        expect(const ['Air', 'Earth', 'Fire', 'Water', 'Void'], contains(ring),
            reason: t.name);
      }
      expect(t.crCombat + t.crIntrigue, greaterThan(0), reason: t.name);
    }
  });

  test('Hand of Secrets NPC Tool Kit (pp. 148-152)', () {
    // The book's Loyal demeanor is not the Core creature one (p. 326):
    // saved NPCs name demeanors by bare name, so the old one is untouched.
    final coreLoyal = gameData.npc.demeanorByName('Loyal')!;
    expect(coreLoyal.reference.book, 'Core');
    expect(coreLoyal.modifiers, {'Air': 1, 'Earth': -2, 'Void': -2});
    final loyal = gameData.npc.demeanorByName('Loyal (HoS)')!;
    expect(loyal.modifiers, {'Earth': 1, 'Air': 1, 'Fire': -2});
    expect(loyal.unmasking, 'Demonstration of Loyalty');
    expect(gameData.npc.demeanorByName('Curious')!.modifiers,
        {'Void': 2, 'Water': -2});

    final templates = {
      for (final t in gameData.npc.templates)
        if (t.reference.book == 'HoS')
          t.name: '${t.crCombat}/${t.crIntrigue} ${t.rings.join('+')} '
              '${t.techniqueCategories.join('+')}<=${t.techniqueMax}'
    };
    expect(templates, {
      'Scorpion Clan Samurai': '1/1 Air Kata+Ninjutsu+Shūji<=2',
      'Wasp Clan Bounty Hunter': '1/0 Fire Kata+Ninjutsu<=2',
      'Kolat Agent': '0/2 Air+Fire Ninjutsu+Shūji<=2',
      'Shadow-Branded': '2/0 Air+Void+Water Inversions+Ninjutsu<=4',
    });
    final hunter = gameData.npc.templateByName('Wasp Clan Bounty Hunter')!;
    expect(hunter.equipmentNote, contains('yumi'));
    expect(hunter.demeanorOptions, ['Assertive', 'Gruff', 'Loyal (HoS)']);
    final branded = gameData.npc.templateByName('Shadow-Branded')!;
    expect(branded.suggestedDisadvantages.first.name, 'Dark Secret');
    expect(branded.defaultTechniques, isEmpty);

    final profiles = {
      for (final n in gameData.npc.samples)
        if (n.reference.book == 'HoS')
          n.name: '${n.type} ${n.crCombat}/${n.crIntrigue} ${n.demeanor} '
              '${n.rings['Air']}${n.rings['Earth']}${n.rings['Fire']}'
              '${n.rings['Water']}${n.rings['Void']}'
    };
    expect(profiles, {
      'Corrupt Firefighter': 'minion 2/2 Assertive 22221',
      'Overworked Magistrate': 'minion 4/4 Gruff 33332',
      'Fledgling Shinobi': 'minion 2/1 Shrewd 31212',
      'Wandering White Shore Ningyo': 'minion 4/5 Curious 32242',
    });
  });

  test('a three-ring template raises each ring once', () {
    final bushi = gameData.npc.sampleByName('Loyal Bushi')!;
    final out =
        applyTemplate(bushi, gameData.npc.templateByName('Shadow-Branded')!);
    for (final ring in ['Air', 'Void', 'Water']) {
      expect(out.rings[ring], bushi.rings[ring]! + 1, reason: ring);
    }
    expect(out.rings['Earth'], bushi.rings['Earth']);
    expect(out.rings['Fire'], bushi.rings['Fire']);
    expect(out.crCombat, bushi.crCombat + 2);
    expect(out.demeanor, 'Ambitious');
    final hunted = applyTemplate(
        bushi, gameData.npc.templateByName('Wasp Clan Bounty Hunter')!);
    expect(hunted.gearOther.last, contains('remove any sword'));
  });

  test('NPC data never leaks into PC-facing lists', () {
    final sampleNames = {for (final n in gameData.npc.samples) n.name};
    for (final t in gameData.techniques) {
      expect(sampleNames, isNot(contains(t.name)));
    }
    for (final a in gameData.advantagesDisadvantages) {
      // Chapter 8 trait names are specialized and stay out of the PC list.
      expect(sampleNames, isNot(contains(a.name)));
    }
  });
}

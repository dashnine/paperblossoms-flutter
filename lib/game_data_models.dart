// Immutable models for the bundled game data assets (assets/data/*.json).
// Field names mirror the JSON keys of the original Paper Blossoms data files
// so the user homebrew overlay can round-trip through the same shapes.

import 'item_profile.dart';
import 'rules_constants.dart';

class Reference {
  final String book;
  final String page;

  const Reference({this.book = '', this.page = ''});

  Reference.fromJson(Map<String, dynamic> json)
      : book = canonicalBook(json['book']?.toString() ?? ''),
        page = json['page']?.toString() ?? '';

  /// Maps upstream's one full-title code ("Legacies of War") and any future
  /// alias onto the short code, so homebrew files and a re-synced upstream
  /// copy display like the rest of the data (UPSTREAM_NOTES #82).
  static String canonicalBook(String raw) => bookCodeAliases[raw] ?? raw;

  Map<String, dynamic> toJson() => {'book': book, 'page': page};

  @override
  String toString() => book.isEmpty ? '' : '$book p.$page';
}

/// A "choose [size] from [options]" set, used by schools and upbringings.
class ChoiceSet {
  final int size;
  final List<String> options;

  const ChoiceSet({this.size = 0, this.options = const []});

  ChoiceSet.fromJson(Map<String, dynamic> json)
      : size = json['size'] ?? 0,
        options = List<String>.from(json['set'] ?? []);

  Map<String, dynamic> toJson() => {'size': size, 'set': options};
}

class Price {
  final int value;
  final String unit; // koku | bu | zeni

  const Price({this.value = 0, this.unit = 'zeni'});

  Price.fromJson(Map<String, dynamic> json)
      : value = json['value'] ?? 0,
        unit = json['unit'] ?? 'zeni';

  Map<String, dynamic> toJson() => {'value': value, 'unit': unit};

  @override
  String toString() => '$value $unit';
}

class Clan {
  final String name;
  final String type; // Great | Minor
  final String ringIncrease;
  final String skillIncrease;
  final int status;
  final List<Family> families;
  final Reference reference;

  const Clan({
    required this.name,
    this.type = 'Great',
    this.ringIncrease = '',
    this.skillIncrease = '',
    this.status = 0,
    this.families = const [],
    this.reference = const Reference(),
  });

  Clan.fromJson(Map<String, dynamic> json)
      : name = json['name'] ?? '',
        type = json['type'] ?? 'Great',
        ringIncrease = json['ring_increase'] ?? '',
        skillIncrease = json['skill_increase'] ?? '',
        status = json['status'] ?? 0,
        families = [
          for (final f in json['families'] ?? []) Family.fromJson(f)
        ],
        reference = Reference.fromJson(json['reference'] ?? {});

  Map<String, dynamic> toJson() => {
        'name': name,
        'type': type,
        'ring_increase': ringIncrease,
        'skill_increase': skillIncrease,
        'status': status,
        'families': [for (final f in families) f.toJson()],
        'reference': reference.toJson(),
      };
}

class Family {
  final String name;
  final List<String> ringIncrease; // player picks one
  final List<String> skillIncrease; // player picks one
  final int glory;
  final int wealth; // koku
  final Reference reference;

  const Family({
    required this.name,
    this.ringIncrease = const [],
    this.skillIncrease = const [],
    this.glory = 0,
    this.wealth = 0,
    this.reference = const Reference(),
  });

  Family.fromJson(Map<String, dynamic> json)
      : name = json['name'] ?? '',
        ringIncrease = List<String>.from(json['ring_increase'] ?? []),
        skillIncrease = List<String>.from(json['skill_increase'] ?? []),
        glory = json['glory'] ?? 0,
        wealth = json['wealth'] ?? 0,
        reference = Reference.fromJson(json['reference'] ?? {});

  Map<String, dynamic> toJson() => {
        'name': name,
        'ring_increase': ringIncrease,
        'skill_increase': skillIncrease,
        'glory': glory,
        'wealth': wealth,
        'reference': reference.toJson(),
      };
}

class CurriculumEntry {
  final int rank;
  final String advance; // skill/technique name or group name
  final String type; // skill | skill_group | technique | technique_group
  final bool specialAccess;
  final int minAllowableRank; // parsed from "min-max"; 0 = unset
  final int maxAllowableRank; // 0 = unset

  const CurriculumEntry({
    required this.rank,
    required this.advance,
    required this.type,
    this.specialAccess = false,
    this.minAllowableRank = 0,
    this.maxAllowableRank = 0,
  });

  factory CurriculumEntry.fromJson(Map<String, dynamic> json) {
    var minRank = 0;
    var maxRank = 0;
    final range = json['allowable_rank'];
    if (range is String && range.contains('-')) {
      final parts = range.split('-');
      minRank = int.tryParse(parts[0]) ?? 0;
      maxRank = int.tryParse(parts[1]) ?? 0;
    } else if (range is Map) {
      minRank = range['min'] ?? 0;
      maxRank = range['max'] ?? 0;
    }
    return CurriculumEntry(
      rank: json['rank'] ?? 1,
      advance: json['advance'] ?? '',
      type: json['type'] ?? 'skill',
      specialAccess: json['special_access'] ?? false,
      minAllowableRank: minRank,
      maxAllowableRank: maxRank,
    );
  }

  Map<String, dynamic> toJson() => {
        'rank': rank,
        'advance': advance,
        'type': type,
        'special_access': specialAccess,
        if (minAllowableRank > 0 || maxAllowableRank > 0)
          'allowable_rank': '$minAllowableRank-$maxAllowableRank',
      };
}

class School {
  final String name;
  final String clan;
  final List<String> role;
  final List<String> ringIncrease;
  final ChoiceSet startingSkills;
  final int honor;
  final List<String> techniquesAvailable; // technique category names
  final List<ChoiceSet> startingTechniques;
  final String schoolAbility;
  final String masteryAbility;
  final List<ChoiceSet> startingOutfit;
  final List<CurriculumEntry> curriculum;
  final List<String> advDisadv; // granted with the school (pipe-separated)
  final Reference reference;

  const School({
    required this.name,
    this.clan = '',
    this.role = const [],
    this.ringIncrease = const [],
    this.startingSkills = const ChoiceSet(),
    this.honor = 0,
    this.techniquesAvailable = const [],
    this.startingTechniques = const [],
    this.schoolAbility = '',
    this.masteryAbility = '',
    this.startingOutfit = const [],
    this.curriculum = const [],
    this.advDisadv = const [],
    this.reference = const Reference(),
  });

  School.fromJson(Map<String, dynamic> json)
      : name = json['name'] ?? '',
        clan = json['clan'] ?? '',
        role = List<String>.from(json['role'] ?? []),
        ringIncrease = List<String>.from(json['ring_increase'] ?? []),
        startingSkills = ChoiceSet.fromJson(json['starting_skills'] ?? {}),
        honor = json['honor'] ?? 0,
        techniquesAvailable =
            List<String>.from(json['techniques_available'] ?? []),
        startingTechniques = [
          for (final t in json['starting_techniques'] ?? [])
            ChoiceSet.fromJson(t)
        ],
        schoolAbility = json['school_ability'] ?? '',
        masteryAbility = json['mastery_ability'] ?? '',
        startingOutfit = [
          for (final o in json['starting_outfit'] ?? []) ChoiceSet.fromJson(o)
        ],
        curriculum = [
          for (final c in json['curriculum'] ?? []) CurriculumEntry.fromJson(c)
        ],
        advDisadv = [
          for (final part
              in (json['advantage_disadvantage'] ?? '').toString().split('|'))
            if (part.isNotEmpty) part
        ],
        reference = Reference.fromJson(json['reference'] ?? {});

  Map<String, dynamic> toJson() => {
        'name': name,
        'clan': clan,
        'role': role,
        'ring_increase': ringIncrease,
        'starting_skills': startingSkills.toJson(),
        'honor': honor,
        'techniques_available': techniquesAvailable,
        'starting_techniques': [
          for (final t in startingTechniques) t.toJson()
        ],
        'school_ability': schoolAbility,
        'mastery_ability': masteryAbility,
        'starting_outfit': [for (final o in startingOutfit) o.toJson()],
        'curriculum': [for (final c in curriculum) c.toJson()],
        'advantage_disadvantage': advDisadv.join('|'),
        'reference': reference.toJson(),
      };
}

/// Flattened from techniques.json's category > subcategory > technique nesting.
class Technique {
  final String name;
  final String category; // e.g. Kata, Shūji, Mahō
  final String subcategory;
  final int rank;
  final int xp;
  final String restriction;
  final Reference reference;

  const Technique({
    required this.name,
    this.category = '',
    this.subcategory = '',
    this.rank = 1,
    this.xp = 0,
    this.restriction = '',
    this.reference = const Reference(),
  });

  Technique.fromJson(Map<String, dynamic> json,
      {this.category = '', this.subcategory = ''})
      : name = json['name'] ?? '',
        rank = json['rank'] ?? 1,
        xp = json['xp'] ?? 0,
        restriction = json['restriction'] ?? '',
        reference = Reference.fromJson(json['reference'] ?? {});

  Map<String, dynamic> toJson() => {
        'name': name,
        'category': category,
        'subcategory': subcategory,
        'rank': rank,
        'xp': xp,
        if (restriction.isNotEmpty) 'restriction': restriction,
        'reference': reference.toJson(),
      };
}

class SkillGroup {
  final String name; // Artisan, Martial, Scholar, Social, Trade
  final List<String> skills;

  const SkillGroup({required this.name, this.skills = const []});

  SkillGroup.fromJson(Map<String, dynamic> json)
      : name = json['name'] ?? '',
        skills = List<String>.from(json['skills'] ?? []);

  Map<String, dynamic> toJson() => {'name': name, 'skills': skills};
}

class Ring {
  final String name;
  final String outstandingQuality;

  const Ring({required this.name, this.outstandingQuality = ''});

  Ring.fromJson(Map<String, dynamic> json)
      : name = json['name'] ?? '',
        outstandingQuality = json['outstanding_quality'] ?? '';

  Map<String, dynamic> toJson() =>
      {'name': name, 'outstanding_quality': outstandingQuality};
}

/// One advantage or disadvantage entry; [category] is the section it came
/// from: Distinctions, Passions, Adversities, or Anxieties.
class AdvDisadv {
  final String name;
  final String category;
  final String ring;
  final List<String> types;
  final String effects;
  final Reference reference;

  /// XP cost when the trait is bought in play rather than taken at
  /// creation (only Student of Akodo, BotL p. 9, sets it). Zero = free.
  final int xp;

  const AdvDisadv({
    required this.name,
    this.category = '',
    this.ring = '',
    this.types = const [],
    this.effects = '',
    this.reference = const Reference(),
    this.xp = 0,
  });

  AdvDisadv.fromJson(Map<String, dynamic> json, {this.category = ''})
      : name = json['name'] ?? '',
        ring = json['ring'] ?? '',
        types = List<String>.from(json['types'] ?? []),
        effects = json['effects'] ?? '',
        reference = Reference.fromJson(json['reference'] ?? {}),
        xp = (json['xp'] as num?)?.toInt() ?? 0;

  Map<String, dynamic> toJson() => {
        'name': name,
        'category': category,
        'ring': ring,
        'types': types,
        'effects': effects,
        'reference': reference.toJson(),
        // Emitted only when priced so homebrew round-trips keep their shape.
        if (xp > 0) 'xp': xp,
      };
}

class Bond {
  final String name;
  final String ability;
  final Reference reference;

  const Bond({
    required this.name,
    this.ability = '',
    this.reference = const Reference(),
  });

  Bond.fromJson(Map<String, dynamic> json)
      : name = json['name'] ?? '',
        ability = json['ability'] ?? '',
        reference = Reference.fromJson(json['reference'] ?? {});

  Map<String, dynamic> toJson() =>
      {'name': name, 'ability': ability, 'reference': reference.toJson()};
}

class GripEffect {
  final String attribute; // e.g. damage, range, deadliness
  final dynamic value; // int increase or replacement value

  const GripEffect({this.attribute = '', this.value});

  GripEffect.fromJson(Map<String, dynamic> json)
      : attribute = json['attribute'] ?? '',
        value = json['value_increase'] ?? json['value'];

  Map<String, dynamic> toJson() =>
      {'attribute': attribute, 'value_increase': value};
}

class WeaponGrip {
  final String name; // 1-hand | 2-hand | ...
  final List<GripEffect> effects;

  const WeaponGrip({this.name = '', this.effects = const []});

  WeaponGrip.fromJson(Map<String, dynamic> json)
      : name = json['name'] ?? '',
        effects = [
          for (final e in json['effects'] ?? []) GripEffect.fromJson(e)
        ];

  Map<String, dynamic> toJson() =>
      {'name': name, 'effects': [for (final e in effects) e.toJson()]};
}

/// Flattened from weapons.json's category > entries nesting.
class Weapon {
  final String name;
  final String category; // Swords, Bows, ...
  final String skill;
  final int rangeMin;
  final int rangeMax;
  final int damage;
  final int deadliness;
  final List<WeaponGrip> grips;
  final List<String> qualities;
  final int rarity;
  final Price price;
  final Reference reference;

  const Weapon({
    required this.name,
    this.category = '',
    this.skill = '',
    this.rangeMin = 0,
    this.rangeMax = 0,
    this.damage = 0,
    this.deadliness = 0,
    this.grips = const [],
    this.qualities = const [],
    this.rarity = 0,
    this.price = const Price(),
    this.reference = const Reference(),
  });

  Weapon.fromJson(Map<String, dynamic> json, {this.category = ''})
      : name = json['name'] ?? '',
        skill = json['skill'] ?? '',
        rangeMin = json['range']?['min'] ?? 0,
        rangeMax = json['range']?['max'] ?? 0,
        damage = json['damage'] ?? 0,
        deadliness = json['deadliness'] ?? 0,
        grips = [
          for (final g in json['grips'] ?? []) WeaponGrip.fromJson(g)
        ],
        qualities = List<String>.from(json['qualities'] ?? []),
        rarity = json['rarity'] ?? 0,
        price = Price.fromJson(json['price'] ?? {}),
        reference = Reference.fromJson(json['reference'] ?? {});

  Map<String, dynamic> toJson() => {
        'name': name,
        'category': category,
        'skill': skill,
        'range': {'min': rangeMin, 'max': rangeMax},
        'damage': damage,
        'deadliness': deadliness,
        'grips': [for (final g in grips) g.toJson()],
        'qualities': qualities,
        'rarity': rarity,
        'price': price.toJson(),
        'reference': reference.toJson(),
      };
}

class ArmorResistance {
  final String category; // Physical | Supernatural | ...
  final int value;

  const ArmorResistance({this.category = '', this.value = 0});

  ArmorResistance.fromJson(Map<String, dynamic> json)
      : category = json['category'] ?? '',
        value = json['value'] ?? 0;

  Map<String, dynamic> toJson() => {'category': category, 'value': value};
}

class Armor {
  final String name;
  final List<ArmorResistance> resistances;
  final List<String> qualities;
  final int rarity;
  final Price price;
  final Reference reference;

  const Armor({
    required this.name,
    this.resistances = const [],
    this.qualities = const [],
    this.rarity = 0,
    this.price = const Price(),
    this.reference = const Reference(),
  });

  Armor.fromJson(Map<String, dynamic> json)
      : name = json['name'] ?? '',
        resistances = [
          for (final r in json['resistance_values'] ?? [])
            ArmorResistance.fromJson(r)
        ],
        qualities = List<String>.from(json['qualities'] ?? []),
        rarity = json['rarity'] ?? 0,
        price = Price.fromJson(json['price'] ?? {}),
        reference = Reference.fromJson(json['reference'] ?? {});

  Map<String, dynamic> toJson() => {
        'name': name,
        'resistance_values': [for (final r in resistances) r.toJson()],
        'qualities': qualities,
        'rarity': rarity,
        'price': price.toJson(),
        'reference': reference.toJson(),
      };
}

class PersonalEffect {
  final String name;
  final Price price;
  final int rarity;
  final List<String> qualities;
  final Reference reference;

  const PersonalEffect({
    required this.name,
    this.price = const Price(),
    this.rarity = 0,
    this.qualities = const [],
    this.reference = const Reference(),
  });

  PersonalEffect.fromJson(Map<String, dynamic> json)
      : name = json['name'] ?? '',
        price = Price.fromJson(json['price'] ?? {}),
        rarity = json['rarity'] ?? 0,
        qualities = List<String>.from(json['qualities'] ?? []),
        reference = Reference.fromJson(json['reference'] ?? {});

  Map<String, dynamic> toJson() => {
        'name': name,
        'price': price.toJson(),
        'rarity': rarity,
        if (qualities.isNotEmpty) 'qualities': qualities,
        'reference': reference.toJson(),
      };
}

class Quality {
  final String name;
  final Reference reference;

  const Quality({required this.name, this.reference = const Reference()});

  Quality.fromJson(Map<String, dynamic> json)
      : name = json['name'] ?? '',
        reference = Reference.fromJson(json['reference'] ?? {});

  Map<String, dynamic> toJson() =>
      {'name': name, 'reference': reference.toJson()};
}

/// Which items something is for: an item pattern as a whole (`applies_to`)
/// or one of its effects (`when`). One vocabulary, one parser, and one
/// evaluator ([matcherAccepts] in lib/item_patterns.dart) for both.
///
/// [types], [except], [has], [lacks] and [stats] must all hold. [categories],
/// [items] and [hasAny] are alternatives: when any is given, one must match
/// (a "bladed weapon" is a sword, or a named ax, or anything Razor-edged).
class ItemMatcher {
  final List<String> types;
  final List<String> categories;
  final List<String> items;
  final List<String> hasAny;
  final List<String> except;
  final List<String> has;
  final List<String> lacks;
  final Map<ItemStat, ({int? min, int? max})> stats;

  /// A key this build does not know was present, so the answer cannot be
  /// trusted; whatever the matcher guards is reported as unsupported.
  final bool unsupported;

  const ItemMatcher({
    this.types = const [],
    this.categories = const [],
    this.items = const [],
    this.hasAny = const [],
    this.except = const [],
    this.has = const [],
    this.lacks = const [],
    this.stats = const {},
    this.unsupported = false,
  });

  static const _listKeys = {
    'types', 'categories', 'items', 'has_any', 'except', 'has', 'lacks', //
  };

  factory ItemMatcher.fromJson(Object? json) {
    if (json == null) return const ItemMatcher();
    if (json is! Map) return const ItemMatcher(unsupported: true);
    final stats = <ItemStat, ({int? min, int? max})>{};
    var unsupported = false;
    for (final entry in json.entries) {
      if (_listKeys.contains(entry.key)) continue;
      final stat = ItemStat.byKey('${entry.key}');
      final range = entry.value;
      if (stat == null || range is! Map) {
        unsupported = true;
      } else {
        stats[stat] = (min: _intOrNull(range['min']), max: _intOrNull(range['max']));
      }
    }
    return ItemMatcher(
      types: _strings(json['types']),
      categories: _strings(json['categories']),
      items: _strings(json['items']),
      hasAny: _strings(json['has_any']),
      except: _strings(json['except']),
      has: _strings(json['has']),
      lacks: _strings(json['lacks']),
      stats: stats,
      unsupported: unsupported,
    );
  }
}

int? _intOrNull(Object? value) => value is int ? value : null;

/// A JSON string or list of strings, as a list ("gain": "Durable" reads the
/// same as "gain": ["Durable"]).
List<String> _strings(Object? value) => switch (value) {
      String s => [s],
      List l => [for (final e in l) if (e is String) e],
      _ => const [],
    };

/// One thing an item pattern does to an item's profile, applied when its
/// [when] accepts the item as it was before any pattern. A closed set: the
/// engine and the text that describes a change both switch over it, so a
/// new kind of effect cannot be added to one and forgotten in the other.
sealed class PatternEffect {
  final ItemMatcher when;
  const PatternEffect(this.when);

  /// The effects of one pattern. Nothing here throws: an entry or key this
  /// build cannot read becomes an [UnsupportedEffect] that the item shows
  /// as "this version cannot apply part of this pattern".
  static List<PatternEffect> listFromJson(Object? json) {
    if (json is! List) return const [];
    final effects = <PatternEffect>[];
    for (final entry in json) {
      if (entry is! Map) {
        effects.add(const UnsupportedEffect());
        continue;
      }
      final when = ItemMatcher.fromJson(entry['when']);
      if (when.unsupported) {
        effects.add(const UnsupportedEffect());
        continue;
      }
      for (final key in entry.keys) {
        final value = entry[key];
        switch (key) {
          case 'when' || 'never':
            break;
          case 'add' when value is Map:
            final amounts = <ItemStat, int>{};
            var unknown = false;
            for (final stat in value.entries) {
              final known = ItemStat.byKey('${stat.key}');
              if (known == null || stat.value is! int) {
                unknown = true;
              } else {
                amounts[known] = stat.value;
              }
            }
            if (amounts.isNotEmpty) effects.add(AddStats(when, amounts));
            if (unknown) effects.add(const UnsupportedEffect());
          case 'gain':
            effects.add(GainQualities(when, _strings(value)));
          case 'lose':
            effects.add(LoseQualities(when, _strings(value),
                never: entry['never'] == true));
          case 'price' when value is Map && value['multiply'] is num:
            effects.add(ChangePrice(when,
                multiply: (value['multiply'] as num).toDouble(),
                roundUp: value['round'] == 'up'));
          default:
            effects.add(const UnsupportedEffect());
        }
      }
    }
    return effects;
  }
}

/// Adds to (or, negative, takes from) the item's numbers.
final class AddStats extends PatternEffect {
  final Map<ItemStat, int> amounts;
  const AddStats(super.when, this.amounts);
}

final class GainQualities extends PatternEffect {
  final List<String> qualities;
  const GainQualities(super.when, this.qualities);
}

/// Takes qualities away; with [never] the item can never gain them either
/// (Yasunori Steel, Shadowlands p. 109).
final class LoseQualities extends PatternEffect {
  final List<String> qualities;
  final bool never;
  const LoseQualities(super.when, this.qualities, {this.never = false});
}

/// Scales the price in its own unit (the Ichirō pattern halves it, rounding
/// up: Fields of Victory p. 94).
final class ChangePrice extends PatternEffect {
  final double multiply;
  final bool roundUp;
  const ChangePrice(super.when, {required this.multiply, this.roundUp = false});
}

/// An effect written for a newer build than this one.
final class UnsupportedEffect extends PatternEffect {
  const UnsupportedEffect() : super(const ItemMatcher());
}

/// What a pattern says it is made for, in the book's words; picks the label
/// the app shows ("made for bladed weapons"). [other] is a homebrew pattern
/// that names its own ([ItemPattern.madeForLabel]) or names nothing.
enum PatternKind {
  bladedWeapon('bladed'),
  bluntWeapon('blunt'),
  polearm('polearm'),
  bow('bow'),
  weapon('weapon'),
  armor('armor'),
  weaponOrArmor('weapon_or_armor'),
  blastingPowder('blasting_powder'),
  parchment('parchment'),
  anyItem('any'),
  other('');

  const PatternKind(this.key);
  final String key;

  static PatternKind fromJson(Object? key) => values.firstWhere(
      (kind) => kind.key.isNotEmpty && kind.key == key,
      orElse: () => other);
}

/// An item pattern (Shadowlands p. 109): a way of making an item, learned
/// as a technique and carried by the items made in it.
///
/// Upstream data has the name, the XP cost to learn it and the rarity
/// modifier. Which items it is made for ([appliesTo]) and what it does to
/// their profile ([effects]) are this app's own keys. A pattern without
/// them — an older homebrew pack — still works: it labels the item and
/// moves its rarity.
class ItemPattern {
  final String name;
  final int xpCost;
  final int rarityModifier;

  /// The lowest rarity the modifier can leave (Ichirō: "to a minimum of 1").
  final int rarityMin;
  final Reference reference;
  final PatternKind kind;

  /// A homebrew pattern's own words for what it is made for.
  final String madeForLabel;
  final ItemMatcher appliesTo;
  final List<PatternEffect> effects;

  /// The pattern also does things in play that no profile can show; the
  /// item then points at the book.
  final bool situational;

  /// The app's own keys exactly as read, so writing a pattern back loses
  /// nothing this build did not understand. Null when the data had none.
  final Map<String, dynamic> _appKeys;

  const ItemPattern({
    required this.name,
    this.xpCost = 0,
    this.rarityModifier = 0,
    this.rarityMin = 0,
    this.reference = const Reference(),
    this.kind = PatternKind.other,
    this.madeForLabel = '',
    this.appliesTo = const ItemMatcher(),
    this.effects = const [],
    this.situational = false,
  }) : _appKeys = const {};

  static const _appKeyNames = {
    'applies_to', 'effects', 'rarity_min', 'situational', //
  };

  ItemPattern.fromJson(Map<String, dynamic> json)
      : name = '${json['name'] ?? ''}',
        xpCost = _intOrNull(json['xp_cost']) ?? 0,
        rarityModifier = _intOrNull(json['rarity_modifier']) ?? 0,
        rarityMin = _intOrNull(json['rarity_min']) ?? 0,
        reference = Reference.fromJson(
            json['reference'] is Map<String, dynamic> ? json['reference'] : {}),
        kind = PatternKind.fromJson(_mapOrEmpty(json['applies_to'])['kind']),
        madeForLabel = '${_mapOrEmpty(json['applies_to'])['label'] ?? ''}',
        appliesTo = ItemMatcher.fromJson({
          for (final entry in _mapOrEmpty(json['applies_to']).entries)
            if (entry.key != 'kind' && entry.key != 'label')
              entry.key: entry.value,
        }),
        effects = PatternEffect.listFromJson(json['effects']),
        situational = json['situational'] == true,
        _appKeys = {
          for (final key in _appKeyNames)
            if (json.containsKey(key)) key: json[key],
        };

  /// Whether the data says what the pattern does at all (even "nothing":
  /// an empty list). Every bundled pattern must; see the validation test.
  bool get declaresEffects =>
      _appKeys.containsKey('effects') && _appKeys.containsKey('applies_to');

  /// Part of the pattern was written for a newer build than this one.
  bool get partlyUnsupported =>
      appliesTo.unsupported || effects.any((e) => e is UnsupportedEffect);

  Map<String, dynamic> toJson() => {
        'name': name,
        'xp_cost': xpCost,
        'rarity_modifier': rarityModifier,
        'reference': reference.toJson(),
        ..._appKeys,
      };
}

Map _mapOrEmpty(Object? value) => value is Map ? value : const {};

class HeritageOutcome {
  final int rollMin;
  final int rollMax;
  final String outcome;

  const HeritageOutcome({this.rollMin = 0, this.rollMax = 0, this.outcome = ''});

  HeritageOutcome.fromJson(Map<String, dynamic> json)
      : rollMin = json['roll']?['min'] ?? 0,
        rollMax = json['roll']?['max'] ?? 0,
        outcome = json['outcome'] ?? '';

  Map<String, dynamic> toJson() => {
        'roll': {'min': rollMin, 'max': rollMax},
        'outcome': outcome,
      };
}

class HeritageEffect {
  final String type; // e.g. Skill, Ring, starting item, ...
  final String instructions;
  final List<HeritageOutcome> outcomes;

  /// Advantages/disadvantages the result always grants, whatever else it
  /// offers (Hand of Secrets p. 96). Older tables use the wizard's
  /// hard-coded auto-grant list instead.
  final List<String> grants;

  /// The technique a "Technique or Skill" result teaches (its outcomes are
  /// the skills offered instead when the technique is already known).
  final String technique;

  const HeritageEffect({
    this.type = '',
    this.instructions = '',
    this.outcomes = const [],
    this.grants = const [],
    this.technique = '',
  });

  HeritageEffect.fromJson(Map<String, dynamic> json)
      : type = json['type'] ?? '',
        instructions = json['instructions'] ?? '',
        outcomes = [
          for (final o in json['outcomes'] ?? []) HeritageOutcome.fromJson(o)
        ],
        grants = List<String>.from(json['grants'] ?? const []),
        technique = json['technique'] ?? '';

  Map<String, dynamic> toJson() => {
        'type': type,
        'instructions': instructions,
        'outcomes': [for (final o in outcomes) o.toJson()],
        if (grants.isNotEmpty) 'grants': grants,
        if (technique.isNotEmpty) 'technique': technique,
      };
}

class HeritageEntry {
  final int rollMin;
  final int rollMax;
  final String result; // e.g. "Wondrous Work", "Glorious Sacrifice"
  final int honor;
  final int glory;
  final int status;
  final HeritageEffect otherEffects;
  final String source; // Core | SL | CoS | CR | FoV | WotW | CotFW | HoS

  const HeritageEntry({
    this.rollMin = 0,
    this.rollMax = 0,
    this.result = '',
    this.honor = 0,
    this.glory = 0,
    this.status = 0,
    this.otherEffects = const HeritageEffect(),
    this.source = 'Core',
  });

  HeritageEntry.fromJson(Map<String, dynamic> json)
      : rollMin = json['roll']?['min'] ?? 0,
        rollMax = json['roll']?['max'] ?? 0,
        result = json['result'] ?? '',
        honor = json['modifiers']?['honor'] ?? 0,
        glory = json['modifiers']?['glory'] ?? 0,
        status = json['modifiers']?['status'] ?? 0,
        otherEffects = HeritageEffect.fromJson(json['other_effects'] ?? {}),
        source = json['source'] ?? 'Core';

  Map<String, dynamic> toJson() => {
        'roll': {'min': rollMin, 'max': rollMax},
        'result': result,
        'modifiers': {'honor': honor, 'glory': glory, 'status': status},
        'other_effects': otherEffects.toJson(),
        'source': source,
      };
}

class Region {
  final String name;
  final String ringIncrease;
  final String skillIncrease;
  final int glory;
  final String type; // Rōnin | Gaijin
  final String subtype; // Gaijin culture group (e.g. Ujik); schools of that
  // culture carry it in their `clan` field
  final Reference reference;

  const Region({
    required this.name,
    this.ringIncrease = '',
    this.skillIncrease = '',
    this.glory = 0,
    this.type = '',
    this.subtype = '',
    this.reference = const Reference(),
  });

  Region.fromJson(Map<String, dynamic> json)
      : name = json['name'] ?? '',
        ringIncrease = json['ring_increase'] ?? '',
        skillIncrease = json['skill_increase'] ?? '',
        glory = json['glory'] ?? 0,
        type = json['type'] ?? '',
        subtype = json['subtype'] ?? '',
        reference = Reference.fromJson(json['reference'] ?? {});

  Map<String, dynamic> toJson() => {
        'name': name,
        'ring_increase': ringIncrease,
        'skill_increase': skillIncrease,
        'glory': glory,
        'type': type,
        'subtype': subtype,
        'reference': reference.toJson(),
      };
}

class Upbringing {
  final String name;
  final ChoiceSet ringIncrease;
  final List<ChoiceSet> skillIncreases;
  final int statusModification;
  final Price startingWealth;
  final String startingItem; // free comma-separated items, e.g. Temple rations
  final Reference reference;

  const Upbringing({
    required this.name,
    this.ringIncrease = const ChoiceSet(),
    this.skillIncreases = const [],
    this.statusModification = 0,
    this.startingWealth = const Price(),
    this.startingItem = '',
    this.reference = const Reference(),
  });

  Upbringing.fromJson(Map<String, dynamic> json)
      : name = json['name'] ?? '',
        ringIncrease = ChoiceSet.fromJson(json['ring_increase'] ?? {}),
        skillIncreases = [
          for (final s in json['skill_increases'] ?? []) ChoiceSet.fromJson(s)
        ],
        statusModification = json['status_modification'] ?? 0,
        startingWealth = Price.fromJson(json['starting_wealth'] ?? {}),
        startingItem = json['starting_item'] ?? '',
        reference = Reference.fromJson(json['reference'] ?? {});

  Map<String, dynamic> toJson() => {
        'name': name,
        'ring_increase': ringIncrease.toJson(),
        'skill_increases': [for (final s in skillIncreases) s.toJson()],
        'status_modification': statusModification,
        'starting_wealth': startingWealth.toJson(),
        'starting_item': startingItem,
        'reference': reference.toJson(),
      };
}

class TitleAdvancement {
  final String name;
  final String type; // skill | skill_group | technique | technique_group
  final bool specialAccess;
  final int rank; // some title advancements carry a rank gate

  const TitleAdvancement({
    required this.name,
    this.type = 'skill',
    this.specialAccess = false,
    this.rank = 0,
  });

  TitleAdvancement.fromJson(Map<String, dynamic> json)
      : name = json['name'] ?? '',
        type = json['type'] ?? 'skill',
        specialAccess = json['special_access'] ?? false,
        rank = json['rank'] ?? 0;

  Map<String, dynamic> toJson() => {
        'name': name,
        'type': type,
        'special_access': specialAccess,
        if (rank > 0) 'rank': rank,
      };
}

class SocialAwardConstraint {
  final String type; // min | max | equals | between
  /// The bound: a number for min/max/equals; for `between` the two-element
  /// `[low, high]` list the data keeps under the key `range`.
  final dynamic value;

  const SocialAwardConstraint({this.type = '', this.value});

  SocialAwardConstraint.fromJson(Map<String, dynamic> json)
      : type = json['type'] ?? '',
        value = json['value'] ?? json['range'];

  /// The `[low, high]` bounds of a `between` constraint, or null.
  ({int low, int high})? get range {
    final v = value;
    if (v is List && v.length == 2 && v.every((e) => e is num)) {
      return (low: (v[0] as num).toInt(), high: (v[1] as num).toInt());
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        if (range != null) 'range': value else 'value': value,
      };
}

class SocialAward {
  final int baseAward;
  final String awardAttribute; // Honor | Glory | Status
  final SocialAwardConstraint? constraint;

  const SocialAward({
    this.baseAward = 0,
    this.awardAttribute = '',
    this.constraint,
  });

  SocialAward.fromJson(Map<String, dynamic> json)
      : baseAward = json['base_award'] ?? 0,
        awardAttribute = json['award_attribute'] ?? '',
        constraint = json['constraint'] == null
            ? null
            : SocialAwardConstraint.fromJson(json['constraint']);

  Map<String, dynamic> toJson() => {
        'base_award': baseAward,
        'award_attribute': awardAttribute,
        if (constraint != null) 'constraint': constraint!.toJson(),
      };
}

class Title {
  final String name;
  final int xpToCompletion;
  final String titleAbility;
  final List<TitleAdvancement> advancements;
  final List<SocialAward> socialAwards;
  final int stipendKoku; // Heroes of Rokugan campaign titles only
  final Reference reference;

  const Title({
    required this.name,
    this.xpToCompletion = 0,
    this.titleAbility = '',
    this.advancements = const [],
    this.socialAwards = const [],
    this.stipendKoku = 0,
    this.reference = const Reference(),
  });

  Title.fromJson(Map<String, dynamic> json)
      : name = json['name'] ?? '',
        xpToCompletion = json['xp_to_completion'] ?? 0,
        titleAbility = json['title_ability'] ?? '',
        advancements = [
          for (final a in json['advancements'] ?? [])
            TitleAdvancement.fromJson(a)
        ],
        socialAwards = [
          for (final s in json['social_awards'] ?? []) SocialAward.fromJson(s)
        ],
        stipendKoku = json['stipend_koku'] ?? 0,
        reference = Reference.fromJson(json['reference'] ?? {});

  Map<String, dynamic> toJson() => {
        'name': name,
        'xp_to_completion': xpToCompletion,
        'title_ability': titleAbility,
        'advancements': [for (final a in advancements) a.toJson()],
        'social_awards': [for (final s in socialAwards) s.toJson()],
        if (stipendKoku > 0) 'stipend_koku': stipendKoku,
        'reference': reference.toJson(),
      };
}

/// Rōnin question 8 options: either an attribute bonus (Glory/Honor) or a
/// pick-one-skill outcome.
class Question8Option {
  final String option;
  final String attribute; // set when the outcome is a flat attribute bonus
  final int value;
  final String outcomeType; // set when the outcome is a choice (e.g. Skills)
  final List<String> values;

  const Question8Option({
    this.option = '',
    this.attribute = '',
    this.value = 0,
    this.outcomeType = '',
    this.values = const [],
  });

  Question8Option.fromJson(Map<String, dynamic> json)
      : option = json['option'] ?? '',
        attribute = json['outcome']?['attribute'] ?? '',
        value = json['outcome']?['value'] ?? 0,
        outcomeType = json['outcome']?['type'] ?? '',
        values = List<String>.from(json['outcome']?['values'] ?? []);

  Map<String, dynamic> toJson() => {
        'option': option,
        'outcome': attribute.isNotEmpty
            ? {'attribute': attribute, 'value': value}
            : {'type': outcomeType, 'values': values},
      };
}

/// A user-entered rules description (the app ships none for copyright
/// reasons); lives only in the homebrew/user overlay.
class Description {
  final String name;
  final String description;
  final String shortDesc;

  const Description({
    required this.name,
    this.description = '',
    this.shortDesc = '',
  });

  Description.fromJson(Map<String, dynamic> json)
      : name = json['name'] ?? '',
        description = json['description'] ?? '',
        shortDesc = json['short_desc'] ?? '';

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'short_desc': shortDesc,
      };
}

/// Heroes of Rokugan rōnin "family" background (campaign Twenty Questions,
/// Question 2). Empty [ringOptions] / an empty skill-choice list means any
/// ring or skill may be picked.
class HorRoninBackground {
  final String name;
  final List<String> ringOptions;
  final List<List<String>> skillChoices;
  final int glory;
  final Price startingWealth;
  final Reference reference;

  const HorRoninBackground({
    required this.name,
    this.ringOptions = const [],
    this.skillChoices = const [],
    this.glory = 0,
    this.startingWealth = const Price(),
    this.reference = const Reference(),
  });

  HorRoninBackground.fromJson(Map<String, dynamic> json)
      : name = json['name'] ?? '',
        ringOptions = List<String>.from(json['ring_options'] ?? []),
        skillChoices = [
          for (final choice in json['skill_choices'] ?? [])
            List<String>.from(choice)
        ],
        glory = json['glory'] ?? 0,
        startingWealth = Price.fromJson(json['starting_wealth'] ?? {}),
        reference = Reference.fromJson(json['reference'] ?? {});
}

/// Heroes of Rokugan campaign ban lists (house rules document).
class HorBans {
  final List<String> schoolBooks; // whole sourcebooks whose schools are banned
  final List<String> schools;
  final List<String> roninSchools; // the allowed rōnin school list
  final List<String> advantages;
  final List<String> advantagesCreationOnly; // banned at creation only

  const HorBans({
    this.schoolBooks = const [],
    this.schools = const [],
    this.roninSchools = const [],
    this.advantages = const [],
    this.advantagesCreationOnly = const [],
  });

  HorBans.fromJson(Map<String, dynamic> json)
      : schoolBooks = List<String>.from(json['school_books'] ?? []),
        schools = List<String>.from(json['schools'] ?? []),
        roninSchools = List<String>.from(json['ronin_schools'] ?? []),
        advantages = List<String>.from(json['advantages'] ?? []),
        advantagesCreationOnly =
            List<String>.from(json['advantages_creation_only'] ?? []);
}

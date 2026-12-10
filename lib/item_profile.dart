// The numbers and qualities of one equipment row, as a value: what a weapon
// grip, a suit of armor or a personal effect reads on the sheet. Pure data,
// no Flutter imports and no game data.
//
// Three things in the app are comparisons of two profiles and nothing more:
//  * an item is out of date when its stored profile is not what its
//    patterns give today;
//  * an item differs from the book when a reset would change its profile;
//  * an edit changed nothing when the profile before equals the one after.
//
// Everything that compares two quality names goes through [sameQuality], so
// "Razor-Edged" and "Razor-edged", or "Prepare" and "Prepare (2)", are one
// quality everywhere.

import 'rules_constants.dart';

/// A number on an item's profile. The one table the pattern engine, the
/// saved pre-pattern profile, the item editor and the tests all walk: a
/// stat an item type does not have is a fact of this table, not a check
/// somewhere else.
enum ItemStat {
  rangeMin('range_min', itemTypeWeapon),
  rangeMax('range_max', itemTypeWeapon),
  damage('damage', itemTypeWeapon),
  deadliness('deadliness', itemTypeWeapon),
  physicalResistance('physical_resistance', itemTypeArmor),
  supernaturalResistance('supernatural_resistance', itemTypeArmor);

  const ItemStat(this.key, this.itemType);

  /// The save-file key, also the key pattern data uses.
  final String key;

  /// The one item type that has this stat.
  final String itemType;

  static ItemStat? byKey(String key) {
    for (final stat in values) {
      if (stat.key == key) return stat;
    }
    return null;
  }

  /// The stats an item of [type] has, in sheet order.
  static List<ItemStat> of(String type) =>
      [for (final stat in values) if (stat.itemType == type) stat];
}

/// One row's profile. Immutable, compared by value.
class ItemProfile {
  final Map<ItemStat, int> _stats;
  final List<String> qualities;
  final String skill;
  final int price;
  final String unit;
  final int rarity;

  ItemProfile({
    Map<ItemStat, int> stats = const {},
    List<String> qualities = const [],
    this.skill = '',
    this.price = 0,
    this.unit = 'zeni',
    this.rarity = 0,
  })  : _stats = Map.unmodifiable({
          for (final stat in ItemStat.values) stat: stats[stat] ?? 0,
        }),
        qualities = List.unmodifiable(qualities);

  int operator [](ItemStat stat) => _stats[stat]!;

  ItemProfile copyWith({
    Map<ItemStat, int>? stats,
    List<String>? qualities,
    String? skill,
    int? price,
    String? unit,
    int? rarity,
  }) =>
      ItemProfile(
        stats: {..._stats, ...?stats},
        qualities: qualities ?? this.qualities,
        skill: skill ?? this.skill,
        price: price ?? this.price,
        unit: unit ?? this.unit,
        rarity: rarity ?? this.rarity,
      );

  /// Null unless [json] carries every profile key with the right type: a
  /// half-written profile is not guessed at.
  static ItemProfile? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final stats = <ItemStat, int>{};
    for (final stat in ItemStat.values) {
      final value = json[stat.key];
      if (value is! int) return null;
      stats[stat] = value;
    }
    final qualities = json['qualities'];
    final skill = json['skill'];
    final price = json['price'];
    final unit = json['unit'];
    final rarity = json['rarity'];
    if (qualities is! List ||
        qualities.any((q) => q is! String) ||
        skill is! String ||
        price is! int ||
        unit is! String ||
        rarity is! int) {
      return null;
    }
    return ItemProfile(
      stats: stats,
      qualities: List<String>.from(qualities),
      skill: skill,
      price: price,
      unit: unit,
      rarity: rarity,
    );
  }

  Map<String, dynamic> toJson() => {
        for (final stat in ItemStat.values) stat.key: this[stat],
        'qualities': qualities,
        'skill': skill,
        'price': price,
        'unit': unit,
        'rarity': rarity,
      };

  /// Two profiles are equal when they read the same on the sheet: the same
  /// numbers and the same set of qualities, whatever their order or
  /// spelling.
  @override
  bool operator ==(Object other) =>
      other is ItemProfile &&
      ItemStat.values.every((stat) => this[stat] == other[stat]) &&
      skill == other.skill &&
      price == other.price &&
      unit == other.unit &&
      rarity == other.rarity &&
      _qualityKeys(qualities).length == _qualityKeys(other.qualities).length &&
      _qualityKeys(qualities).containsAll(_qualityKeys(other.qualities));

  @override
  int get hashCode => Object.hash(
        Object.hashAll(_stats.values),
        skill,
        price,
        unit,
        rarity,
        Object.hashAllUnordered(_qualityKeys(qualities)),
      );
}

Set<String> _qualityKeys(Iterable<String> qualities) =>
    {for (final q in qualities) qualityKey(q)};

/// What makes two spellings the same quality: case, and a trailing value in
/// parentheses ("Prepare (2)").
String qualityKey(String quality) => quality
    .replaceFirst(RegExp(r'\s*\([^)]*\)\s*$'), '')
    .trim()
    .toLowerCase();

bool sameQuality(String a, String b) => qualityKey(a) == qualityKey(b);

bool hasQuality(Iterable<String> qualities, String quality) =>
    qualities.any((q) => sameQuality(q, quality));

/// [qualities] without [quality], in whatever spelling it was held.
List<String> withoutQuality(Iterable<String> qualities, String quality) =>
    [for (final q in qualities) if (!sameQuality(q, quality)) q];

/// [qualities] followed by each of [more] it does not already hold: the same
/// quality never counts twice (Core p. 241).
List<String> withQualities(Iterable<String> qualities, Iterable<String> more) {
  final result = [...qualities];
  for (final quality in more) {
    if (!hasQuality(result, quality)) result.add(quality);
  }
  return result;
}

/// The qualities that cannot share an item with [quality] (Core p. 241).
List<String> opposedTo(String quality) => [
      for (final (a, b) in opposedQualityPairs) ...[
        if (sameQuality(a, quality)) b,
        if (sameQuality(b, quality)) a,
      ]
    ];

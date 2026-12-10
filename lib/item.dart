import 'game_data_models.dart';
import 'item_profile.dart';
import 'rules_constants.dart';

/// What a patterned item was before its patterns, and which of them the app
/// worked out ([applied]); see lib/item_patterns.dart. Keys this build does
/// not know are kept and written back.
class PatternBase {
  final ItemProfile profile;
  final List<String> applied;
  final Map<String, dynamic> extra;

  PatternBase({
    required this.profile,
    required List<String> applied,
    this.extra = const {},
  }) : applied = List.unmodifiable(applied);

  /// Null when [json] is not a complete base: the item's patterns are then
  /// labels, and no missing number is guessed.
  static PatternBase? tryFromJson(Object? json) {
    final profile = ItemProfile.tryFromJson(json);
    if (profile == null || json is! Map) return null;
    final applied = json['applied'];
    if (applied is! List ||
        applied.isEmpty ||
        applied.any((name) => name is! String)) {
      return null;
    }
    final known = {...profile.toJson().keys, 'applied'};
    return PatternBase(
      profile: profile,
      applied: List<String>.from(applied),
      extra: {
        for (final entry in json.entries)
          if (!known.contains(entry.key)) '${entry.key}': entry.value,
      },
    );
  }

  Map<String, dynamic> toJson() =>
      {...profile.toJson(), 'applied': applied, ...extra};
}

/// An item instance carried by a character. Stored denormalized (like the
/// original app's 19-column equipment rows) so customized and homebrew items
/// survive independently of the game data.
class Item {
  String type; // Weapon | Armor | Personal Effect
  String name;
  String description;
  String shortDesc;
  String book;
  String page;
  int price;
  String unit; // koku | bu | zeni
  int rarity;
  List<String> qualities;
  // Weapon-only fields.
  String category;
  String skill;
  String grip;
  int rangeMin;
  int rangeMax;
  int damage;
  int deadliness;
  // Armor-only fields.
  int physicalResistance;
  int supernaturalResistance;

  /// The book item this one was made from, when it has since been given a
  /// name of its own ("Grandfather's Sword", from a Katana); '' when it
  /// still has the book's name or was made up. What the book says about an
  /// item (its description, its numbers for a reset, what patterns are made
  /// for it) is looked up by [bookName], so naming a sword does not cut it
  /// off from its book entry.
  String origin;

  /// Set while the app works out at least one of the item's patterns; the
  /// pattern names themselves sit in [qualities], as the original app kept
  /// them.
  PatternBase? patternBase;

  /// Save-file keys this build does not know, written back untouched so an
  /// item saved by a newer build survives a round trip through this one.
  Map<String, dynamic> extra;

  Item({
    required this.type,
    required this.name,
    this.description = '',
    this.shortDesc = '',
    this.book = '',
    this.page = '',
    this.price = 0,
    this.unit = 'zeni',
    this.rarity = 0,
    this.qualities = const [],
    this.category = '',
    this.skill = '',
    this.grip = '',
    this.rangeMin = 0,
    this.rangeMax = 0,
    this.damage = 0,
    this.deadliness = 0,
    this.physicalResistance = 0,
    this.supernaturalResistance = 0,
    this.origin = '',
    this.patternBase,
    this.extra = const {},
  });

  /// The name to look this item up under in the book.
  String get bookName => origin.isEmpty ? name : origin;

  /// An independent copy: lists and the pattern base are not shared.
  Item copy() => Item.fromJson(toJson());

  int stat(ItemStat stat) => switch (stat) {
        ItemStat.rangeMin => rangeMin,
        ItemStat.rangeMax => rangeMax,
        ItemStat.damage => damage,
        ItemStat.deadliness => deadliness,
        ItemStat.physicalResistance => physicalResistance,
        ItemStat.supernaturalResistance => supernaturalResistance,
      };

  void setStat(ItemStat stat, int value) {
    switch (stat) {
      case ItemStat.rangeMin:
        rangeMin = value;
      case ItemStat.rangeMax:
        rangeMax = value;
      case ItemStat.damage:
        damage = value;
      case ItemStat.deadliness:
        deadliness = value;
      case ItemStat.physicalResistance:
        physicalResistance = value;
      case ItemStat.supernaturalResistance:
        supernaturalResistance = value;
    }
  }

  bool get isWeapon => type == itemTypeWeapon;
  bool get isArmor => type == itemTypeArmor;

  /// Regroups consecutive per-grip rows of one weapon (as emitted by
  /// [Item.fromWeapon]) into a single group, so the UI and PDF can present
  /// one weapon with multiple grips. A repeated grip name starts a new group,
  /// keeping two copies of the same weapon separate.
  static List<List<Item>> gripGroups(Iterable<Item> weapons) {
    final groups = <List<Item>>[];
    for (final weapon in weapons) {
      final current = groups.isEmpty ? null : groups.last;
      if (current != null &&
          current.first.name == weapon.name &&
          !current.any((item) => item.grip == weapon.grip)) {
        current.add(weapon);
      } else {
        groups.add([weapon]);
      }
    }
    return groups;
  }

  /// Builds the weapon item for one grip, applying that grip's stat effects
  /// (the original app emits one row per grip).
  factory Item.fromWeapon(Weapon weapon, WeaponGrip grip) {
    var damage = weapon.damage;
    var deadliness = weapon.deadliness;
    var rangeMin = weapon.rangeMin;
    var rangeMax = weapon.rangeMax;
    var skill = weapon.skill;
    var qualities = List.of(weapon.qualities);
    for (final effect in grip.effects) {
      final value = effect.value;
      switch (effect.attribute) {
        case 'damage' when value is int:
          damage += value;
        case 'deadliness' when value is int:
          deadliness += value;
        // A grip's range is printed whole ("Range 1-3" for a thrown
        // shuriken), so it replaces the weapon's; a bare number widens it.
        case 'range' when value is Map:
          rangeMin = value['min'] ?? rangeMin;
          rangeMax = value['max'] ?? rangeMax;
        case 'range' when value is int:
          rangeMax += value;
        // A thrown grip is a Ranged attack with a Melee weapon.
        case 'skill' when value is String:
          skill = value;
        case 'quality' when value is String:
          qualities = withQualities(qualities, [value]);
      }
    }
    return Item(
      type: itemTypeWeapon,
      name: weapon.name,
      book: weapon.reference.book,
      page: weapon.reference.page,
      price: weapon.price.value,
      unit: weapon.price.unit,
      rarity: weapon.rarity,
      qualities: qualities,
      category: weapon.category,
      skill: skill,
      grip: grip.name,
      rangeMin: rangeMin,
      rangeMax: rangeMax,
      damage: damage,
      deadliness: deadliness,
    );
  }

  factory Item.fromArmor(Armor armor) {
    var physical = 0;
    var supernatural = 0;
    for (final resistance in armor.resistances) {
      if (resistance.category == 'Physical') physical = resistance.value;
      if (resistance.category == 'Supernatural') {
        supernatural = resistance.value;
      }
    }
    return Item(
      type: itemTypeArmor,
      name: armor.name,
      book: armor.reference.book,
      page: armor.reference.page,
      price: armor.price.value,
      unit: armor.price.unit,
      rarity: armor.rarity,
      qualities: List.of(armor.qualities),
      physicalResistance: physical,
      supernaturalResistance: supernatural,
    );
  }

  factory Item.fromPersonalEffect(PersonalEffect effect) => Item(
        type: itemTypePersonalEffect,
        name: effect.name,
        book: effect.reference.book,
        page: effect.reference.page,
        price: effect.price.value,
        unit: effect.price.unit,
        rarity: effect.rarity,
        qualities: List.of(effect.qualities),
      );

  Item.fromJson(Map<String, dynamic> json)
      : type = json['type'] ?? itemTypePersonalEffect,
        name = json['name'] ?? '',
        description = json['description'] ?? '',
        shortDesc = json['short_desc'] ?? '',
        book = json['book'] ?? '',
        page = json['page']?.toString() ?? '',
        price = json['price'] ?? 0,
        unit = json['unit'] ?? 'zeni',
        rarity = json['rarity'] ?? 0,
        qualities = List<String>.from(json['qualities'] ?? []),
        category = json['category'] ?? '',
        skill = json['skill'] ?? '',
        grip = json['grip'] ?? '',
        rangeMin = json['range_min'] ?? 0,
        rangeMax = json['range_max'] ?? 0,
        damage = json['damage'] ?? 0,
        deadliness = json['deadliness'] ?? 0,
        physicalResistance = json['physical_resistance'] ?? 0,
        supernaturalResistance = json['supernatural_resistance'] ?? 0,
        origin = json['book_name'] is String ? json['book_name'] : '',
        patternBase = PatternBase.tryFromJson(json['pattern_base']),
        extra = {
          for (final entry in json.entries)
            if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
        };

  static const _knownKeys = {
    'type', 'name', 'description', 'short_desc', 'book', 'page', 'price',
    'unit', 'rarity', 'qualities', 'category', 'skill', 'grip', 'range_min',
    'range_max', 'damage', 'deadliness', 'physical_resistance',
    'supernatural_resistance', 'book_name', 'pattern_base', //
  };

  Map<String, dynamic> toJson() => {
        'type': type,
        'name': name,
        'description': description,
        'short_desc': shortDesc,
        'book': book,
        'page': page,
        'price': price,
        'unit': unit,
        'rarity': rarity,
        'qualities': qualities,
        'category': category,
        'skill': skill,
        'grip': grip,
        'range_min': rangeMin,
        'range_max': rangeMax,
        'damage': damage,
        'deadliness': deadliness,
        'physical_resistance': physicalResistance,
        'supernatural_resistance': supernaturalResistance,
        // All omitted on an ordinary item, so its save is unchanged. An
        // older build ignores them: it reads only the keys above.
        if (origin.isNotEmpty && origin != name) 'book_name': origin,
        if (patternBase != null) 'pattern_base': patternBase!.toJson(),
        ...extra,
      };
}

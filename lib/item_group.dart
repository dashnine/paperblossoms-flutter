// One owned item: a weapon with all its grip rows, a suit of armor, or a
// personal effect. The Equipment tab, both printed sheets, the item editor,
// the book check and Undo all work on an [ItemGroup], so weapons, armor and
// personal effects share one code path. Pure rules, no Flutter imports.
//
// A pattern on an item is in one of three states ([PatternMode]):
//  * worked out — the app keeps the pre-pattern profile ([Item.patternBase])
//    and computes the numbers, so the pattern can be removed exactly;
//  * a label — the name is on the item and the numbers are whatever the
//    player entered. This is also what a pattern becomes after a round trip
//    through an older build, which keeps the name but not the base;
//  * built in — the book's item is already made in it (Kakita Katana).
//
// Invariants:
//  * Saved numbers never change behind the player's back. An item whose
//    patterns no longer give its stored numbers is [isOutOfDate] and stays
//    as saved until the player chooses [updated] or [asLabels].
//  * The name in the qualities list says a pattern is on the item;
//    [PatternBase.applied] only says the app did its arithmetic.

import 'game_data.dart';
import 'game_data_models.dart';
import 'item.dart';
import 'item_patterns.dart';
import 'item_profile.dart';
import 'rules_constants.dart';

enum PatternMode { builtIn, label, workedOut }

/// A pattern on an owned item. [data] is null when the pattern is no longer
/// in the game data (a removed homebrew pack).
class OwnedPattern {
  final String name;
  final PatternMode mode;

  const OwnedPattern(this.name, this.mode);

  ItemPattern? get data => gameData.itemPatternByName(name);
  bool get isWorkedOut => mode == PatternMode.workedOut;
}

/// Why a pattern is an unusual choice for an item. None of them stops it.
enum PatternWarning {
  /// The book makes it for another kind of item.
  notMadeForThis,

  /// The rules stop at two patterns on one item (Shadowlands p. 89).
  moreThanTwo,

  /// It changes a number this kind of item does not have.
  partlyNotShown,

  /// Part of it was written for a newer build.
  partlyUnsupported,
}

class ItemGroup {
  final List<Item> rows;

  ItemGroup(this.rows) : assert(rows.isNotEmpty);

  /// The owned items among [items]: the weapons by grip group (see
  /// [Item.gripGroups]), then everything else one by one.
  static List<ItemGroup> of(Iterable<Item> items) => [
        ...Item.gripGroups(items.where((item) => item.isWeapon))
            .map(ItemGroup.new),
        for (final item in items)
          if (!item.isWeapon) ItemGroup([item]),
      ];

  Item get first => rows.first;
  String get name => first.name;

  /// The book item this is, whatever the player calls it (see
  /// [Item.bookName]); the same as [name] for most items.
  String get bookName => first.bookName;
  bool get isRenamed => bookName != name;
  String get type => first.type;

  /// The book's description of the item as the player imported it: under
  /// the item's own name if there is one (a description written for it),
  /// else under the book item it is. [short] for the one-line form.
  String bookText({bool short = false}) {
    for (final lookup in {name, bookName}) {
      final brief = gameData.shortDescFor(lookup);
      final full = gameData.descriptionFor(lookup);
      final text = short ? brief : (full.isNotEmpty ? full : brief);
      if (text.isNotEmpty) return text;
    }
    return '';
  }

  /// The qualities every row has (a weapon's own), and those only [row]
  /// has (its grip's).
  List<String> get sharedQualities => sharedQualitiesOf(rows);
  List<String> extraQualities(Item row) => [
        for (final q in realQualities(row))
          if (!hasQuality(sharedQualities, q)) q
      ];

  /// Whether the app is working out this item's patterns: every row has a
  /// base and they agree on which patterns. Anything less is treated as
  /// labels, and no number is guessed.
  bool get isWorkedOut =>
      rows.every((row) => row.patternBase != null) &&
      rows.every((row) =>
          _sameNames(row.patternBase!.applied, first.patternBase!.applied));

  List<String> get _applied => isWorkedOut ? first.patternBase!.applied : [];

  /// Every pattern on the item: built in, then as named on it.
  ///
  /// A pattern is built in by the book item this is, under any name. Its
  /// own name written on the item as a label says the same thing (a renamed
  /// Kakita Katana carries it so that a build without the book link still
  /// shows it) and is not a second pattern or one to switch on: the book's
  /// stats already include it. One that is auto-adjusting is shown as that
  /// even so (a katana made in the Kakita pattern, then named "Kakita
  /// Katana"): hiding it would leave it changing the stats unseen.
  List<OwnedPattern> get patterns {
    final named = patternNamesOn(first);
    final builtIn = builtInItemPatterns[bookName] ?? const <String>[];
    bool adjusting(String pattern) => _applied.contains(pattern);
    return [
      for (final pattern in builtIn)
        if (!adjusting(pattern)) OwnedPattern(pattern, PatternMode.builtIn),
      for (final pattern in named)
        if (adjusting(pattern))
          OwnedPattern(pattern, PatternMode.workedOut)
        else if (!builtIn.contains(pattern))
          OwnedPattern(pattern, PatternMode.label),
    ];
  }

  /// The rows as they were before any worked-out pattern, pattern names
  /// left off. Copies: editing them touches nothing.
  List<Item> get baseRows => [
        for (final row in rows)
          withProfile(
              row, isWorkedOut ? row.patternBase!.profile : profileOf(row)),
      ];

  /// The stored numbers are not what the patterns give today: a pattern's
  /// data changed or is gone, or the file was edited by hand.
  bool get isOutOfDate {
    if (!isWorkedOut) return false;
    final names = patternNamesOn(first);
    if (_applied.any((name) =>
        gameData.itemPatternByName(name) == null || !names.contains(name))) {
      return true;
    }
    final fresh = patternedRows(baseRows, patterns);
    return !sameProfiles(rows, fresh);
  }

  /// This item with its patterns worked out against today's data. A pattern
  /// the data no longer has is dropped, with whatever it changed.
  List<Item> get updated => patternedRows(baseRows, [
        for (final pattern in patterns)
          if (pattern.mode != PatternMode.builtIn && pattern.data != null)
            pattern
      ]);

  /// This item with its numbers kept exactly and every pattern a label.
  List<Item> get asLabels => [
        for (final row in rows)
          withProfile(row, profileOf(row),
              patternNames: patternNamesOn(row)),
      ];

  /// The book's rows for this item, or null for an item the player made up.
  /// Two book weapons share a name (Moshi Sun Ax); the category decides.
  List<Item>? get bookRows {
    switch (type) {
      case itemTypeWeapon:
        final named =
            gameData.weapons.where((w) => w.name == bookName).toList();
        if (named.isEmpty) return null;
        final weapon = named.firstWhere((w) => w.category == first.category,
            orElse: () => named.first);
        return [for (final grip in weapon.grips) Item.fromWeapon(weapon, grip)];
      case itemTypeArmor:
        final armor = gameData.armorByName(bookName);
        return armor == null ? null : [Item.fromArmor(armor)];
      default:
        final effect = gameData.personalEffectByName(bookName);
        return effect == null ? null : [Item.fromPersonalEffect(effect)];
    }
  }

  /// The base rows a reset to the book would give, or null for a made-up
  /// item: the book's numbers, with the player's notes and every quality the
  /// book entry has on none of its grips (an heirloom's, a campaign mark).
  List<Item>? get bookBaseRows {
    final book = bookRows;
    if (book == null) return null;
    final bookQualities = {for (final row in book) ...row.qualities};
    final kept = <String>[];
    for (final row in baseRows) {
      for (final q in realQualities(row)) {
        if (!hasQuality(bookQualities, q) && !hasQuality(kept, q)) kept.add(q);
      }
    }
    final own = baseRows;
    return [
      for (final (i, row) in book.indexed)
        row
          // The player's name for it, and the book name it goes by.
          ..name = first.name
          ..origin = first.origin
          ..qualities = withQualities(row.qualities, kept)
          ..description = first.description
          ..shortDesc = first.shortDesc
          // Keys this build does not know stay with the grip they were on.
          ..extra = own.length == book.length ? own[i].extra : first.extra,
    ];
  }

  /// What a reset to the book would change, row by row (empty for an item
  /// that already matches, or one the player made up). An item changed on
  /// purpose shows here too; only the player knows which is which.
  List<List<ProfileChange>> get bookDifferences {
    final book = bookBaseRows;
    if (book == null) return const [];
    final base = baseRows;
    if (book.length != base.length) {
      return [
        for (final row in book) profileDifferences(ItemProfile(), profileOf(row))
      ];
    }
    final differences = [
      for (var i = 0; i < book.length; i++)
        profileDifferences(profileOf(base[i]), profileOf(book[i])),
    ];
    return differences.every((d) => d.isEmpty) ? const [] : differences;
  }

  bool get differsFromBook => bookDifferences.isNotEmpty;

  /// This item reset to the book, its patterns put back on as they were.
  List<Item>? get resetToBook {
    final book = bookBaseRows;
    return book == null ? null : patternedRows(book, patterns);
  }

  /// Whether some pattern is made for exactly this kind of item (blasting
  /// powder, a scroll), as opposed to one made for anything at all.
  bool get hasPatternMadeForIt => gameData.itemPatterns.any((pattern) =>
      pattern.appliesTo.types.contains(type) &&
      patternFits(pattern, baseRows.first));

  /// What is unusual about putting [pattern] on this item.
  List<PatternWarning> warningsFor(ItemPattern pattern) {
    final base = baseRows.first;
    return [
      if (!patternFits(pattern, base)) PatternWarning.notMadeForThis,
      if (patterns.length >= maxPatternsPerItem) PatternWarning.moreThanTwo,
      if (recomputeProfile(base, [pattern]).changes.any((c) => c is NotShown))
        PatternWarning.partlyNotShown,
      if (pattern.partlyUnsupported) PatternWarning.partlyUnsupported,
    ];
  }

  /// Puts [replacement] where this item's rows are in [equipment]; false,
  /// and nothing changed, when they are no longer all there.
  bool replaceIn(List<Item> equipment, List<Item> replacement) {
    final indices = [for (final row in rows) equipment.indexOf(row)];
    if (indices.contains(-1)) return false;
    indices.sort();
    for (final index in indices.reversed) {
      equipment.removeAt(index);
    }
    equipment.insertAll(indices.first, replacement);
    return true;
  }
}

bool _sameNames(List<String> a, List<String> b) =>
    a.length == b.length && a.toSet().containsAll(b);

/// The qualities every one of [rows] has.
List<String> sharedQualitiesOf(List<Item> rows) => [
      for (final q in realQualities(rows.first))
        if (rows.every((row) => hasQuality(realQualities(row), q))) q
    ];

/// Whether two sets of rows are the same owned item in every way a player
/// can see or change: an edit that leaves this true changed nothing.
bool sameOwned(List<Item> a, List<Item> b) {
  if (!sameProfiles(a, b)) return false;
  // Notes belong to the item, not to a grip: the first row's are shown.
  if (a.first.description != b.first.description) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i].name != b[i].name ||
        a[i].bookName != b[i].bookName ||
        a[i].category != b[i].category) {
      return false;
    }
  }
  // The same patterns, each switched the same way.
  final ga = ItemGroup(a);
  final gb = ItemGroup(b);
  String key(OwnedPattern pattern) => '${pattern.name}/${pattern.mode.name}';
  if (!_sameNames(ga.patterns.map(key).toList(), gb.patterns.map(key).toList())) {
    return false;
  }
  // And, under auto-adjusting patterns, the same stats before them: a
  // changed base price can come to the same halved price.
  if (ga.isWorkedOut && gb.isWorkedOut) {
    for (var i = 0; i < a.length; i++) {
      if (a[i].patternBase!.profile != b[i].patternBase!.profile) return false;
    }
  }
  return true;
}

/// Whether two sets of rows read the same on the sheet, grip for grip.
bool sameProfiles(List<Item> a, List<Item> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i].grip != b[i].grip || profileOf(a[i]) != profileOf(b[i])) {
      return false;
    }
  }
  return true;
}

/// [baseRows] made in [patterns]: worked-out ones change the numbers and
/// leave a base behind; labels and worked-out ones alike are named on the
/// item. Built-in patterns are the item's own and add nothing.
List<Item> patternedRows(List<Item> baseRows, List<OwnedPattern> patterns) {
  final named = [
    for (final pattern in patterns)
      if (pattern.mode != PatternMode.builtIn) pattern
  ];
  final workedOut = [for (final p in named) if (p.isWorkedOut) p];
  final data = [for (final p in workedOut) if (p.data != null) p.data!];
  return [
    for (final row in baseRows)
      withProfile(
        row,
        recomputeProfile(row, data).profile,
        patternNames: [for (final p in named) p.name],
        patternBase: workedOut.isEmpty
            ? null
            : PatternBase(
                profile: profileOf(row),
                applied: [for (final p in workedOut) p.name],
              ),
      ),
  ];
}

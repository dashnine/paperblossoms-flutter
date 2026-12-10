import '../game_data.dart';
import '../item.dart';
import '../item_group.dart';
import '../item_patterns.dart';
import '../item_profile.dart';
import '../rules_constants.dart';

/// One grip of the item being edited (a suit of armor or a personal effect
/// has exactly one, unnamed). Its own qualities and skill are held apart
/// from the weapon's, so changing what every grip shares never flattens
/// what only one has (a Nagamaki is Cumbersome one-handed only).
class GripDraft {
  /// The row this grip came from: its grip name, book reference and
  /// anything else the editor does not change.
  final Item template;

  /// The grip's own skill (a thrown grip is Ranged); null for the weapon's.
  String? skill;
  List<String> extras;
  final Map<ItemStat, int> stats;

  GripDraft(this.template, {this.skill, required this.extras})
      : stats = {
          for (final stat in ItemStat.values) stat: template.stat(stat),
        };

  String get grip => template.grip;
}

/// The item editor's answers, UI-free and unit-testable, mirroring
/// [WizardState]. Everything typed here is the item *before* its patterns;
/// [result] rebuilds the finished rows from scratch on demand, so a pattern
/// switched off or removed leaves no trace.
class ItemEditorState {
  final String type;

  /// The owned item being edited; null when adding a new one.
  final ItemGroup? original;

  String _name = '';
  String notes = '';
  int price = 0;
  String unit = 'zeni';
  int rarity = 0;
  String category = '';
  String skill = '';

  /// The qualities every grip has, pattern names left out.
  List<String> qualities = [];
  List<GripDraft> grips = [];

  /// The patterns on the item, each worked out or a label. A built-in one
  /// (Kakita Katana's) is the item's own and is not listed here.
  List<OwnedPattern> patterns = [];

  /// The stored numbers are not what the patterns give today. Nothing is
  /// editable, and [result] is the item exactly as saved, until the player
  /// chooses [update] or [keepNumbers].
  bool needsChoice = false;

  /// The book item this is, whatever it is called: the one it was loaded
  /// as (a renamed item says so in its save, and is believed even when that
  /// book item is not in the data just now), the one picked when adding, or
  /// the one it was last reset to. '' for an item the player made up.
  String _book = '';

  /// The book item the item as typed is made from, when its name is its
  /// own: renaming a Katana "Grandfather's Sword" keeps it a Katana in the
  /// book's eyes. '' when it has that book item's name, was made up, or has
  /// been given another book item's name (the name then says what it is).
  String get origin {
    final typed = name.trim();
    return _book.isNotEmpty && typed != _book && !gameData.hasItem(type, typed)
        ? _book
        : '';
  }

  /// The book item the item as typed is, or its own name if it is none.
  String get bookName => origin.isEmpty ? name.trim() : origin;

  /// Whether giving the item a name of its own now would keep it linked to
  /// its book entry: what the name field's hint promises.
  bool get keepsBookLink =>
      _book.isNotEmpty && name.trim() == _book && gameData.hasItem(type, _book);

  /// Built-in patterns this edit wrote onto the item as labels, and those
  /// the player then took off again.
  final _keptBuiltIns = <String>{};
  final _removed = <String>{};

  String get name => _name;

  set name(String value) {
    _name = value;
    _syncBuiltIns();
  }

  /// A book item that is made in a pattern (the Kakita Katana) carries it by
  /// being that item. Under a name of its own the pattern is also written
  /// onto the item as a label, so a build that does not know the item's
  /// book link still shows it; under the book's name again the label goes.
  void _syncBuiltIns() {
    final typed = _name.trim();
    for (final pattern in builtInItemPatterns[_book] ?? const <String>[]) {
      final at = patterns.indexWhere((p) => p.name == pattern);
      if (typed == _book) {
        if (at >= 0 &&
            (!patterns[at].isWorkedOut || _keptBuiltIns.contains(pattern))) {
          patterns.removeAt(at);
        }
        _keptBuiltIns.remove(pattern);
      } else if (at < 0 && !_removed.contains(pattern)) {
        patterns.add(OwnedPattern(pattern, PatternMode.label));
        _keptBuiltIns.add(pattern);
      }
    }
  }

  /// The book item [row] is, if any: by its stored link, else by its name.
  String _bookOf(Item row) => row.origin.isNotEmpty
      ? row.origin
      : gameData.hasItem(type, row.name)
          ? row.name
          : '';

  /// A new item starting from [rows]: a book item's, or one blank row.
  ItemEditorState.adding(List<Item> rows)
      : type = rows.first.type,
        original = null {
    _book = _bookOf(rows.first);
    _load(rows, const []);
    _syncBuiltIns();
  }

  ItemEditorState.editing(ItemGroup group)
      : type = group.type,
        original = group {
    _book = _bookOf(group.first);
    needsChoice = group.isOutOfDate;
    _loadGroup(group);
    _syncBuiltIns();
  }

  void _loadGroup(ItemGroup group) => _load(group.baseRows, [
        for (final pattern in group.patterns)
          if (pattern.mode != PatternMode.builtIn) pattern
      ]);

  void _load(List<Item> rows, List<OwnedPattern> patterns) {
    final first = rows.first;
    _name = first.name;
    notes = first.description;
    price = first.price;
    unit = first.unit;
    rarity = first.rarity;
    category = first.category;
    skill = first.skill;
    qualities = sharedQualitiesOf(rows);
    grips = [
      for (final row in rows)
        GripDraft(
          row.copy(),
          skill: row.skill == skill ? null : row.skill,
          extras: [
            for (final q in realQualities(row))
              if (!hasQuality(qualities, q)) q
          ],
        ),
    ];
    this.patterns = [...patterns];
  }

  /// The rows as typed, before any pattern.
  List<Item> get baseRows => [
        for (final grip in grips)
          grip.template.copy()
            ..name = name.trim()
            ..origin = origin
            ..description = notes
            ..price = price
            ..unit = unit
            ..rarity = rarity
            ..category = category
            ..skill = grip.skill ?? skill
            ..qualities = withQualities(qualities, grip.extras)
            ..rangeMin = grip.stats[ItemStat.rangeMin]!
            ..rangeMax = grip.stats[ItemStat.rangeMax]!
            ..damage = grip.stats[ItemStat.damage]!
            ..deadliness = grip.stats[ItemStat.deadliness]!
            ..physicalResistance = grip.stats[ItemStat.physicalResistance]!
            ..supernaturalResistance =
                grip.stats[ItemStat.supernaturalResistance]!
            ..patternBase = null,
      ];

  /// The finished item.
  List<Item> get result =>
      needsChoice ? original!.rows : patternedRows(baseRows, patterns);

  ItemGroup get resultGroup => ItemGroup(result);

  /// Whether leaving now would lose something.
  bool get isDirty =>
      original != null && !needsChoice && !sameOwned(result, original!.rows);

  /// Sets the shared qualities from [all], each once. A pattern's name
  /// typed among them is what it has always meant in a save file: the item
  /// is made in that pattern, as a label.
  void setQualities(Iterable<String> all) {
    final real = <String>[];
    for (final quality in all) {
      if (gameData.itemPatternByName(quality) != null) {
        addPattern(quality, workedOut: false);
      } else {
        real.add(quality);
      }
    }
    qualities = withQualities(const [], real);
  }

  void addPattern(String pattern, {bool workedOut = true}) {
    if (resultGroup.patterns.any((p) => p.name == pattern)) return;
    patterns.add(OwnedPattern(
        pattern, workedOut ? PatternMode.workedOut : PatternMode.label));
  }

  void removePattern(String pattern) {
    patterns.removeWhere((p) => p.name == pattern);
    _removed.add(pattern);
  }

  /// Switches whether [pattern] adjusts the item's stats.
  ///
  /// Off, it stays on the item as a label and the item reads as typed
  /// again: whatever the pattern took away or changed comes back. On, it is
  /// applied to the item as typed. Nothing is ever folded into the typed
  /// stats, so switching, saving and switching again can never apply a
  /// pattern twice or lose what it removed.
  void setWorkedOut(String pattern, bool on) {
    final switched = [
      for (final p in patterns)
        if (p.name == pattern)
          OwnedPattern(
              pattern, on ? PatternMode.workedOut : PatternMode.label)
        else
          p,
    ];
    if (on) _adoptBookBase(switched);
    patterns = switched;
  }

  /// A label whose stats already include its pattern (an item saved by an
  /// older build, which keeps the name but drops the base) must not have
  /// the pattern applied on top when it is switched on.
  ///
  /// So before [switched] takes effect this looks for a base that explains
  /// the item exactly: the book entry, made in some of the patterns that
  /// are still labels (those are the ones taken to be in the stats
  /// already), which made in the switched-on patterns gives the very stats
  /// the item has now. Found, it becomes the base: nothing moves, and
  /// switching off or removing later gives back what the pattern took.
  /// Not found (a made-up item, a renamed one whose book link an older
  /// build dropped, a hand-changed stat), the pattern is applied to the
  /// stats as typed, and the card said beforehand what that does.
  ///
  /// A quality the item has beyond the book's is taken to be the patterns'
  /// doing when they would add it and also left some other mark (Kenzō's
  /// Resplendent comes with its deadliness); otherwise it is the item's own
  /// (an heirloom's), and stays.
  void _adoptBookBase(List<OwnedPattern> switched) {
    final own = baseRows;
    final book = ItemGroup(own).bookRows;
    if (book == null || book.length != own.length) return;
    final asNow = result;
    final labels = [
      for (final pattern in switched)
        if (pattern.mode == PatternMode.label && pattern.data != null) pattern
    ];
    final bookQualities = {for (final row in book) ...row.qualities};
    final extras = <String>[
      for (final row in own)
        for (final quality in realQualities(row))
          if (!hasQuality(bookQualities, quality)) quality
    ];
    // Fewest assumptions first: no label in the stats, then one, and so on.
    final subsets = [
      for (var mask = 0; mask < 1 << labels.length; mask++)
        [
          for (var i = 0; i < labels.length; i++)
            if (mask & (1 << i) != 0) labels[i]
        ],
    ]..sort((a, b) => a.length.compareTo(b.length));
    for (final inStats in subsets) {
      final patterns = [
        for (final pattern in switched)
          if (pattern.isWorkedOut && pattern.data != null) pattern.data!,
        for (final pattern in inStats) pattern.data!,
      ];
      final changes = [
        for (final row in book) ...recomputeProfile(row, patterns).changes
      ];
      final gained = {
        for (final change in changes)
          if (change is QualityGained) qualityKey(change.quality)
      };
      final leftAMark = changes.any((change) => change is! QualityGained);
      final theirs = [
        for (final q in extras) if (!gained.contains(qualityKey(q))) q
      ];
      final assumed = patternedRows(book, [
        for (final pattern in inStats)
          OwnedPattern(pattern.name, PatternMode.workedOut)
      ]);
      for (final kept in leftAMark ? [theirs, extras] : [extras, theirs]) {
        // The item's own rows with the candidate's stats: its name, notes,
        // category and anything else it carries are not the book's to set.
        final base = [
          for (final (i, row) in own.indexed)
            withProfile(
                row,
                profileOf(assumed[i]).copyWith(
                    qualities:
                        withQualities(realQualities(assumed[i]), kept))),
        ];
        if (sameProfiles(patternedRows(base, switched), asNow)) {
          _load(base, this.patterns);
          return;
        }
      }
    }
  }

  /// Whether the book has an item of this name to go back to.
  bool get canReset => ItemGroup(baseRows).bookBaseRows != null;

  /// Refills the item as typed from the book entry. Kept: the name, the
  /// notes, the patterns with their switches as they are, and any quality
  /// the book entry has on none of its grips.
  void resetToBook() {
    final book = ItemGroup(baseRows).bookBaseRows;
    if (book == null) return;
    // From here on it is the book item it was reset to (a Katana named
    // "Wakizashi" and reset is a Wakizashi, whatever it is called next).
    _book = bookName;
    _load(book, patterns);
    _syncBuiltIns();
  }

  /// Works the patterns out against today's data. A pattern the data no
  /// longer has goes, with whatever it changed.
  void update() {
    _loadGroup(ItemGroup(original!.updated));
    needsChoice = false;
  }

  /// Keeps the numbers exactly as saved; the patterns become labels.
  void keepNumbers() {
    _loadGroup(ItemGroup(original!.asLabels));
    needsChoice = false;
  }

  /// The patterns [update] would drop.
  List<String> get lostPatterns => [
        for (final pattern in original?.patterns ?? const <OwnedPattern>[])
          if (pattern.data == null) pattern.name
      ];
}

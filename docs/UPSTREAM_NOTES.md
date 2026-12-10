# Upstream data & code issues found during the port

Issues discovered in [dashnine/PaperBlossoms](https://github.com/dashnine/PaperBlossoms)
while porting to Flutter, for filing upstream later. Our bundled copies of the
JSON in `assets/data/` were taken verbatim from `PaperBlossoms/data/json/`
except where marked **patched here**.

## 1. Mislabeled `type` fields → silent half XP (patched here)

Curriculum and title-advancement entries carry a `type` field that tells the
XP engine which namespace the entry's name lives in. The engine
(`MainWindow::isInCurriculum` / `isInTitle` in `src/tabs/advancementpage.cpp`;
ported to `lib/derived_stats.dart`) sorts entries into a skills set or a
techniques set **by that label**, then checks purchases against the matching
set only. A mislabeled entry lands in the wrong set — or expands to nothing
(`skill_group` lookup on a non-group name returns an empty list) — so buying
that advance never counts as in-curriculum and credits **half** its cost
toward rank/title progress instead of full. Technique *availability* is
unaffected (that check compares names directly), which is why nobody notices.

17 entries are affected. To fix upstream, edit `PaperBlossoms/data/json/`
and regenerate the SQLite DB with `data/scripts/json_to_db.py`.

### `schools.json` (12)

| School | Rank | Advance | Is | Should be |
|---|---|---|---|---|
| Kuni Purifier School | 1 | Skulk | `skill` | `technique` |
| Kitsuki Investigator School | 3 | Earth Shūji | `technique` | `technique_group` |
| Kitsuki Investigator School | 5 | Skulduggery | `technique` | `skill` |
| Asako Loremaster School | 2 | Air Shūji | `skill_group` | `technique_group` |
| Shinjo Outrider School | 4 | Skulk | `skill` | `technique` |
| Miya Cartographer School | 5 | Artisan's Appraisal | `skill_group` | ~~`technique`~~ superseded by #75: the *name* was wrong (book row is "Artisan Skills Skl. Grp.") |
| Moto Avenger School | 4 | Earth Invocations | `skill` | `technique_group` |
| Storm Fleet Tide Seer | 2 | Tea Ceremony | `skill` | ~~`technique`~~ superseded by #78: the *name* was wrong (book row is "Theology  Skill") |
| Student of the Talon | 5 | Kata | `technique` | `technique_group` |
| Ivory Kingdoms Sage Tradition | 5 | Kata | `technique` | `technique_group` |
| Shinomen Naga Seer Tradition | 3 | Kata | `technique` | `technique_group` |
| Shinomen Naga Seer Tradition | 5 | Theology | `technique` | `skill` |

### `titles.json` (5)

| Title | Advancement | Is | Should be |
|---|---|---|---|
| Covert Agent | Meditation | `skill_group` | `skill` |
| General | Rituals | `technique` | `technique_group` |
| General | Shūji | `technique` | `technique_group` |
| War College Graduate | Shūji | `technique` | `technique_group` |
| Animal Handler | Martial Arts [Unarmed] | `skill_group` | `skill` |

Our copies of these two files carry exactly these 17 one-word fixes (a
17-line diff against upstream; everything else is byte-identical). The
regression guard lives in `test/game_data_validation_test.dart`
("every curriculum/title type label matches what its name resolves to") and
was verified to fail against the unpatched upstream files. When syncing
future upstream data updates, re-copy the files, run that test, and re-apply
whatever it flags.

## 2. "Tewnty Goblin Thief" typo in C++ (not applicable here)

`newcharwizardpage2/3/4/7.cpp` gate the Q18 heritage bonus skill on a
hardcoded heritage-name list containing the misspelling
`"Tewnty Goblin Thief"`. The data spells it `"Twenty Goblin Thief"`
(`samurai_heritage.json`, SL table), so that heritage's bonus skill is
silently never granted in the Qt app. Our wizard drives the effect from
`other_effects.type` instead of name lists, so the bug doesn't exist here.
Upstream fix: correct the string in all four files (or switch to type-driven
dispatch).

## 3. `question_8.json` mislabels the Q8 bonus (cosmetic upstream)

The first option's outcome says `{"attribute": "Glory", "value": 10}`, but
the core rulebook (and the Qt app's own hardcoded logic in
`newcharwizardpage7.cpp`, `socialmap["Honor"] += 10`) award **+10 Honor**.
The Qt app never reads this file for the bonus, so it's latent — but anything
consuming the JSON directly (like this port, or the schema docs) inherits the
error. We follow Qt/the rulebook (+10 Honor, `lib/wizard/wizard_state.dart`).

## 4. Duplicate weapon "Moshi Sun Ax" (informational)

Listed under both *Axes* and *Polearms* in `weapons.json` with identical
stats — apparently intentional (it is both). Noted because it breaks the
assumption that weapon names are globally unique; keys must be
(category, name).

## 5. Kitsu Realm Wanderer School cites the wrong book (patched here)

Upstream `schools.json` gives the Kitsu Realm Wanderer School `"reference":
{"book": "Core", "page": 85}`, but Core p. 85 is the Shinjo Outrider School
and the Realm Wanderer (with its Celestial Alignment / Walk the Hidden Ways
abilities) appears nowhere in the core rulebook. The correct source is
**Celestial Realms, p. 85**, so our copy now reads `"book": "CR"` — the
abbreviation the data already uses for other Celestial Realms content
(e.g. the Bond with a Spirit titles). Guarded by the "Kitsu Realm Wanderer
cites Celestial Realms" test in `test/game_data_validation_test.dart`.

## 6. "Elxir of Recovery" typo in `techniques.json` (patched here)

Upstream `techniques.json` names the rank-2 Qamarist ritual from Path of
Waves "Elxir of Recovery"; the book (PoW p. 96) spells it **Elixir of
Recovery**. Nothing else in the data references the technique by name
(no curriculum or title advancement lists it), so the rename is safe.
Our copy now uses the correct spelling. Guarded by the "Elixir of Recovery
is spelled correctly" test in `test/game_data_validation_test.dart`.

## 7. "No Sacrifice Too Greate" typo in `titles.json` (patched here)

Upstream `titles.json` names the Emerald Empire Yōjimbō title ability
"No Sacrifice Too Greate"; the book (EE p. 252) spells it **No Sacrifice
Too Great**. Nothing else in the data references the ability by name, so
the rename is safe. Our copy now uses the correct spelling. Guarded by the
"No Sacrifice Too Great is spelled correctly" test in
`test/game_data_validation_test.dart`.

## 8. "Inspired Creation" name mismatch in `titles.json` (patched here)

Upstream `titles.json` names the Courts of Stone Master Artisan title
ability "Inspired Creation"; the book (CoS p. 131) prints **Inspired
Creations**. Nothing else in the data references the ability by name, so
the rename is safe. Our copy now matches the book. Guarded by the
"Inspired Creations matches the book name" test in
`test/game_data_validation_test.dart`.

## 9. "Siege Wepaons" typo in `weapons.json` (patched here)

Upstream `weapons.json` names the Shadowlands weapon category "Siege
Wepaons"; the book (SL p. 104, Table 2-1) prints **Siege Weapons**. The
category holds the Ballista and O-Gata Dohou and is user-visible wherever
weapons are grouped by category. Nothing else in the data references the
category name, so the rename is safe. Guarded by the "Siege Weapons
category is spelled correctly" test in `test/game_data_validation_test.dart`.

## 10. "Asaka Inquisitor School" name error in `schools.json` (patched here)

Upstream `schools.json` names the Shadowlands Phoenix school "Asaka
Inquisitor School"; the book (SL p. 88) prints **Asako Inquisitor
School** — Asako is the Phoenix family (upstream itself spells the Core
"Asako Loremaster School" correctly). Nothing else in the data references
the school by name, so the rename is safe. Guarded by the "Asako Inquisitor
School matches the family name" test in `test/game_data_validation_test.dart`.

## 11. "Kaisen Whispers" typo in `advantages_disadvantages.json` (patched here)

Upstream names the alternative Air Taint disadvantage "Shadowlands Taint
[Kaisen Whispers]"; the book (SL p. 98) prints **Kansen Whispers** —
kansen are the corrupt kami that mahō entreats, a term used throughout
the book. Nothing else in the data references the disadvantage by name,
so the rename is safe. Guarded by the "Kansen Whispers matches the book
name" test in `test/game_data_validation_test.dart`.

## 12. "Kifu's Oath" typo in `titles.json` (patched here)

Upstream `titles.json` names the Fields of Victory Deathseeker title
ability "Kifu's Oath"; the book (FoV p. 132) prints **Kirifu's Oath** —
named for Kirifu, the first Deathseeker (see the "Kirifu, the First
Deathseeker" sidebar on the same page). Nothing else in the data
references the ability by name, so the rename is safe. Guarded by the
"Kirifu's Oath matches the book name" test in
`test/game_data_validation_test.dart`.

## 13. "Incite True Nature" is a phantom technique (NOT patched — follow up)

Upstream `techniques.json` lists "Incite True Nature" as a learnable
rank-3 Fire shūji (3 XP) citing FoV p. 79. That page is the Isawa Tensai
School profile, and the technique's only appearance in the entire book is
in that school's rank-3 curriculum row (an unmarked "Technique" row
between "= Rank 1–4 Inspired Element Invocations" and "= Battle in the
Mind") — Fields of Victory never prints an activation/effects block for
it, and the curriculum entry lacks the bold marker the book uses for
new-in-this-book techniques. It looks like a technique that was renamed
or cut during development but left in the curriculum table (no official
FFG errata found as of 2026-07-12).

**In-situ recheck (2026-07-13, FoV audit)**: the same table's rank-1 row
lists "= Sting of Warrior's Pride", which has a real block on p. 98 —
so both names coexist in one curriculum and the "renamed to Sting of
Warrior's Pride" theory is disproven. Data's synthetic rank 3 matches
the row's curriculum rank. This is confirmed as a genuine book-side
phantom with no candidate replacement anywhere in the book.

We have NOT patched anything: the entry is kept as-is for parity with the
Qt app, and our description file (docs/fields_of_victory_descriptions.json)
documents the gap instead of inventing mechanics. Follow-ups to consider:

- ~~Check FFG/EDGE errata and community errata threads for an official
  resolution~~ **Done 2026-07-13, negative result**: FFG's final errata
  (v3.0, 8/12/2020) predates Fields of Victory (2021) and Edge Studio
  never published errata for any L5R book, so no official document can
  cover this. The name appears nowhere on the indexed web outside the
  book — no Reddit/forum threads, no community errata (lynks.se covers
  older editions only), no code repositories. The upstream entry came in
  via PaperBlossoms PR #216 (Aug 2021), which transcribed the curriculum
  table faithfully and invented the stub so the row resolves. There is
  nothing to populate the technique from.
- Decide whether to file this upstream (dashnine/PaperBlossoms) as a data
  issue: the technique is selectable and costs XP but has no rules text
  in any book.
- If errata ever names a replacement, update techniques.json, the Isawa
  Tensai curricula in schools.json, and the description file together.
  (~~A plausible in-book candidate remains "Sting of Warrior's Pride"~~
  — disproven by the 2026-07-13 in-situ recheck: both names appear as
  separate rows in the same Isawa Tensai curriculum table.)

## 14. "Rejuvinating Breath" typo in `techniques.json` and `titles.json` (patched here)

Upstream spells the Writ of the Wilds rank-3 Earth kihō "Rejuvinating
Breath" in `techniques.json` AND in the Temple Abbot title curriculum in
`titles.json`; the book (WotW p. 109, and the Temple Abbot curriculum on
p. 143) prints **Rejuvenating Breath**. Both occurrences are patched
together so the curriculum reference still resolves. Guarded by the
"Rejuvenating Breath is spelled correctly" test in
`test/game_data_validation_test.dart`.

## 15. "Eternal Mind's Gates" name error in `techniques.json` and `titles.json` (patched here)

Upstream names the Writ of the Wilds rank-4 Void kihō "Eternal Mind's
Gates" in `techniques.json` AND in the Awakened Soul title curriculum in
`titles.json`; the book (WotW p. 114, and the Awakened Soul curriculum on
p. 142) prints **Eternal Mind's Gate** (singular). Both occurrences are
patched together so the curriculum reference still resolves. Guarded by
the "Eternal Mind's Gate matches the book name" test in
`test/game_data_validation_test.dart`.

## 16. "Logical Comclusion" typo in `schools.json` (patched here)

Upstream names the Children of the Five Winds Scholar of al-Zawira
mastery ability "Logical Comclusion"; the book (CotFW p. 89) prints
**Logical Conclusion**. Nothing else references the name, so the rename
is safe. Guarded by the "Logical Conclusion is spelled correctly" test in
`test/game_data_validation_test.dart`.

## 17. "Meishŭdŭ Secrets" mojibake in `titles.json` (patched here)

Upstream garbles the Children of the Five Winds Student of Names title
ability as "Meishŭdŭ Secrets" (U+016D u-breve where U+014D ō belongs);
the book (CotFW p. 137) prints **Meishōdō Secrets**, and the data itself
spells "meishōdō" correctly everywhere else (e.g. the Iuchi Meishōdō
Master school). Nothing else references the ability name. Guarded by the
"Meishōdō Secrets matches the book name" test in
`test/game_data_validation_test.dart`.

## 18. "Mirror Armour" spelling in `armor.json` (patched here)

Upstream spells the Children of the Five Winds riding armor "Mirror
Armour"; the book (CotFW p. 103, Table 2-5) prints **Mirror Armor**, and
the data uses the US spelling "armor" everywhere else. Nothing else
references the name. Guarded by the "Mirror Armor is spelled correctly"
test in `test/game_data_validation_test.dart`.

## 19. "Ganzu Ring Axe" spelling in `weapons.json` and `schools.json` (patched here)

Upstream names the Children of the Five Winds weapon "Ganzu Ring Axe" in
`weapons.json` AND in the Ganzu Guardian Tradition's starting outfit in
`schools.json`; the book (CotFW pp. 99-100, header and Table 2-2) prints
**Ganzu Ring Ax** — the same convention as Fields of Victory's "Ichirō
Sapper Ax". Both occurrences are patched together so the outfit reference
still resolves. Guarded by the "Ganzu Ring Ax matches the book name" test
in `test/game_data_validation_test.dart`.

## 20. "Kisshūten's Blessing" broken heritage grant in `samurai_heritage.json` (patched here)

The Writ of the Wilds "Revered Parent" heritage (WotW table 2-3, p. 107)
offers a choice of "Kisshōten's Blessing" or "Famously Lucky". Upstream
spells the first outcome "Kisshūten's Blessing" (u-macron), which matches
no entry in `advantages_disadvantages.json` — the grant silently fails to
resolve. Also fixed the same entry's instructions typo "Knowledgable" →
"Knowledgeable" (Medical Innovator row). Guarded by the "Kisshōten's
Blessing heritage outcome resolves" test in
`test/game_data_validation_test.dart`.

## 21. Spiritual Debt ring die mapping reversed in `samurai_heritage.json` (patched here)

The CotFW "Spiritual Debt" heritage (table 2-1, p. 98) rolls 1–2: Fire,
3–4: Earth, 5–6: Water, 7–8: Air, 9–10: Void. Upstream instead carries
1–2: Air, 3–4: Water, 5–6: Earth, 7–8: Fire — a copy-paste of the
previous row's ("Spirit Companion", which really is Air/Water/Earth/Fire)
mapping — so rolled results grant the wrong ring. Also closed the
unbalanced paren in its instructions text. Guarded by the "Spiritual Debt
ring die mapping matches the book" test.

## 22. "Heart of a Horse" heritage name in `samurai_heritage.json` (patched here)

The book (CotFW table 2-1, p. 98) prints **Heart of the Horse**; upstream
has "Heart of a Horse". Renamed in `samurai_heritage.json` together with
the two hardcoded wizard maps that key on the exact string
(`autoGrantedTraits` / `namedItemGrants` in `lib/wizard/wizard_state.dart`
— the Qt equivalent is the heritage `switch` in
`src/characterwizard/newcharwizardpage7.cpp`, which needs the same rename
upstream). Guarded by the "Heart of the Horse matches the book name" test.

## 23. Cutting Wind Talons wrong rank in `techniques.json` (patched here)

Upstream lists the Writ of the Wilds Air kihō "Cutting Wind Talons" as
rank 4; the technique block (WotW p. 109) prints **Rank 2**, and each
ring's kihō line in that chapter runs rank 2/3/4 (Grace of the Gentle
Breeze is the 3, Step of the Storm the 4). The Tengu Mask of Air rank-1
curriculum lists it with special access, consistent with rank 2. Guarded
by the "Cutting Wind Talons is rank 2" test.

## 24. Solidify Gratitude wrong rank in `techniques.json` (patched here)

Upstream lists the CotFW Earth shūji "Solidify Gratitude" as rank 3 —
apparently read off a school-curriculum table's rank column; the
technique block (CotFW p. 114) prints **Rank 2**. Rank 2 also makes the
curricula coherent: Ide Emissary and Kitsune Mediator list it at rank 2
without special access. Guarded by the "Solidify Gratitude is rank 2"
test.

## 25. Dragonfly Grace of the Spirits School deviations in `schools.json` (patched here)

Three mismatches against the school's page (WotW p. 96):

- **Starting techniques**: the book grants BOTH "Dominion of Suijin" and
  "Reflections of P'an Ku" (no "choose one"); upstream made the pair a
  choice of one (`size: 1` → `size: 2`).
- **Rank 3 curriculum**: the book lists Courtesy, Performance, and
  Martial Arts [Melee]; upstream omits **Performance**.
- **Ranks 4–5 curriculum**: the book opens "Rank 1–4 Invocations" /
  "Rank 1–5 Invocations" (all elements); upstream restricts both rows to
  Air and Water Invocations only.

Guarded by the "Dragonfly school matches the book (WotW p. 96)" test.

## 26. Naga Seer rank-5 capstone unlearnable in `schools.json` (patched here)

The Shinomen Naga Seer Tradition's rank-5 curriculum ends in
"Ever-Changing Waves" — a rank-5 **Water invocation**, and Invocations
are not among the tradition's available technique categories. The book
(WotW p. 98) marks the row special access; upstream instead put the
special-access flag on the rank-5 Kata/Shūji group rows (which the book
does not mark) and left Ever-Changing Waves without it, making the
capstone impossible to learn. Flags swapped to match the book. Guarded by
the "Naga Seer rank-5 capstone is learnable" test.

## 27. Kitsune Mediator extra starting techniques in `schools.json` (patched here)

Upstream gives the CotFW Kitsune Mediator School a third starting
technique choice — "Call to Ride" or "Shallow Waters" — copy-pasted from
the Iuchi Horse Lord Disciple's list. The book (CotFW p. 86) grants only
"Commune with the Spirits" plus one shūji (Appreciate the Scenery or
Shallow Waters), so upstream hands every Mediator a free extra
technique. Guarded by the "Kitsune Mediator has exactly two starting
technique sets" test.

## 28. Ujik Nomad rank-2 curriculum duplicate in `schools.json` (patched here)

Upstream lists "Sudden Downpour Style" in BOTH rank 2 and rank 3 of the
Ujik Nomad Tradition curriculum. The book (CotFW p. 92) lists **Stalking
Leopard Style** at rank 2 (Sudden Downpour Style is the rank-3 entry).
Guarded by the "Ujik Nomad rank 2 teaches Stalking Leopard Style" test.

## 29. Syncretic Philosophy wrong ring in `advantages_disadvantages.json` (patched here)

Upstream marks the CotFW distinction "Syncretic Philosophy" as Air; the
book header (CotFW p. 93) prints **(Water)**. Guarded by the "Syncretic
Philosophy is a Water distinction" test.

## 30. Saddle Cutter wrong range in `weapons.json` (patched here)

Upstream gives the CotFW Saddle Cutter range 1–2; the book (CotFW p. 100,
Table 2-2) prints **0–1**. Damage 4, deadliness 6, and the rest of the
row match. Guarded by the "Saddle Cutter is a range 0-1 weapon" test.

## 31. Assorted WotW/CotFW page references (patched here)

Book-audit page-reference corrections, all cosmetic:

| File | Entry | Was | Book page |
|---|---|---|---|
| `techniques.json` | Spiritual Survey | CotFW 110 | 111 |
| `techniques.json` | Shadow of Days | CotFW 110 | 111 |
| `techniques.json` | Protection of the Flock | CotFW 110 | 111 |
| `techniques.json` | Traveler's Experience | CotFW 110 | 112 |
| `techniques.json` | Wayfinder's Instincts | CotFW 110 | 112 |
| `advantages_disadvantages.json` | Tip of the Tongue | CotFW 96 | 97 |
| `titles.json` | Temple Abbot | WotW 142 | 143 |
| `titles.json` | Doomhunter | CotFW 135 | 134 |

Guarded by the "audited WotW/CotFW page references match the books" test.

## 32. WotW/CotFW quirks verified against the books (no change)

Noted while auditing so nobody "fixes" them into bugs:

- **Medical Innovator really grants Knowledgeable Wilderness Guide**
  (WotW p. 107) despite the flavor mismatch.
- Book-side typos where the data correctly uses the real name: the
  Awakened Soul table prints "Trance of Past Lives" (technique is Trance
  of Lives Past), the White Guard Veteran table prints "Stalking Panther
  Style" (technique is Stalking Leopard Style), Laughing Mountain rank 3
  prints "Trace of Lives Past", rank 4 prints "Bend the Storm" (Bend with
  the Storm), and Table 2-2 prints the Ide Parasol Shield quality as
  "Concealed" (Concealable).
- Naga Armor / Nezumi Armor / Yobanjin Armor and the Carving Knife have
  no purchase stats in WotW (outfit-only); their rarity/price in the data
  are upstream inventions, as are the Shinjo Horsebow's (its profile
  appears only in the p. 48 pregen).
- Minor special-access flags upstream adds where the book prints none
  (Laughing Mountain R5 Kihō, Woolen Hooves R4 Rituals, al-Zawira R5 Void
  Shūji, Utaku R4/R5 techniques, Ujik R4 Pillar of Calm, Dragonfly R1 By
  the Light of the Lord Moon): all are harmless or required for the row
  to be learnable at all; left as-is.

## 33. Jitte wrong damage/deadliness in `weapons.json` (patched here)

Upstream gives the Core jitte damage 2 / deadliness 4; the book (Core
p. 231, Table 5-1) prints **DMG 3 / DLS 2**. Neither the v1.0 (11/2018)
nor the final v3.0 (8/12/2020) FFG errata touches the jitte, so this is
a data-entry error, not an errata artifact. Guarded by the "Jitte is a
damage 3, deadliness 2 weapon" test.

## 34. Kama wrong quality in `weapons.json` (patched here)

Upstream gives the Core kama the **Ceremonial** quality; the book (Core
p. 237, Table 5-2) prints **Concealable**. No FFG errata changes the
kama. Guarded by the "Kama is Concealable, not Ceremonial" test.

## 35. Core Table 5-1 rows that final errata later changed (no change)

Noted while writing the Core gear descriptions: FFG's final errata
(v3.0, 8/12/2020) raises the **Dao's deadliness to 6** and grants the
**Jian's 2-hand grip Razor-Edged** in addition to +1 DLS. Upstream (and
our data) matches the printed book instead, consistent with upstream's
general book-not-errata stance. Left as-is; the descriptions mention the
errata values in passing.

**Superseded by #81** (2026-07-19): the user adopted the official
errata, so both rows now carry the errata values.

## 36. "Ikomo Bard School" name error in `schools.json` (patched here)

Upstream names the Lion courtier school **Ikomo** Bard School; the
family is Ikoma and the book (Core p. 71) prints "Ikoma Bard School"
(the string "Ikomo" appears nowhere in the book). Guarded by the "Ikoma
Bard School matches the book name" test.

## 37. "Hands of Tides" name error in `techniques.json` and curricula (patched here)

Upstream drops the article from the rank-3 Water invocation: the
technique block (Core p. 208) and the book's index both print **"Hands
of the Tides"**, as do the Kitsu Medium and Iuchi Meishōdō Master
curriculum tables that grant it. Renamed in techniques.json, five
schools.json curricula, one titles.json advancement, and the
description files. Guarded by the "Hands of the Tides matches the book
name" test.

## 38. "The Body is an Anvil" capitalization in `techniques.json` (patched here)

The Earth kihō's block (Core p. 186) and the index print **"The Body Is
an Anvil"** (capital "Is"); upstream lowercases it. Renamed in
techniques.json, the one schools.json curriculum listing it, and the
description files. Guarded by the "The Body Is an Anvil matches the
book name" test.

## 39. Skulduggery skill rows entered as the "Skulk" technique in `schools.json` (patched here)

Two curriculum rows misread the **Skulduggery** skill as the **Skulk**
ninjutsu (Core p. 226): Kuni Purifier rank 1 (Core p. 60 prints
"Skulduggery  Skill") and Shinjo Outrider rank 4 (Core p. 85, same).
Neither school could otherwise learn ninjutsu, and both lost a
curriculum skill. The legitimate special-access Skulk rows in other
schools (Hiruma, Bayushi, Shosuro, Soshi, Yogo, …) are unchanged.
Guarded by the "Kuni Purifier and Shinjo Outrider teach Skulduggery,
not Skulk" test.

## 40. Kaiu Engineer rank 1 missing Smithing in `schools.json` (patched here)

The book (Core p. 59) lists Martial Arts [Ranged], **Smithing**, and
Tactics as the rank-1 skills; upstream omits Smithing (of all things,
for the engineer school). Guarded by the "Kaiu Engineer rank 1 includes
Smithing" test.

## 41. Matsu Berserker rank 3 wrong skill in `schools.json` (patched here)

Upstream repeats **Command** at rank 3; the book (Core p. 73) prints
**Composition** there (Command is a rank-4 row, which the data already
has). Guarded by the "Matsu Berserker rank 3 includes Composition"
test.

## 42. Asako Loremaster rank 4 wrong technique in `schools.json` (patched here)

Upstream lists **Cleansing Rite** (the ritual, Core p. 212) at rank 4;
the book (Core p. 74) prints **Cleansing Spirit** (the Earth kihō, Core
p. 182) — which also explains the special-access mark, since the
Loremasters cannot otherwise learn kihō. Guarded by the "Asako
Loremaster rank 4 grants Cleansing Spirit" test.

## 43. Worldly Rōnin rank 1 missing Fitness in `schools.json` (patched here)

The book (Core p. 87) lists **Fitness**, Martial Arts [Choose One], and
Performance as the rank-1 skills; upstream omits Fitness. (The data's
expansion of "Martial Arts [Choose One]" into all three Martial Arts
rows is equivalent and kept.) Guarded by the "Worldly Rōnin rank 1
includes Fitness" test.

## 44. Yasuki and Iuchi starting outfits begin with a second Traveling Pack in `schools.json` (patched here)

Both schools' first outfit entry is "Traveling Pack" — duplicating the
pack both books grant at the end of the list — where the books (Core
p. 61 and p. 83) open with **traveling clothes**. The characters ended
up with two packs and no clothes. Guarded by the "Yasuki and Iuchi
outfits start with traveling clothes" test.

## 45. Paragon of Righteousness wrong types in `advantages_disadvantages.json` (patched here)

Upstream types it Mental, Spiritual; the book (Core p. 108) types every
Paragon-of-a-Bushidō-Tenet distinction **Mental, Virtue** (the other
six Paragon rows in the data already say so). Guarded by the "Paragon
of Righteousness is a Virtue" test.

## 46. Incurable Illness stray type qualifier in `advantages_disadvantages.json` (patched here)

Upstream types it "Physical (Appearance)" — a qualifier copy-pasted
from Gaijin Name, Culture, or Appearance; the book (Core p. 123) types
it plain **Physical**. Guarded by the "Incurable Illness is typed
Physical" test.

## 47. "Gaijin Name, Culture or Appearance" missing comma in `advantages_disadvantages.json` (patched here)

The book (Core p. 121) prints the adversity with the serial comma:
**"Gaijin Name, Culture, or Appearance"**. Renamed here and in the
description files. Guarded by the "Gaijin Name, Culture, or Appearance
matches the book name" test.

## 48. Core rulebook quirks verified against the book (no change)

Recorded so nobody "fixes" these later. Everything below was checked
against the Core rulebook PDF during the 2026-07 core data audit, which
covered all 173 core techniques (names, ranks, restrictions, pages),
all 31 school profiles and curricula, the 128 advantages/disadvantages,
Tables 5-1/5-2/5-3 and the personal-effects costs, the Table 2-1
heritage table (rows, modifiers, and every sub-table's die ranges), the
Emerald Magistrate title, and every clan/family stat block — all clean
except the entries above.

- Book-side typos where the data correctly uses the real name: the Moto
  Conqueror rank-1 table (p. 84) prints "Stir the Embers" (the shūji's
  block on p. 219 and every other curriculum print "Stirring the
  Embers"), the Bayushi Manipulator rank-1 table (p. 78) prints "The
  Weight of Duty" (the block on p. 217 has no article), and the Emerald
  Magistrate table (p. 305) and Kuni rank 3 (p. 60) print "Open Hand
  Style" without the hyphen the block (p. 187) and the Worldly Rōnin
  table use.
- "+1 any two different rings" (Isawa Elementalist, Worldly Rōnin) is
  modeled as `["any", "any"]` — correct, two increases.
- The Asako Loremaster outfit's "ceremonial robes" is mapped to the
  Ceremonial Clothes armor entry; "any one musical instrument" (Ikoma)
  is modeled as a common/fine instrument choice; Hiruma and Kakita get
  their quiver unconditionally although the book bundles it with the
  yumi option — all harmless modeling choices.
- Inconspicuous Garb (Soshi outfit, p. 80), the Attendant, mounts, the
  journal, glass vials, and the arrow types have no purchase stats in
  the book; their prices/rarities in the data are upstream inventions,
  consistent with the WotW outfit-only items in #32.

## 49. Utaku Stablemaster rank 1 missing the Kata group in `schools.json` (patched here)

The book (CR p. 88) lists "Rank 1 Kata" as a technique-group row in the
rank-1 curriculum, alongside the two special-access rows the data
already has (Call Upon the Wind, Blessing of Fertile Fields); upstream
omits the group. Guarded by the "Utaku Stablemaster rank 1 includes the
Kata group" test.

## 50. Shosuro Shadowweaver outfit quantities in `schools.json` (patched here)

The book (CR p. 87) grants **six shuriken** and **three vials of
poison**; upstream grants one of each (compare the Core Yogo
Wardmaster, whose three shuriken upstream models as three entries).
Guarded by the "Shosuro Shadowweaver outfit has six shuriken and three
vials" test.

## 51. Assorted Celestial Realms page references (patched here)

The book opens the new-schools chapter with Agasha Alchemist (**p. 80**)
and Asahina Envoy (**p. 81**); upstream numbered them 88/89 as if they
were appended after Utaku (the other seven schools' pages are correct).
Religious Study sits on **p. 91**, not 90. Guarded by the "audited CR
page references match the book" test.

## 52. Celestial Realms quirks verified against the book (no change)

Recorded during the 2026-07 CR audit, which covered all 34 CR
techniques (the 16 inversions verified by page and
alphabetical-by-rank order, since their blocks print no rank line),
all 9 school profiles and curricula, the 5 titles, 16
advantages/disadvantages, the 7-row heritage table with every
sub-table die range, Table 2-2 weapons (with grips), both armors, all
item costs, and the Centipede/Moshi stat blocks. All clean except the
entries above.

- The Whip's quality is printed "**Ensnaring**, Mundane" (CR p. 98,
  Table 2-2) — no such weapon quality exists in the system (Ensnaring
  is a terrain quality); the data's **Snaring** is the evident intent.
- The book labels the "Rank 1-4 Rituals" (Utaku) and "Rank 1-4 Ranged
  Combat Kata" (Agasha) curriculum rows "Technique" instead of "Tech.
  Grp."; the data correctly models them as groups.
- Moon Cultist's "Disadvantage: Dark Secret" grant (CR p. 140) is not
  representable in the titles schema (titles carry no
  advantage/disadvantage field, matching upstream Qt); instead the app
  hardcodes it, like the Qt original: addTitleFlow adds Dark Secret to
  the character on taking the title (rules_constants.dart
  titleMoonCultistGrant, alongside The Damned → Ferocity).
- Dream Painter (rank-3 Air invocation) carries an extra harmless
  special-access flag in the Shosuro Shadowweaver rank-3 row; the book
  prints no "=" since the school already has Invocations — same class
  as #32/#48.
- "Elemental Deficiency [Ring]" uses brackets where the book prints
  "(Ring)"; the parenthesis in the book header doubles as the ring
  annotation, and the bracket suffix is the data's established
  disambiguation convention.
- Agasha Alchemist outfit simplifications: the book's "pouch of darts"
  has no item entry (ammunition is covered by the quiver convention),
  "one omamori (your choice)" is modeled as the generic Omamori, and
  the "pouch of 5 blessed glass vials" maps to Set of glass vials.
- The Priceless artifacts (Horagai of Sacred Rains, Daikoku's Mallet,
  Golden Obi) carry no meaningful price in the data, and the CR
  outfit-only items (Drafting Paper, Fine Set of Chisels, Pouch of
  Incense, Religious Texts, Bag of Horse Treats) reference their school
  pages with no purchase stats — same class as #32/#48.

## 53. Assorted Path of Waves page references (patched here)

Landslide Strike's technique block is on **p. 89** (upstream transposed
it to 98), Balancing Salve is on **p. 96** (not 95), and Many Mouths is
on **p. 72** (not 71). Guarded by the "audited PoW page references
match the book" test.

## 54. The Wandering Blade outfit missing its trinket in `schools.json` (patched here)

The book (PoW p. 48) ends the outfit list with "and one trinket (see
page 219)" — as every PoW school outfit does — but upstream drops it
for this school alone. Guarded by the "Wandering Blade outfit includes
a trinket" test.

## 55. Urumi wrong range in `weapons.json` (patched here)

Upstream gives the urumi range 1-3; the book (PoW p. 113, Table 3-1)
prints **1-2**. Guarded by the "Urumi is a range 1-2 weapon" test.

## 56. Military upbringing grants both rings in `upbringings.json` (patched here)

Upstream's ring choice set has size 2, granting **both** +1 Earth and
+1 Fire; the book (PoW p. 45) reads "+1 Earth or +1 Fire", one choice
like every other upbringing. Guarded by the "Military upbringing grants
one ring choice" test.

## 57. Tradesperson upbringing missing from `upbringings.json` (patched here)

The book lists thirteen upbringings; upstream ships twelve, omitting
the last one, **Tradesperson** (PoW p. 46: +1 Air or +1 Water,
+1 Commerce, +1 Aesthetics, status -6 [minimum 0], starting wealth
2 koku). Added here. Guarded by the "Tradesperson upbringing exists and
matches the book" test.

## 58. Path of Waves quirks verified against the book (no change)

Recorded during the 2026-07 PoW audit, which covered all 53 techniques
(including the Summoning Mantra template), 12 school profiles and
curricula, 4 titles, 20 advantages/disadvantages, Table 3-1 weapons
with grips, all personal-effect costs, the 10 regions, 13 upbringings,
and the 5 PoW bonds. All clean except the entries above.

- Book-side curriculum-table typos where the data correctly uses the
  block name: "Void's Embrace Style" (Wandering Blade rank 4; the block
  on p. 105 prints "Void Embrace Style"), "Ruse of Moon's Reflection"
  (Treasure Hunter and School of Leaves rank 4; block and index print
  "Ruse of the Moon's Reflection"), "Iron Shield Style" (Qamarist
  Shield Bearer rank 2; the block prints "Iron Shell Style"), "Breath
  of the Wind Style" (Qamarist Alchemist rank 3; the Core block has no
  "the"), "Way of the Willlow" (Mystic of the Mountain rank 2, triple
  l), "Bend the Storm" (Mystic rank 5 — same recurring typo as in
  WotW), and "Summon(ing) Mantra: [One Implement]" table wordings for
  the technique whose block is "Summoning Mantra: [Implement Name]".
- Book-side special-access omissions where the data correctly (and
  necessarily) sets the flag: Voice of the Wilds rank 5 lists
  Ever-Changing Waves (rank-5 Water invocation, Invocations not
  available) with no "=", and Ivory Kingdoms Sage rank 1 lists Bellow
  of Resolve (Earth shūji, Shūji not available) with no "=". Without
  special access those rows would be unlearnable — the inverse of the
  WotW Naga Seer bug (#26), fixed upstream this time.
- Ghostlands Warrior and Astradhari status awards are "+0 (+10/+25 in
  the Ivory Kingdoms)"; the conditional bonus is not representable in
  the social-award schema and is modeled as base +0.
- The Alchemy Kit's "Cost for components: 10 koku. Rarity: 1-9" is
  modeled as [common] r1 / [rare] r9 entries, both 10 koku; Travel
  Rations' "1-3 bu" as [cheap] 1 bu / [expensive] 3 bu; both fine.
- PoW outfit-only items (scrying tools, holy books, half-finished art,
  etc.) have no purchase stats — same class as #32/#48/#52.

## 59. Asako Inquisitor starting skills missing Meditation in `schools.json` (patched here)

The book (SL p. 88) lists six starting skills to choose three from
(Courtesy, Martial Arts [Melee], Martial Arts [Unarmed], **Meditation**,
Performance, Theology); upstream offers only five, dropping Meditation.
Guarded by the "Asako Inquisitor starting skills include Meditation"
test.

## 60. Harvester title Skulk row not special access in `titles.json` (patched here)

The book (SL p. 128) marks "= Skulk" in the Harvester track; upstream
sets special_access false. Since Skulk is a ninjutsu no Crab school can
otherwise learn, the row was unlearnable without the flag — same class
as the WotW Naga Seer capstone (#26). Guarded by the "Harvester's Skulk
is special access" test.

## 61. SL ritual role restrictions dropped in `techniques.json` (patched here)

The blocks (SL p. 114) print **Craft Shikigami (Shugenja)** and
**Blessing of Steel (Artisan)**; upstream stores no restriction for
either, although it stores the parenthetical restriction everywhere
else (clans, regions, Moon Cultist, Kolat…). The field is display-only
in both apps. Guarded by the "SL ritual role restrictions match the
book" test.

## 62. Hasegawa's Denial ignores its rank prerequisite in `techniques.json` (patched here)

The signature scroll's prerequisites (SL p. 108) are "Crab Clan
shugenja, **school rank 3**"; upstream models it rank 1 like the other
two scrolls (whose prerequisites have no rank component). Rank is the
one prerequisite the schema can express, so our copy sets rank 3.
Guarded by the "Hasegawa's Denial requires school rank 3" test.

## 63. Shadowlands quirks verified against the book (no change)

Recorded during the 2026-07 SL audit, which covered all 18 techniques
(signature scrolls, new rituals, and the 12 mahō), 8 school profiles
and curricula, 4 titles, 14 advantages/disadvantages, the 6-row
heritage table with sub-table die ranges, Table 2-1 weapons (including
the siege weapons and Prepare (2)), Table 2-2 armor, and all item
costs. All clean except the entries above.

- "The Blood Price" (SL pp. 115-116) is a mahō *rules section* (the
  blood-sacrifice mechanic), not a technique with an activation block;
  upstream lists it as a learnable rank-1 mahō entry (3 XP). Unlike
  "Incite True Nature" (#13), nothing in any curriculum or title
  references it, so we **removed the phantom entry** from
  techniques.json and both description files rather than keep it
  selectable. (Upstream fix: delete the row from techniques.json.)
  Guarded by the "The Blood Price phantom is not a learnable technique"
  test. A character who had already "learned" it renders as a custom
  technique and can be removed by hand.
- The Toritaka Phantom Hunter rank-5 table prints "= Flowing Water
  Cut", a technique that exists nowhere; upstream reads it as the Core
  kata **Flowing Water Strike** with special access (correct, since the
  school lacks Kata) — a reasonable resolution, left as-is.
- Book-side table wordings the data correctly normalizes: Toritaka's
  starting "By the Light of Lord Moon" (block has "the Lord Moon"),
  Mirumoto Taoist Blade rank 4 "Martial Ats [Unarmed]", and Harvester's
  "= Rank 1-2 Rituals  Technique" row mislabeled Technique.
- Kakita Swordsmith outfit maps the book's "smithing hammer" to the
  Smithy's Kit and its "personally crafted katana with Kakita pattern"
  to the invented Kakita Katana item (rarity 11, outfit-only) — same
  invented-stats class as #32/#48/#52/#58.
- Blood and Mortar's "your glory rank is treated as 1 higher while on
  the Wall" rider is narrative-conditional and not representable.
- Signature scrolls' clan/title prerequisites (Witch Hunter, Crab Clan,
  shugenja) are not representable in the technique schema; only
  Hasegawa's rank prerequisite could be captured (#62).

## 64. Esteemed Negotiator Earth Shūji capped at rank 1 in `titles.json` (patched here)

The book's advancement table (CoS p. 129) prints "= Rank 1–3 Earth
Shūji"; upstream stores the row with rank 1, and the engine treats a
title advancement's rank as the group's *maximum* rank, so only rank-1
Earth shūji were purchasable. Our copy sets rank 3 (matching how
Kenshinzen's Rank 1–5 groups and Kyuden Asako Shieldbearer's Rank 1–3
Kata are already stored). Guarded by the "Esteemed Negotiator Earth
Shūji group spans ranks 1-3" test.

## 65. Covert Agent and Dreaded Enforcer immediate effects not applied (patched here, app-side)

Both CoS titles list a disadvantage under **Immediate Effects**: Covert
Agent grants Dark Secret (p. 129) and Dreaded Enforcer grants Whispers
of Cruelty (p. 129). The original app (and ours, until now) only
special-cased The Damned → Ferocity and Moon Cultist → Dark Secret.
The special cases are now a `titleGrants` map in rules_constants.dart
covering all four titles, and the grant skips a disadvantage the
character already has. Guarded by the "title disadvantage grants
resolve to real titles and entries" test.

## 66. Grip "quality" effects silently dropped by the item builder (patched here, app-side)

Weapons whose alternate grip adds a quality (Kusarifundo 2-hand:
Snaring, CoS p. 111; Flyssa 2-hand and Sake Bottle & Cups thrown:
Razor-edged, PoW) never showed that quality, because Item.fromWeapon
only applied damage/deadliness/range grip effects. The builder now
appends string-valued `quality` effects to the item's quality list.
The two PoW grip values also spelled the quality "Razor-Edged", not
matching the canonical "Razor-edged" used by qualities.json and the
other 20 weapons — normalized. Guarded by the "grip quality effects
name real qualities and reach the built item" test.

## 67. Three CoS items misnamed in `personal_effects.json` (patched here)

Against the entries on CoS pp. 106-108: "Perfomers' Boat" is a typo
for **Performers' Boat**; "Portable Ladder" is actually **Rope Ladder**
in the book (the invented name echoes the preceding Portable Boat);
and "Mari" drops the parenthetical the book and its sibling entries
carry, now **Mari (Ball)**. Renamed in personal_effects.json and both
description files; nothing else referenced the old names. Guarded by
the "CoS items carry their printed names" test.

## 68. CoS cosmetic text fixes (patched here)

- Ikoma Shadow School's mastery ability is printed "Victory **Is** the
  Greatest Honor" (CoS p. 92); upstream lowercases "is". Renamed in
  schools.json and both description files. Guarded by the "Ikoma
  Shadow mastery ability matches book capitalization" test.
- The five CoS bond abilities are printed in title case ("Strong Roots
  Grow Deep", "Just Like Old Times", "With You, the Storm Subsides",
  "I Will Surpass You!", "They Were Responsible!", pp. 136-138);
  upstream sentence-cases them. Guarded by the "CoS bond abilities use
  the printed title case" test.
- samurai_heritage.json instruction typos: "Rolla ten-sided die",
  "Benten's Curse (air)", and "Fire or Air Ring bi 1" (user-visible
  strings; book has "Roll a", "(Air)", "by 1").

## 69. Courts of Stone quirks verified against the book (no change)

Recorded during the 2026-07 CoS audit, which covered all 24 techniques,
10 school profiles and curricula, 9 titles, 16 advantages/
disadvantages, the Deer/Shika clan blocks, the 6-row heritage table
with sub-table die ranges, Table 2-2 weapons, Table 2-3 armor, the 25
priced items (pp. 105-109), and the 5 bonds. All clean except the
entries above.

- The technique block header prints "Beware **The** Smallest Mouse"
  (p. 118) but all three curriculum tables that reference it print
  lowercase "the"; data keeps the standard lowercase form.
- The Dreaded Enforcer advancement table header prints "Dread
  Enforcer" and lists "**The** Stillness of Death"; the prose heading
  (p. 129) and the technique block (p. 123, "Stillness of Death Rank
  5") disagree, and blocks win — data correct on both counts.
- The Covert Agent table prints "What's Yours **is** Mine"; the block
  prints "Is" — data follows the block.
- Esteemed Negotiator's "Glory Award: +10 (to a **minimum** of 65)"
  (p. 129) is a book typo for maximum; data stores a max constraint
  like every other positive award.
- Castellan's ability is printed "Every Stone Has **its** Place"
  (p. 128); data keeps standard title case ("Its"), matching the
  Triumph **over/Over** the Lion heritage row treatment.
- Togashi Chronicler's rank-3 row prints "**Mediation** Skill"
  (p. 97) — no such skill exists; data reads Meditation.
- Mercenary Ninja Training's outfit "3 shuriken or blowgun" (p. 93)
  is an or-choice with a quantity, which the outfit schema can't
  express; data offers 1 shuriken or 1 blowgun (upstream parity).
- "Overconfidence in [Feature] (Various)" (p. 101) is one book entry
  with a Pick One list; data's five expanded entries match its
  ring/type mapping exactly.
- "Support of the Kakita Dueling Academy" has no distinction block
  anywhere — it exists only as a heritage-row grant (p. 104); data
  mirrors Core's "Support of [One Group]" (Water, Interpersonal),
  which is the right template.
- Heritage row 1's "1-3: Martial Arts [Choose One]" is expanded by
  data into sub-rolls 1/2/3 for Melee/Ranged/Unarmed (random rather
  than chosen — upstream parity).
- The wizard already handles the row-10 "Anxiety and other" type and
  its "Air/Fire ring exchange" outcome (wizard_state.dart) — no change
  needed.

## 70. Isawa Tensai variants cite the wrong page in `schools.json` (patched here)

All four Isawa Tensai School entries (Fire/Water/Air/Earth) referenced
FoV p. 75, which is the Hida Battle Leader School; the Tensai profile
and curriculum are on **p. 79**. Guarded by the "Isawa Tensai variants
reference their real page" test.

## 71. Beseech Doji's Wisdom modeled as rank 4 in `techniques.json` (patched here)

The block (FoV p. 96) prints "Beseech Doji's Wisdom  Rank 2", and the
Ide Messenger rank-2 curriculum lists it as an unmarked (in-curriculum)
row; upstream stores rank 4, which would also have made that row
unlearnable until school rank 4. Our copy sets rank 2. Guarded by the
"Beseech Doji's Wisdom is rank 2" test.

## 72. Yogo Penitent Order outfit grants one shuriken instead of three (patched here)

The book (FoV p. 81) lists "3 shuriken (throwing stars)" in the starting
outfit; upstream grants a single Shuriken set. Duplicated to three sets,
following the Shosuro Shadowweaver precedent (#49). Guarded by the
"Yogo Penitent outfit grants three shuriken" test.

## 73. FoV small reference/stat corrections (patched here)

- Beseech Shinjo's Empathy cited p. 98; the block is on **p. 97**.
  Guarded by the "Beseech Shinjo's Empathy cites page 97" test.
- Animal Helm had rarity 9; the entry (FoV p. 90) prints **Rarity: 5**
  (cost 1 koku matches). Guarded by the "Animal Helm rarity matches the
  book" test.
- samurai_heritage.json row 9 (Mighty Conqueror) instruction typo
  "rarity 6 or lowe" → "lower" (user-visible string).

## 74. Fields of Victory quirks verified against the book (no change)

Recorded during the 2026-07 FoV audit, which covered all 33 techniques,
13 school profiles and curricula (including the four-variant Isawa
Tensai encoding), 14 titles, 11 advantages/disadvantages, the 10-row
heritage table with sub-table die ranges, Table 2-2 weapons, the item
entries on pp. 90-91, and the nine item patterns (pp. 93-94). All clean
except the entries above. See also the #13 in-situ recheck note
(Incite True Nature confirmed as a book-side phantom).

- The Daidoji Harrier rank-3 table prints "= Imbue Outburst"; no such
  technique exists — the block (p. 96), the Akodo Soldier table, and
  the Master Saboteur title all say **Imbue Thunder**. Data follows
  the block.
- The War College Graduate table prints "Beseech Akodo's Judgement";
  the block (p. 95) spells **Judgment**. Data follows the block.
- Sumai Master's "Status Award: +10 (to a **minimum** of 35)" is a book
  typo for maximum (same class as CoS Esteemed Negotiator, #69); data
  stores a max constraint.
- General and War College Graduate group rows are mislabeled
  "Technique" instead of "Tech. Grp." in the book; data uses
  technique_group with the printed rank bounds.
- Isawa Tensai's printed "Rings: +2 any one ring" is modeled as four
  fixed-element variants (+2 to the inspired element). The book text
  technically allows any ring, but the four-variant encoding exists to
  model the inspired element and is upstream parity.
- The Beseech techniques are **rituals** (the book's p. 95 section);
  upstream shelves them under element-named subcategories of Rituals
  ("Void", "Fire"…) while Beseech Doji's Wisdom sits in the unnamed
  subcategory — harmless, since group expansion matches the Rituals
  category, and Doji's Wisdom genuinely has no fixed ring (its block
  offers opportunities in all four elements).
- Sumai Garb has no stat block anywhere in FoV (it appears only in the
  Ichirō Grappler outfit); the armor entry (rarity 2, 1 koku, no
  resistance) is an upstream invention so the outfit resolves — same
  class as SL's Smithy's Kit.
- Book-side outfit wordings the data normalizes: "small drum" →
  Musical Instrument (common) (Ichirō Grappler), "smithing hammer" →
  Smithy's Kit (Ichirō Ironsmith), "1-2 bonded animals" → choice of
  Bonded Animal / Two Bonded Animals (Matsu Beastmaster).
- Agasha Ascetic's starting ritual "Commune with Spirits" is the book
  abbreviating Core's **Commune with the Spirits**; data uses the
  canonical name.
- Blasting Powder's printed qualities "Ceremonial, Forbidden to
  non-shugenja" include a phrase that is not a real item quality; data
  stores it verbatim as display text.
- FoV heritage row 10 grants "Support of [One Group]" (Seppun, Otomo,
  Miya, or Imperial Legions); data expands this into four selectable
  Water/Interpersonal distinctions mirroring Core's template — no
  blocks exist for them in any book.

## 75. Miya Cartographer rank 5 lists a phantom "Artisan's Appraisal" in `schools.json` (patched here)

The book's rank-5 row (EE p. 232) is "**Artisan Skills  Skl. Grp.**";
upstream transcribed it as "Artisan's Appraisal" (echoing the school's
starting shūji) with type skill_group. Our #1 pass "fixed" that row's
type to technique — which made the wrong name resolve; the 2026-07 EE
audit against the page shows the *name* was the error. The row is now
`Artisan skills` / `skill_group`, superseding the #1 table entry for
this school. Guarded by the "Miya Cartographer rank 5 has the Artisan
skills group" test.

## 76. `allowable_rank` dict form dropped by the Dart model (patched here, app-side)

All 84 `allowable_rank` values in schools.json use the object form
(`{"min": 1, "max": 2}`), but `CurriculumEntry.fromJson` only parsed
the `"min-max"` string form, so every bound was silently unset and the
engine fell back to the row's curriculum rank. Rows whose printed
bound is wider than their rank — e.g. the Isawa Tensai "Rank 1–2
Inspired Element Invocations" at rank 1, or any "Rank 1–5" group on a
rank-4 row — were clamped too low. Found during the EE audit; a
port-side bug, not upstream data. Guarded by the "allowable_rank dict
form parses into curriculum bounds" test.

## 77. Emerald Empire quirks verified against the book (no change)

Recorded during the 2026-07 EE audit, which covered both techniques,
all 9 school profiles and curricula (pp. 232-240), 9 titles
(pp. 249-253), 26 advantages/disadvantages, the Imperial Families clan
block and Miya/Otomo/Seppun family blocks (pp. 228-231), and the two
outfit items. All clean except the entries above.

- EE positive status awards genuinely use floor wording ("+10 (to a
  minimum of 40)"), unlike CoS/FoV's typos — data's min constraints
  are correct here, and Monastic Acolyte's "Your status becomes 25"
  maps to the equals constraint.
- Shinseist Monk rank 5's "[Choose one skill group]" row is expanded
  by data into all five skill-group rows (the schema cannot express a
  choose-one group; any group then counts as in-curriculum) — upstream
  parity.
- Book outfit wordings the data normalizes: "personal chop" → Personal
  Seal or Chop; Miya Herald's "yumi and quiver of arrows or tessen"
  loses the quiver-follows-yumi coupling (schema limitation);
  Kitsune Impersonator's "take the starting outfit of any one other
  school" is the "Kitsune Starting Outfit" wizard directive.
- "Assortment of Maps in Scroll Cases" and "Satchel of Imperial
  Proclamations" are outfit-only inventions with no price entries
  (same class as SL's Smithy's Kit).

## 78. Mantis DLC school errors in `schools.json` (patched here)

Against the DLC (mantis_clan_dlc2.pdf, printed page = PDF index + 1):

- Storm Fleet Sailor's starting shūji is "**choose one**: All in Jest,
  Stirring the Embers" (p. 5); upstream grants both as separate sets
  (three starting techniques instead of two). Merged into one
  choose-one set. Guarded by the "Storm Fleet Sailor shūji is a
  choose-one set" test.
- Storm Fleet Sailor's starting outfit drops the book's closing item,
  "fishing rod and line" (p. 5) — the item exists in
  personal_effects.json but was never granted. Appended. Guarded by
  the "Storm Fleet Sailor outfit includes the fishing rod" test.
- Storm Fleet Tide Seer's rank-2 row is "**Theology**  Skill" (p. 6);
  upstream transcribed it as "Tea Ceremony", and our #1 pass re-typed
  that to technique — the *name* was the error, same class as #75.
  The row is now Theology / skill, superseding the #1 table entry for
  this school. Guarded by the "Storm Fleet Tide Seer rank 2 studies
  Theology" test.

## 79. Eku missing two qualities in `weapons.json` (patched here)

Table 1-1 (Mantis p. 8) lists the Eku's qualities as "Cumbersome,
Durable, Mundane"; upstream stores only Cumbersome. Guarded by the
"Eku carries its printed qualities" test.

## 80. Mantis DLC quirks verified against the book (no change)

Recorded during the 2026-07 Mantis audit, which covered the clan and
Families of the Fleet block (p. 4), both Storm Fleet schools (pp. 5-6,
profiles + curricula), Osano-wo's Boast, the four advantages/
disadvantages (p. 7), Table 1-1 weapons, Table 1-2 armor, and the item
entries (p. 9). All clean except the entries above.

- The DLC prints its own **Astrolabe** (p. 9: 30 koku, rarity 10), but
  the data's single Astrolabe entry is CotFW's (1 koku, rarity 8) and
  item names must be unique. The newer book's version wins; the Mantis
  variant is dropped.
- The Tide Seer rank-2 table prints "= Hand of the Tides" (singular)
  and "Call upon the Wind" (lowercase); data follows the Core blocks
  ("Hands of the Tides", "Call Upon the Wind").
- "Rope (twenty feet)" (2 koku) and "Playing Cards" (25 zeni) appear
  only in the Sailor's outfit with no printed prices — the prices are
  upstream inventions so the items are purchasable.
- The Tide Seer's "divination set (cards, shells, or dice)" outfit
  line maps to the existing Divination Kit item.
- Small-caps extraction renders headers like "Blood of Osano-Wo" and
  "KnotWork"; data's "Blood of Osano-wo" / "Knotwork" match the
  running text.

## 81. Official FFG errata (v3.0, 8/12/2020) applied (patched here)

Policy change, superseding the book-not-errata stance recorded in #35:
the user added `docs/errata__faq_v30_8_12_2020_hq.pdf` and asked for the
errata to be applied. Every item in the document was checked against our
data, descriptions, and rules code. Guarded by the "FFG errata v3.0"
test group in `test/game_data_validation_test.dart`.

Changed in this pass:

- `weapons.json` — Dao deadliness 5 → **6**; Jian 2-hand grip gains
  **Razor-edged** (Core errata, Table 5-1). Chair, Lute, Sake Bottle &
  Cups, and Scroll Case switch skill Melee → **Unarmed**; Umbrella's
  stab grip becomes **2-hand (stab)** (PoW errata, Table 3-1; the
  Umbrella edit also normalizes upstream's space-less "2-hand(bludgeon)"
  grip name). i18n overlays renamed the two grip keys the same commit.
- `schools.json` — Utaku Battle Maiden rank 1: Striking as Air →
  **Courtier's Resolve** (the last of the six "redundant entry"
  curriculum swaps; the other five were already in upstream data). Moto
  Avenger starting outfit gains **Unicorn Warhorse** (SL errata). Qamarist
  Shield Bearer: techniques available "Earth Shūji" → **Shūji**, and
  the outfit gains a **Scimitar** (PoW errata).
- `titles.json` — Emerald Magistrate status award constraint `max` →
  `min` 40 ("+15 (to a minimum of 40)").
- Descriptions (gitignored `docs/*_descriptions.json`, regenerated
  union) — Dao/Jian now state the errata stats as current; Umbrella stab
  is two-handed; Summoning Mantra is TN **4**; Commune with Evil's
  blessing lasts until the end of the **next** scene and extends by
  **scenes**, not rounds; Spiritual Shackles is an Attack and **Scheme**
  action.

Already errata-correct before this pass (no change needed): the other
five curriculum swaps (Kakita Duelist ×2 incl. "Crossing Blade", Asako
Loremaster, Shiba Guardian, Kaito Shrine Keeper, Akodo Commander);
Zanbatō DMG 6/DLS 7; Lady Shinjo's Speed already a shūji; Voice of the
Wilds' starting rituals; Qamarist rank-2 "Iron Shell Style"; the Manifest
Fire Kami NPC sample (Earth 2/Fire 6); the app's stance strings
("Scheme action"); and the descriptions of Iaijutsu Cut: Rising Blade,
Wisdom of the Ages, Vendor of Strange Wares, Voice of Authority,
Slippery Maneuvers, and Fiend's Retreat, which were written from the
errata'd text originally.

Out of scope / not modeled: the p. 26 tiebreaker, p. 296 example,
p. 230 improvised-weapon margin note, Wait-action and Table 8-1
opportunity wording (rules prose the app doesn't carry); the Core p. 306
Peasant Family NPC table (the NPC quick build abstracts family tables);
PoW NPC profiles Reo/Rhinoceros/Furiribi (not bundled); the
optional-rule sections (incl. the Treasure Hunter alternate ability,
which is only offered for Risky Checks campaigns) and the generic FAQ
rulings (simultaneous effects, advantage-inversion Void refunds, NPC
Void points, Mahō Taint scaling, Kisshōten lore, and the two curriculum
FAQ answers — multiple purchases of one entry all count, and = access
lapsing when a rank completes — both of which the engine already
implements).

FAQ rulings that anchor to a specific entry, however, were folded into
that entry's description as a trailing "(FAQ: …)" note (second pass,
same day): both Iaijutsu Cut techniques (the weapon needs a Razor-Edged
*one-handed* grip — nodachi and jian ineligible); Crimson Leaves Strike
and Coiling Serpent Style (can't disarm/restrain unarmed or body-part
weapon profiles); Matsu's Fury (triggers while already Enraged);
Spiritual Artisan (the FAQ's summon/augment/awaken scope); Thunderclap
Strike (highest-TN-once ruling, the FAQ's own example); and Fiend's
Retreat + Laughing Fox Style (declare after dice are kept, before
symbols resolve). The p. 173
prerequisite clarification (group listings don't waive clan/role
restrictions) is recorded here as a table ruling: like Qt, the app's
purchase list never enforced `restriction` fields, and name-called
techniques waive prerequisites anyway, so behavior is unchanged.

## 82. Badger family "Foreheshu" and the `"Legacies of War"` book code in `clans.json` (patched here)

Against Legacies of War (ESL5R15EN-DLC_Legacies-of-War.pdf, printed page =
PDF index + 1), p. 16, "Additional Badger Clan Player Character Options":

- The family is spelled **Fureheshu** everywhere the book names it (the
  stat block header, the sidebar title, and the founder "Ichirō
  Fureheshu"); upstream's `Foreheshu` is a mistranscription of the same
  class as #75 and #78. Renamed; the stat line (+1 Earth or Water; Labor,
  Theology; Glory 30; 4 koku) already matched. Saved characters with the
  old family name resolve to the new one on load (`familyRenames`), and
  the i18n overlays and rekey maps carry the rename. Guarded by the
  "Badger families spell Fureheshu" test.
- Upstream stores this one reference as the full title `"Legacies of War"`
  (also hard-coded as the schema enum in `data/scripts/add_enums.py`
  `get_books()` and the eleven `json_schema/*.schema.json` files) while
  every other book uses a short code; the app shows codes raw ("FoV p.71"),
  so it rendered inconsistently. Normalised to `LoW`; `Reference.fromJson`
  maps the upstream string onto it (`bookCodeAliases`) so homebrew files
  and a re-synced upstream copy still display `LoW`. Guarded by the "no
  bundled book code contains a space" test. For the upstream filer: the
  fix is the family name in `clans.json` plus the enum entry.

## 83. Blood of the Lioness and Legacies of War content added here (beyond upstream)

Upstream carries nothing else from either Edge Studio product (ESL5R15EN:
the 32-page Blood of the Lioness adventure booklet, printed page = PDF
index + 1, and its free online supplement Legacies of War). Added in this
app, with book codes `BotL` and `LoW`:

- `techniques.json`: **Ancestral Army**, rank 1 Water invocation,
  restriction Lion (BotL p. 9: "Rank 1, Kitsu Family"; p. 8 limits it to
  Lion Clan characters). The booklet also calls it "Ancestral Summons"
  three times (the dōjō prose, Kitsu Yū's NPC ability, the epilogue);
  the PC technique block's header wins and the description notes the alias.
- `advantages_disadvantages.json`: **Student of Akodo** (Void distinction,
  Interpersonal/Mental, BotL p. 9 sidebar). The book sells it to non-Lion
  characters for 3 XP after a downtime study, the only XP-priced advantage
  in any book, so the entry carries a new optional `xp` key (an app-side
  schema extension; every other entry is 0). The app confirms the cost
  and records the purchase as an `Advantage` advance on the Curriculum or
  Title track the player picks; no curriculum lists it, so it earns half
  credit there like any other off-curriculum purchase. A Lion character
  takes it free, in play or at creation (the book says every Lion student
  has read Leadership); for everyone else the creation pickers skip it.
- `advantages_disadvantages.json`: a fifth category, **Legacies**, with the
  ten templates of LoW pp. 7-11 (Dreams Unfulfilled, Duty Bound,
  Heart-Reader, Hero's Death, Heroic Life, Idealism, Inherited Connections,
  Notorious Scoundrel, Pragmatist, Secret Teachings). Hero's Death has no
  fixed ring (it follows the chosen Bushidō tenet), stored as `Various`;
  Secret Teachings' types are "Interpersonal, Mental and/or Physical", kept
  as the book prints them. The wizard offers a Legacy in place of the Q18
  heritage roll (LoW p. 5) for stock samurai and enforces Inherited
  Connections' creation requirement (p. 10); a custom-template builder
  (p. 12) writes to `homebrew/legacies.json`.

Deliberately not added:

- **The War Game** (LoW p. 16): a nemuranai. Upstream includes no named
  nemuranai anywhere (Fields of Victory p. 92's Banner of Amaterasu, Claws
  of the Kitsu and the rest are absent too), and `personal_effects` has no
  field for a sealed invocation.
- The adventure's NPC profiles (Kitsu Yū, Matsu Sakura, Shinjo Kamu, the
  Five Pillars, both armies) and its mass-battle objectives: the GM tool
  stays Core Chapter 8 only, as it did for Dark Tides and Deathly Turns.
- LoW's wartime random-encounter tables, adventure seed and lore sections
  (no character data).

## 84. Hand of Secrets content added here (beyond upstream)

Upstream carries nothing from Hand of Secrets (Edge Studio ESL5R20EN, 178
pages; printed page = PDF index, i.e. 1-based PDF page N+1; the PDF is
AES-encrypted with an empty password, and its tables and symbol-bearing
text have to be read from rendered pages). Added in this app with book
code `HoS`:

- `clans.json`: the **Wasp** minor clan (+1 Fire, +1 Martial Arts [Ranged],
  Status 27) and its one family, **The People of Wasp Castle** (p. 81).
- `schools.json`: ten schools (pp. 82-91) — Asako Path of Man Adept Order,
  Bayushi Warden of the Grove School, Doji Arbiter School, Kitsuki Vigilant
  School, Shosuro Actor Tradition, Soshi Thief-Catcher School, Storm Fleet
  "Opportunist" School, Wasp Bounty Hunter School, Wasp Woodgrove Bowyer
  Tradition, and White Shore Ningyo Mistsinger Order (`"clan": "Ningyo"`).
- `techniques.json`: 21 techniques (pp. 100-114): two General, four Close
  Combat and three Ranged Combat kata, two rituals, one Water invocation
  and nine inversions (6 XP each, ranks 1-3).
- `advantages_disadvantages.json`: seven traits (pp. 92-95).
- `weapons.json`: Yawara, Sasumata, Tsukubō (p. 98); `personal_effects.json`:
  five magistrate tools (p. 97) plus four outfit-only rows;
  `item_patterns.json`: Woodwasp Pattern (p. 99).
- `titles.json`: nine titles (pp. 140-143).
- `samurai_heritage.json`: the seven-row heritage table (p. 96), source
  `HoS`.
- `npc/*.json`: the NPC Tool Kit (pp. 148-152): demeanors `Loyal (HoS)` and
  `Curious`, four templates, four profiles.
- `hor/hor_bans.json`: `HoS` in `school_books` (the campaign documents do
  not mention the book; its schools are withheld like other unlisted
  books', everything else stays available).

App-side extensions this needed (none changes how existing data parses):

- **Shadow brands** (pp. 106-109). `Character.shadowBrand` is saved as
  `shadow_brand`, only when true. A brand opens the Inversions category to
  XP purchase up to school rank, teaches one free rank 1 inversion (a
  cost-0 advance on the track `Shadow Brand`), and shows as a pseudo-ability
  with a built-in summary. A brand is not a title, so the Advancement tab
  gives it a section of its own, shown for every character: that is where
  one is added by hand, and where a branded character buys inversions or
  loses the brand. Losing it in play retypes every inversion's
  advance row to the new advance type `Lost Technique` instead of deleting
  it, so XP spent, school rank and completed titles are untouched and each
  row can be restored; the rank and title math credits such a row as the
  technique it was. The Advancement tab's delete now previews any change of
  school rank or reopened title before it happens (for every advance).
- **Title effects.** `titleGrants` gains `Jade Magistrate (HoS)` and
  `Shadow Watch` (Dark Secret); `titleTechniqueGrants` gives Kagenari
  Master its two invocations as cost-0 advances; Shadow Branded gains the
  brand with the title. Title awards (`social_awards`, parsed since the
  port but shown nowhere) are now displayed and can be applied when a title
  is added, never automatically.
- **Heritage effects.** `other_effects.grants` (traits a result always
  gives) and `other_effects.technique`, plus five effect types: `Grant`,
  `Item`, `Technique or Skill`, `Unheld Skill`, `Shadow Brand`.
- **Ningyo.** A fifth wizard character type applying Core p. 306's
  alterations (Q1 any clan's ring and skill with status 20-24; Q2 the
  peasant family; Q3 a `Ningyo` school; Q5 a past; Q7 skipped; Q18 one
  item of rarity 5 or lower), and the samurai rule for every other
  question. The finished character has clan `Ningyo`, no family, heritage
  `None`.
- **Mistsongs.** A Mistsinger's free Water invocations are cost-0 advances
  on the track `Mistsong`, counted against school rank.
- **Starting sets.** A starting-technique set naming a lone group (the
  Mistsinger's "Water Invocations", and the four Isawa Tensai schools'
  element) is now a pick rather than a phantom technique of that name;
  `WizardState.outfitBundles` expands multi-item outfit options
  (Kitsuki Vigilant's "Bandolier of Five Shuriken" and "Yumi and Quiver of
  Arrows", and the existing Student of the Talon bow bundle, whose arrows
  now resolve to the real `[Arrow]` rows).
- **NPC templates** may raise several rings (`rings`, the old `ring`
  still parses) and carry an `equipment_note`.

Deliberately not added:

- The twelve named setting NPCs and the Faceless Shadow of the adventure
  (the GM tool takes the Tool Kit only).
- The six example poisons (p. 145): no price or rarity to make them items.
- The mystery Opportunity table (p. 116) and the Loyalty trifling breaches
  (pp. 146-147): the app has no surface for reference tables.
- The optional rule "Claimed by the Nothing" (p. 107) and the temporary
  brand a Kagenari Master can bestow (p. 142): the latter is recorded with
  the Shadow brand section's Add button and removed when it fades.
- Applying an item pattern's stat changes to an item was not part of this
  work; it was added afterwards for every pattern (#86).

## 85. Hand of Secrets quirks and rulings (as built)

Book quirks, kept or normalized as noted:

- **Jade Magistrate** (p. 141) is stored as `Jade Magistrate (HoS)`. The
  bare name already belongs to the Heroes of Rokugan campaign title, which
  saved characters reference; nothing existing was renamed or migrated.
- **Loyal** (p. 148) is stored as the NPC demeanor `Loyal (HoS)`: Core
  p. 326 already has a creature demeanor "Loyal" with other modifiers, and
  saved NPCs name demeanors by bare name. **Curious** is printed only on
  the ningyo profile (p. 152), with no description or unmasking.
- **Spy Network** (distinction, p. 92) shares its name with the Daidoji
  Spymaster mastery ability; descriptions and translations key on the bare
  name, so the two share one combined text.
- Curriculum type labels: the Asako rank 2 "Rank 1-2 Rituals" row is typed
  "Technique" and the Justicar's "Battle in the Mind" row "Tech. Grp."; the
  data uses the type each name resolves to.
- Curriculum names are printed in casings and wordings the data does not
  use ("All In Jest", "Pin The Fan", "Truth Burns Through Lies", "Battle In
  The Mind", "Martial Arts [melee]", "The Earth Needs No Eyes", "Courage of
  the Seven Thunders"); the existing data names are used.
- Special access follows what the engine needs. The Soshi rank 3 "Rank 1-3
  Ninjutsu" row prints no mark but the school has no Ninjutsu access, so it
  is flagged (cf. #26). The Doji rank 1 "Truth Burns through Lies" row
  prints a mark it does not need; the mark is kept as printed.
- The Wasp Bounty Hunter's combined "General Kata and Ranged Combat Kata"
  rows and the Kagenari Master's "Air and Water invocations" row are two
  `technique_group` rows each.
- The Soshi Thief-Catcher's "Shūji (choose one)" lists one option; it is a
  fixed starting technique.
- **Drinking Deep of Crystalline Waters** is headed "Air, Rank 2" inside
  the Water invocation section, with a Theology (Water) check; filed under
  Water Invocations.
- **Deceptive Reflection** carries the restriction `Yōkai` as printed; the
  app does not enforce restrictions on purchases.
- The Jade Magistrate's Gentle Guidance prints a success symbol where the
  kind of die should be ("two kept [success] set to [opportunity]").
- **Cutlass** (Storm Fleet outfit) has no printed profile: an outfit-only
  item without stats. The Bounty Hunter's "small knife" is the Knife.
- NPC Tool Kit: all four profiles are printed as minions (including the
  conflict rank 4/4 Overworked Magistrate); "Distain for Honor" is stored
  as Disdain for Honor (Fire on the Fledgling Shinobi, Void on the Wasp
  template, as printed) and the template's "Chip on the Shoulder" as Chip
  on Their Shoulder; the templates give no example technique picks, and
  their "add/replace 1" minimums (Shadow-Branded: 1-2 inversions, Dark
  Secret) are not enforced.

Rulings the app adopts where the book leaves room:

1. A brand alone lets a character buy inversions with XP (p. 108, and the
   Shadow Branded title's immediate effect on p. 143), gated by school
   rank like every open category.
2. Taking the Shadow Branded title while already branded gives no second
   free inversion.
3. Losing the brand in play takes every inversion, an Ishiken's
   school-taught ones included (p. 107 as written). "GM waives the
   penalty" keeps them, and every lost row can be restored.
4. A lost inversion stays lost through a new brand, which brings a fresh
   free rank 1 pick; "Restore previous brand" gives everything back
   instead. Restoring a technique that was bought again removes the later
   purchase, never the original.
5. The Shadow Branded title's "Rank 1-3 Inversions" row opens purchases
   only to a character who is branded or whose school teaches inversions;
   Kagenari Master's two named inversions stay purchasable as printed.
6. The Mistsinger uses its own printed outfit, not Core p. 306's.
7. Under Heroes of Rokugan only the book's schools are withheld.
8. Existing saves are never rewritten: an old Isawa Tensai character
   keeps its phantom "Fire Invocations" technique entry.
9. A ningyo's Question 1 defaults to the Unicorn (p. 91) but may be any
   clan; Glory 25 and 10 zeni come from the peasant family whatever the
   clan.

## 86. Item patterns applied to items, item editing, and catalog fixes (beyond upstream)

Upstream lets a character learn an item pattern and lets the Add Item
dialog put the pattern's *name* among an item's qualities; the numbers were
the player's to edit. Here a pattern is a property of an owned item that
changes its profile, shows on the Equipment tab and both sheets, and comes
off again exactly. Rules read from Shadowlands pp. 29 and 109, Path of
Waves pp. 116-117, Celestial Realms p. 105, Fields of Victory pp. 93-94,
Hand of Secrets p. 99, and Core p. 241 (item qualities).

**Data added to `item_patterns.json` (app-side keys; upstream has name,
cost and rarity only):**

- `applies_to`: what the book makes the pattern for. A `kind` (`bladed`,
  `blunt`, `polearm`, `bow`, `weapon`, `armor`, `weapon_or_armor`,
  `blasting_powder`, `parchment`, `any`; a homebrew pattern may give a
  free-text `label` instead) plus a matcher.
- `effects`: a list of `{when, add | gain | lose (+ never) | price}`.
  `add` takes any item number (`damage`, `deadliness`, `range_min`,
  `range_max`, `physical_resistance`, `supernatural_resistance`); `price`
  is `{"multiply": 0.5, "round": "up"}`.
- The matcher, shared by `applies_to` and `when`: `types`, `except`, `has`,
  `lacks` and number ranges (`{"physical_resistance": {"max": 2}}`) must
  all hold; `categories`, `items` and `has_any` are alternatives.
- `rarity_min` (Ichirō: 1) and `situational` (the pattern also does things
  in play that no profile shows; the item then points at the book).
- A pattern without these keys (an older homebrew pack) still works: it
  labels the item and moves its rarity. A key or effect this build does not
  know is skipped and reported on the item, never fatal.
- "Bladed" has no tag in the weapon data, so it is spelled out: Swords,
  anything Razor-edged, the axes and bladed polearms by name, except the
  Bokken, Kabutowari and Tekkan. It is advice only (see ruling 5).
- New pattern: **Pit-Forged Obsidian** (Shadowlands p. 29; 4 XP, rarity +4;
  +1 damage, +1 deadliness, Unholy). The Tainted prerequisite is rules
  text, not enforced.

**Save file:** a pattern's name goes in the item's `qualities`, as upstream
wrote it, so an older build shows and keeps it. One new item key,
`pattern_base` (the pre-pattern profile plus `applied`, the patterns the
app worked out), written only while a pattern is worked out. A second,
`book_name`, holds the book item an owned item was made from once it has a
name of its own ("Grandfather's Sword", from a Katana), so its book
description, "Reset to book values", the book check and what patterns are
made for it still find its entry; it is written only for such an item. An
ordinary item saves exactly as before; `saveFileVersion` is unchanged. An
item also keeps and writes back any key it does not know.

Checked against the real code of v1.0.0 and of the last commit before this
work: both open a save carrying these keys, show its Equipment and
Techniques tabs and print its sheet. They read only the 19 item keys they
know, so re-saving there drops the two new ones and nothing else: the
pattern comes back as a label and the renamed item as a made-up one, both
with their stats intact.

**Rulings where the books are silent:**

1. A pattern on an item either auto-adjusts its stats or is a label (the
   name is on the item, the stats are the player's). The "Auto-adjust item
   stats" switch moves between the two and never folds anything into the
   item: off, the item reads its own stats again (an Ichirō wakizashi is
   Ceremonial and full price once more); on, the pattern is applied to
   them. A save that passed through an older build keeps the names but not
   the pre-pattern stats, so its patterns come back as labels whose effect
   is already in the stats. Switching such a label on for a book item looks
   for the book entry, made in some of the patterns still labels, that
   explains the stats exactly, and takes it as the base, so the pattern is
   counted once and can be taken off again. Where no such base exists (a
   made-up item, a renamed one whose `book_name` an older build dropped, a
   hand-changed stat) the pattern is applied to the stats as they are, and
   the label's card says beforehand what that does. A
   quality that is the only mark a pattern leaves (Sacred on a personal
   effect with no listed rarity) is taken to be the item's own.
2. Two patterns never depend on the order they were added: every condition
   reads the item before any pattern; removals come first; each gain is
   judged against that same item (banned, already present, or opposed by a
   quality present → not gained, and an opposed quality is removed instead,
   Core p. 241; two gains that oppose each other → neither); numbers are
   summed, then floored once.
3. Every number floors at 0. A rarity of 0 means "not listed" and stays 0.
4. Saved numbers are never changed silently. If a pattern's data changes or
   disappears, the item is flagged when opened and the player chooses
   "Update the numbers" or "Keep these numbers" (which makes the patterns
   labels).
5. Warn, never block: every pattern is offered for every item. One made
   for something else, a third pattern on one item, or a change the item
   has no number for each get a single confirmation that says why.
6. The Ichirō pattern halves the price in its listed unit, rounding up.
7. The outfit `Kakita Katana` (#63) carries the Kakita Pattern built in:
   by being that book item, under any name. Under a name of its own the
   pattern is also written onto the item as a label, which a build that
   drops `book_name` still shows.
8. A homebrew pattern with a stock name replaces the stock one, as homebrew
   schools do (it was appended beside it before).

**Not automated:** effects in play (Agasha's supernatural damage, Akodo's
army discipline, Woodwasp's resistance ignore, …); blasting powder's
damage, which is an explosion rule on a personal effect with no damage
number (so Burning Water and Screaming Fire change label and rarity only);
who may craft a pattern; the Woodgrove Bowyer's rarity waiver; NPC favored
weapons, which are free-text lines.

**Item editing (new):** an owned item can be edited (the port could only
add and remove). Qualities are chips plus a free-text box; a Notes field
writes the item's existing `description` key and shows above the book
description; custom weapons can have a category and skill.

**Catalog bugs fixed app-side:**

- Personal effects dropped their qualities: 35 `personal_effects.json`
  entries carry them (Blasting Powder, Folding Fan, Mempō, …) and the model
  never read the key.
- Grip effects on `range` and `skill` were ignored: Shuriken, Kuwa,
  Bisentō, Charging Lance, Kusari-Gama, Fire Lance (Polearm), Chair and
  Sake Bottle & Cups now get the range and skill their grip prints.
- The Add Item page wrote one quality list to every grip, and the wizard
  overwrote grip qualities (#66) with the weapon's base list. A grip's own
  qualities and skill are now kept and shown on its row.
- Items already on a saved character are not changed on load. The
  Equipment tab's "Check items against the book" lists the ones a reset
  would change and resets only those the player ticks.

**Adding a pattern from a new book — checklist:**

1. `item_patterns.json`: the row, with `applies_to` and `effects` (an
   empty list if it changes no number) and `situational` if it does things
   in play. `test/item_pattern_data_test.dart` fails without them.
2. The same test's per-book list.
3. Its name in `assets/i18n/data_{fr,de,es}.json`.
4. Its description in the book's `docs/*_descriptions.json` and
   `docs/user_descriptions.json`.
5. A new `kind` needs an enum value in `PatternKind` and its label in the
   four ARB files; a new kind of effect needs a `PatternEffect` subclass.
   The compiler points at every switch that must handle either.
6. A renamed pattern: alias the old name at lookup, as `familyRenames`
   does; never rewrite saves.

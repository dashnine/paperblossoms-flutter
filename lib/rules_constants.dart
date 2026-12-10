// Canonical rule strings used as logic keys. These must match the bundled
// game data exactly (including diacritics); game_data_validation_test.dart
// asserts each exists in the loaded data.

// Rings.
const ringAir = 'Air';
const ringEarth = 'Earth';
const ringFire = 'Fire';
const ringWater = 'Water';
const ringVoid = 'Void';
// Hero's Death (Legacies of War p. 8) takes its ring from the chosen tenet;
// the data carries this placeholder, the custom builder offers it too.
const ringVarious = 'Various';

// Advance types (first column of the original pipe-delimited advance rows).
const advanceTypeSkill = 'Skill';
const advanceTypeRing = 'Ring';
const advanceTypeTechnique = 'Technique';
// An XP-priced advantage (Student of Akodo, BotL p. 9) recorded when the
// trait is added in play, on the Curriculum or Title track the player picks;
// no curriculum lists it, so the rank/title math gives it half credit.
const advanceTypeAdvantage = 'Advantage';
// Priced advantages the named clan takes for free: BotL p. 9 sells Student
// of Akodo to non-Lion characters only (every Lion student has read
// Akodo's Leadership), so a Lion takes it like any other distinction.
const pricedTraitFreeFor = {'Student of Akodo': 'Lion'};
// A technique lost in play (Hand of Secrets p. 107: losing a shadow brand
// takes every inversion with it). The advance row is retyped rather than
// deleted, so the XP stays spent and the row can be restored; everything
// that reads technique advances ignores it without being told to.
const advanceTypeLostTechnique = 'Lost Technique';

// Advance tracks. Anything else in the track slot is a free-advance reason.
const trackCurriculum = 'Curriculum';
const trackTitle = 'Title';

// Curriculum/title advancement entry types (game data `type` fields).
const entryTypeSkill = 'skill';
const entryTypeSkillGroup = 'skill_group';
const entryTypeTechnique = 'technique';
const entryTypeTechniqueGroup = 'technique_group';
const entryTypeRing = 'ring';

// Technique categories every character may always learn from.
const universalTechniqueCategories = {
  'Mahō',
  categoryItemPatterns,
  'Signature Scrolls',
};

// The Astradhari title grants access to this category.
const categoryAstradhari = 'Astradhari Techniques';
const titleAstradhari = 'Astradhari';

// Shadow brands (Hand of Secrets pp. 106-109). A branded character may buy
// inversions; the brand also shows as a pseudo-ability, and its free rank 1
// inversion is recorded as a cost-0 advance on a track of the same name.
const categoryInversions = 'Inversions';
const titleShadowBranded = 'Shadow Branded';
const abilityShadowBrand = 'Shadow Brand';
const trackShadowBrand = 'Shadow Brand';
// Track of the cost-0 row that holds a creation-time technique once it has
// been lost (so it stays on record and can be restored).
const trackStartingTechnique = 'Starting technique';
// The Q18 answer recording that a "Shadow Branded" heritage's optional
// brand was accepted (Hand of Secrets p. 96).
const heritageEffectShadowBrand = 'Shadow Brand';
const shadowBrandRefBook = 'HoS';
const shadowBrandRefPage = '107';
const inversionXp = 6;

// The only technique that may be purchased more than once.
const repeatableTechnique = 'Summoning Mantra: [Implement Name]';

// Titles that grant an advantage/disadvantage when taken.
const titleTheDamned = 'The Damned';
const titleTheDamnedGrant = 'Ferocity';
const titleMoonCultist = 'Moon Cultist';
const titleMoonCultistGrant = 'Dark Secret';
const titleGrants = {
  titleTheDamned: titleTheDamnedGrant,
  titleMoonCultist: titleMoonCultistGrant,
  'Covert Agent': 'Dark Secret',
  'Dreaded Enforcer': 'Whispers of Cruelty',
  // Hand of Secrets pp. 141, 143.
  'Jade Magistrate (HoS)': 'Dark Secret',
  'Shadow Watch': 'Dark Secret',
};

// Titles that teach techniques when taken (Hand of Secrets p. 142). Each is
// recorded as a cost-0 advance on a track named after the title.
const titleTechniqueGrants = {
  'Kagenari Master': ['Cloak of Night', 'Summon Fog'],
};

// School ability granting bonus curriculum skill picks equal to school rank
// (Worldly Rōnin Path, core p.87). The rank-6 cap on those skills comes from
// its mastery ability, A Bottomless Ocean.
const schoolAbilityWaves = 'School of Waves';

// School ability granting one free Water invocation ("mistsong") at creation
// and another each time the school rank rises (White Shore Ningyo Mistsinger
// Order, Hand of Secrets p. 91). Each is a cost-0 advance on [trackMistsong].
const schoolAbilityMistsinger = 'Song of the Mistsinger';
const trackMistsong = 'Mistsong';
const mistsongGroup = 'Water Invocations';

// Curriculum XP needed to advance out of each school rank (core book p.98).
const rankXpThresholds = [20, 24, 32, 44, 60];

// Character types chosen on wizard page 1.
const characterTypeSamurai = 'Samurai';
const characterTypeRonin = 'Rōnin';
const characterTypeGaijin = 'Gaijin';
// A ningyo of the White Shore (Hand of Secrets p. 91), created with the
// Core p. 306 alterations. Also the `clan` of ningyo schools and of the
// finished character.
const characterTypeNingyo = 'Ningyo';

// Advantage/disadvantage category and the type tag marking the permanent
// injuries a critical strike assigns (core p.270, Table 6-6, severity 7-11).
const categoryAdversities = 'Adversities';
const typeScar = 'Scar';

// Legacies (Legacies of War pp. 5-12): a fifth advantage category, taken in
// place of the Q18 heritage roll and never offered as a Q9/Q13 pick.
const categoryLegacies = 'Legacies';
// Reference stamped on custom Legacy templates (the custom-template rules).
const customLegacyRefBook = 'LoW';
const customLegacyRefPage = '12';

// Backwards compatibility for upstream names corrected here
// (docs/UPSTREAM_NOTES.md #82). Applied on parse so homebrew files, a
// re-synced upstream copy, and saved characters keep resolving.
const bookCodeAliases = {'Legacies of War': 'LoW'};
const familyRenames = {'Foreheshu': 'Fureheshu'};

// Item types.
const itemTypeWeapon = 'Weapon';
const itemTypeArmor = 'Armor';
const itemTypePersonalEffect = 'Personal Effect';

// Item patterns (Shadowlands p. 109 and later books). The technique category
// every pattern is sold under, and how many one item takes before the app
// warns (Ashidaka's Method, SL p. 89, and Tenacity of the Forge, FoV p. 77,
// raise the usual one to two).
const categoryItemPatterns = 'Item Patterns';
const maxPatternsPerItem = 2;
// The mastery abilities that allow the second: weapons (SL p. 89) and armor
// (FoV p. 77). Shown beside an item's second pattern.
const twoPatternAbilities = {
  itemTypeWeapon: "Ashidaka's Method",
  itemTypeArmor: 'Tenacity of the Forge',
};
// Catalog items that are already made in a pattern: the Kakita Swordsmith's
// outfit katana is exactly a Katana with the Kakita Pattern (#63). The
// pattern shows on the item as a label and is never applied a second time.
const builtInItemPatterns = {
  'Kakita Katana': ['Kakita Pattern'],
};

// Item qualities that cannot overlap (Core p. 241): an item that would gain
// one while it has the other loses the other instead of gaining it.
const opposedQualityPairs = [
  ('Concealable', 'Cumbersome'),
  ('Ceremonial', 'Mundane'),
  ('Damaged', 'Durable'),
  ('Resplendent', 'Subtle'),
  ('Subtle', 'Wargear'),
  ('Sacred', 'Unholy'),
];

// Development-only entrypoint: opens the editor directly with a seeded demo
// character. Run with: flutter run -d macos -t lib/dev/main_preview.dart
import 'package:flutter/material.dart';

import '../advance.dart';
import '../character.dart';
import '../data_l10n.dart';
import '../encounter.dart';
import '../game_data.dart';
import '../game_data_models.dart';
import '../hor_controller.dart';
import '../item.dart';
import '../item_group.dart';
import '../l10n/l10n.dart';
import '../locale_controllers.dart';
import '../rules_constants.dart';
import '../shadow_brand.dart';
import '../screens/add_advance_page.dart';
import '../screens/add_item_page.dart';
import '../screens/book_check_page.dart';
import '../screens/character_editor.dart';
import '../screens/custom_legacies_page.dart';
import '../screens/custom_legacy_page.dart';
import '../screens/descriptions_editor.dart';
import '../screens/encounter_editor_page.dart';
import '../screens/homebrew_schools_page.dart';
import '../screens/item_patterns_page.dart';
import '../screens/npc_detail_page.dart';
import '../screens/npc_library_page.dart';
import '../screens/npc_quick_build_page.dart';
import '../screens/tools_page.dart';
import '../theme.dart';
import '../wizard/school_builder/school_builder_shell.dart';
import '../wizard/school_builder/school_builder_state.dart';
import '../wizard/wizard_shell.dart';
import '../wizard/wizard_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await gameData.load();
  await themeController.load();
  // HOR=true previews Heroes of Rokugan mode (Tools switch on, HoR wizard)
  // without touching the persisted preference.
  if (const bool.fromEnvironment('HOR')) horController.value = true;
  // LOCALE=fr also loads the data overlay so previews show translated names.
  await dataL10n
      .setLocale(const String.fromEnvironment('LOCALE', defaultValue: 'en'));
  _seedDemoCharacter();
  // PORTRAIT_LATER=true injects a portrait 5s after launch, mimicking what
  // PortraitPicker does after the (unautomatable) native file dialog returns
  // — for eyeballing that the portrait appears without a tab switch.
  if (const bool.fromEnvironment('PORTRAIT_LATER')) {
    Future.delayed(const Duration(seconds: 5), () {
      // 1×1 pink PNG; BoxFit.cover stretches it to fill the frame visibly.
      character.portraitB64 =
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGN4'
          'UTIPAARCAftSco3yAAAAAElFTkSuQmCC';
      character.touch();
    });
  }
  runApp(const _PreviewApp());
}

void _seedDemoCharacter() {
  character.clear();
  character.name = 'Tetsu';
  character.family = 'Hida';
  character.clan = 'Crab';
  // SCHOOL=<name> overrides the demo school (e.g. to preview the Worldly
  // Rōnin Path's bonus curriculum section on the Advancement tab).
  character.school = const String.fromEnvironment('SCHOOL',
      defaultValue: 'Hida Defender School');
  character.ninjo = 'Protect those who cannot protect themselves.';
  character.giri = 'Hold the Wall against the Shadowlands.';
  character.heritage = 'Glorious Sacrifice';
  character.baseRings = {
    ringAir: 1,
    ringEarth: 3,
    ringFire: 2,
    ringWater: 1,
    ringVoid: 1,
  };
  character.baseSkills = {'Tactics': 1, 'Command': 1, 'Fitness': 2};
  character.honor = 40;
  character.glory = 44;
  character.status = 30;
  character.koku = 3;
  character.bu = 2;
  character.techniques = ['Striking as Earth', 'Hida’s Grip'];
  character.advDisadv = ['Blunt', 'Bitter Betrothal'];
  character.titles = ['Deathseeker'];
  character.bonds = [CharacterBond(name: 'Companion', rank: 2)];
  // LOCKED=true previews the identity-lock state on the editor tabs.
  character.identityLocked = const bool.fromEnvironment('LOCKED');
  character.advanceStack = [
    Advance(
        type: advanceTypeSkill,
        name: 'Command',
        track: trackCurriculum,
        cost: 4),
    Advance(
        type: advanceTypeTechnique,
        name: 'Striking as Water',
        track: trackTitle,
        cost: 3),
  ];
  // LEGACY=true previews Legacies of War content: a Legacy held, plus the
  // priced Student of Akodo distinction and its XP advance (after the
  // stack seed above, which would otherwise overwrite the advance).
  if (const bool.fromEnvironment('LEGACY')) {
    character.advDisadv.add('Heroic Life');
    character.addTrait(gameData.advDisadvByName('Student of Akodo')!);
  }
  // BRAND=true previews the shadow brand (Hand of Secrets p. 106): a branded
  // character with the free inversion, one bought with XP and one lost in
  // play (a Lost Technique row with its Restore button), and strife past
  // composure so the Unstable Imprint banner shows on the Character tab.
  if (const bool.fromEnvironment('BRAND')) {
    gainShadowBrand(character, freeInversion: 'Meld into Shadow');
    character.advanceStack.addAll([
      Advance(
          type: advanceTypeTechnique,
          name: 'Eyes of the Abyss',
          track: trackCurriculum,
          cost: inversionXp),
      Advance(
          type: advanceTypeLostTechnique,
          name: 'Shadow Limbs',
          track: trackCurriculum,
          cost: inversionXp),
    ]);
    character.strife = 99;
  }
  final katana = gameData.weaponByName('Katana')!;
  character.equipment = [
    for (final grip in katana.grips) Item.fromWeapon(katana, grip),
    Item.fromArmor(gameData.armorByName('Ashigaru Armor')!),
    Item.fromPersonalEffect(gameData.personalEffects.first),
  ];
  // PATTERN=true previews item patterns (Shadowlands p. 109) on the
  // Equipment tab (TAB=5): a known pattern worked out on the katana with
  // notes, a weapon whose grips differ, blasting powder with a label-only
  // pattern, a shuriken as an older build saved it (the book-check badge),
  // and a tetsubō whose numbers its pattern no longer gives (the notice
  // when it is opened).
  if (const bool.fromEnvironment('PATTERN')) {
    List<Item> book(String name) {
      final weapon = gameData.weaponByName(name)!;
      return [for (final grip in weapon.grips) Item.fromWeapon(weapon, grip)];
    }

    const worked = PatternMode.workedOut;
    character.techniques.add('Kakita Pattern');
    final oldShuriken = book('Shuriken');
    oldShuriken.firstWhere((row) => row.grip.contains('thrown'))
      ..skill = 'Melee'
      ..rangeMin = 0
      ..rangeMax = 0;
    character.equipment = [
      ...patternedRows([
        for (final row in book('Katana'))
          row..description = 'My grandfather carried it on the Wall.',
      ], const [
        OwnedPattern('Kakita Pattern', worked)
      ]),
      ...patternedRows(
          book('Nagamaki'), const [OwnedPattern('Yasunori Steel', worked)]),
      ...oldShuriken,
      for (final row in patternedRows(book('Tetsubō'),
          const [OwnedPattern('Ghostlands Yodhaniya Pattern', worked)]))
        row..damage = row.damage + 3,
      Item.fromArmor(gameData.armorByName('Ashigaru Armor')!),
      ...patternedRows([
        Item.fromPersonalEffect(
            gameData.personalEffectByName('Blasting Powder (1 Charge)')!)
      ], const [
        OwnedPattern('Burning Water Pattern', PatternMode.label)
      ]),
      Item.fromPersonalEffect(gameData.personalEffects.first),
    ];
  }
  // Sample item descriptions (normally loaded from user_descriptions.json),
  // for previewing description display on the Equipment tab and PDF.
  gameData.descriptions.addAll(const [
    Description(
        name: 'Katana',
        shortDesc: 'The samurai’s soul: a curved single-edged blade.',
        description:
            'The iconic sword of the samurai, a curved single-edged blade '
            'worn edge-up in the belt. Drawing it in polite company is a '
            'grave insult; striking from the draw is the essence of iaijutsu.'),
    Description(
        name: 'Ashigaru Armor',
        shortDesc: 'Light lacquered infantry armor.'),
    // For previewing the expanded ability tile on the Character Data tab.
    Description(
        name: 'Way of the Crab',
        shortDesc: 'Reduce damage by school rank.',
        description:
            'When you suffer damage, you may reduce the amount you suffer '
            'by your school rank (to a minimum of 0). If you do, you '
            'receive 2 strife.'),
  ]);
}

class _PreviewApp extends StatelessWidget {
  const _PreviewApp();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) => MaterialApp(
        title: 'Paper Blossoms (preview)',
        // LOCALE=fr previews the interface in another supported language.
        locale: Locale(const String.fromEnvironment('LOCALE', defaultValue: 'en')),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: supportedUiLocales,
        theme: lightTheme(),
        darkTheme: darkTheme(),
        // DARK=true forces the dark theme regardless of the user setting or
        // system appearance (System Events automation can't toggle
        // appearance on this machine).
        themeMode: const bool.fromEnvironment('DARK')
            ? ThemeMode.dark
            : themeController.value,
        debugShowCheckedModeBanner: false,
        // WIZARD=true opens the Twenty Questions wizard, TOOLS=true the
        // tools page, instead of the editor.
        home: _home(),
      ),
    );
  }

  /// A filled-in Bushi school for previewing the school-builder pages.
  static SchoolBuilderState _demoSchool() {
    final state = SchoolBuilderState()
      ..roles = ['Bushi']
      ..applyRoleDefaults();
    state
      ..clan = 'Crab'
      ..summary = 'A tradition of wall wardens who outlast any siege, '
          'trading flair for patience and stone-hard discipline.'
      ..summaryShort = 'Patient defenders of the Wall.'
      ..abilityName = 'Way of the Wall'
      ..abilityText = 'Once per scene when you would suffer fatigue, reduce '
          'it by your school rank.'
      ..ringIncrease = ['Earth', 'Water']
      ..masteryName = 'The Wall Endures'
      ..masteryText = 'Increase your endurance by your ranks in Fitness.'
      ..name = 'Wall Warden School'
      ..techniquesAvailable = ['Kata', 'Rituals', 'Shūji']
      ..accessTouched = true;
    state.startingTechniques[0].options = ['Striking as Earth'];
    state.startingTechniques[1].options = [
      'Rushing Avalanche Style',
      'Iron Forest Style'
    ];
    for (var rank = 1; rank <= 5; rank++) {
      final slots = state.curriculum[rank]!;
      slots[0].advance = 'Martial skills';
      slots[1].advance = 'Command';
      slots[2].advance = 'Labor';
      slots[3].advance = 'Survival';
      slots[4].advance = 'Kata';
      slots[5].advance = 'Striking as Water';
      slots[6].advance = 'Rushing Avalanche Style';
    }
    return state;
  }

  /// A stock Hida build with the Legacy option on (LEGACY=true).
  static WizardState _legacyDemoWizard() {
    final school = gameData.schoolByName('Hida Defender School')!;
    return WizardState()
      ..characterType = characterTypeSamurai
      ..clan = 'Crab'
      ..family = 'Hida'
      ..familyRing = 'Earth'
      ..school = school.name
      ..schoolSkills = [...school.startingSkills.options]
      ..ringChoices = ['Earth', 'Water']
      ..schoolSpecialRing = 'Void'
      ..techChoices = ["Lord Hida's Grip", 'Striking as Earth']
      ..distinction = 'Large Stature'
      ..adversity = 'Bluntness'
      ..passion = 'Architecture'
      ..anxiety = 'Blessed Lineage'
      ..takeLegacy = true
      ..legacy = 'Heroic Life'
      ..personalName = 'Tetsu';
  }

  /// A complete ningyo Mistsinger for previewing the Ningyo wizard pages
  /// (WIZARD=true NINGYO=true WIZARD_PAGE=<1-7>).
  static WizardState _ningyoDemoWizard() {
    return WizardState()
      ..setCharacterType(characterTypeNingyo)
      ..ningyoStatus = 22
      ..ningyoRing = 'Air'
      ..ningyoTradeSkills = ['Commerce', 'Seafaring']
      ..school = 'White Shore Ningyo Mistsinger Order'
      ..schoolSkills = ['Courtesy', 'Performance', 'Theology']
      ..ringChoices = ['Earth', 'Water']
      ..schoolSpecialRing = 'Void'
      ..techChoices = [
        'Drinking Deep of Crystalline Waters',
        'Commune with the Spirits',
        'Deceptive Reflection',
        'Shallow Waters',
        'The Rushing Wave',
      ]
      ..equipChoices = ['Trident']
      ..q8Choice = 'pos'
      ..distinction = 'Ambidexterity'
      ..adversity = "Bishamon's Curse"
      ..passion = 'Armament'
      ..anxiety = 'Battle Trauma'
      ..q13PickedAdvantage = true
      ..q13Advantage = 'Paragon of Loyalty'
      ..q16Item = 'Blanket'
      ..parentSkill = 'Games'
      ..ningyoHeirloom = 'Knife'
      ..personalName = 'Shiosai';
  }

  /// A mid-flight HoR build for previewing the campaign wizard pages
  /// (WIZARD=true HOR=true WIZARD_PAGE=<1-7>).
  static WizardState _horDemoWizard() {
    final school = gameData.schoolByName('Hida Defender School')!;
    return WizardState()
      ..horMode = true
      ..clan = 'Crab'
      ..family = 'Hida'
      ..familyRing = 'Fire'
      ..school = school.name
      ..schoolSkills = [...school.startingSkills.options]
      ..ringChoices = ['Earth', 'Water']
      ..schoolSpecialRing = 'Void'
      ..techChoices = ["Lord Hida's Grip", 'Striking as Earth']
      ..equipChoices = ['Tetsubō']
      ..horService = 'Clan Champion'
      ..horQ5Skill = 'Command'
      ..horQ6Skill = 'Courtesy'
      ..q7Positive = true
      ..q7Skill = 'Commerce'
      ..q8Choice = 'pos'
      ..q8Skill = 'Theology'
      ..distinction = 'Ambidexterity'
      ..adversity = "Bishamon's Curse"
      ..passion = 'Armament'
      ..anxiety = 'Battle Trauma'
      ..q13PickedAdvantage = true
      ..q13Advantage = 'Paragon of Loyalty'
      ..q14Item = 'Calligraphy Set'
      ..q16Item = 'Blanket'
      ..ancestor1 = 'Material Success'
      ..chosenAncestor = 1
      ..horQ19Technique = 'Striking as Water'
      ..personalName = 'Tetsu';
  }

  Widget _home() {
    if (const bool.fromEnvironment('WIZARD')) {
      const wizardPage = int.fromEnvironment('WIZARD_PAGE');
      if (const bool.fromEnvironment('HOR') && wizardPage > 0) {
        return NewCharacterWizard(
            initialState: _horDemoWizard(), initialPage: wizardPage - 1);
      }
      if (const bool.fromEnvironment('LEGACY') && wizardPage > 0) {
        return NewCharacterWizard(
            initialState: _legacyDemoWizard(), initialPage: wizardPage - 1);
      }
      // NINGYO=true WIZARD_PAGE=<1-7>: a ningyo Mistsinger in flight
      // (Core p. 306 alterations; Hand of Secrets p. 91).
      if (const bool.fromEnvironment('NINGYO') && wizardPage > 0) {
        return NewCharacterWizard(
            initialState: _ningyoDemoWizard(), initialPage: wizardPage - 1);
      }
      return const NewCharacterWizard();
    }
    // SCHOOL_BUILDER=<1-9> opens the school-builder wizard on that step,
    // preloaded with a demo school; SCHOOLS=true opens the manager page.
    const sbPage = int.fromEnvironment('SCHOOL_BUILDER');
    if (sbPage > 0) {
      return SchoolBuilderWizard(
          initialState: _demoSchool(), initialPage: sbPage - 1);
    }
    if (const bool.fromEnvironment('SCHOOLS')) {
      return const HomebrewSchoolsPage();
    }
    // Custom Legacy previews (Legacies of War p. 12): LEGACY_BUILDER=true
    // opens a blank template form; LEGACIES=true the management page.
    if (const bool.fromEnvironment('LEGACY_BUILDER')) {
      return const CustomLegacyPage();
    }
    if (const bool.fromEnvironment('LEGACIES')) {
      return const CustomLegaciesPage();
    }
    // GM tools previews: NPC_LIBRARY=true opens the NPC library;
    // NPC_DETAIL=<sample name> a stat block; NPC_QUICK=<base name> the
    // quick builder (curriculum taps can't be automated on this machine);
    // ENCOUNTER=true the encounter editor seeded with a bandit ambush.
    if (const bool.fromEnvironment('NPC_LIBRARY')) {
      return const NpcLibraryPage();
    }
    const npcDetail = String.fromEnvironment('NPC_DETAIL');
    if (npcDetail.isNotEmpty) {
      return NpcDetailPage(npc: gameData.npc.sampleByName(npcDetail)!);
    }
    const npcQuick = String.fromEnvironment('NPC_QUICK');
    if (npcQuick.isNotEmpty) {
      return NpcQuickBuildPage(base: gameData.npc.sampleByName(npcQuick));
    }
    if (const bool.fromEnvironment('ENCOUNTER')) {
      return EncounterEditorPage(
        encounter: Encounter(
          name: 'Bandit Ambush',
          entries: [
            EncounterEntry(npc: 'Desperate Bandit', count: 4),
            EncounterEntry(npc: 'Experienced Bandit'),
          ],
        ),
      );
    }
    // TOOLS=true with ABOUT=true also opens the About dialog on launch,
    // with EXPORT=true the export-descriptions options dialog.
    if (const bool.fromEnvironment('TOOLS')) {
      return const ToolsPage(
          openAboutOnLaunch: bool.fromEnvironment('ABOUT'),
          openExportDescriptionsOnLaunch: bool.fromEnvironment('EXPORT'));
    }
    // DESCRIPTIONS=true opens the rules-descriptions editor (seeded with the
    // demo descriptions above, so the delete-all action is enabled).
    if (const bool.fromEnvironment('DESCRIPTIONS')) {
      return const DescriptionsEditor();
    }
    // ADVANCE_TYPE (Skill/Ring/Technique, plus optional ADVANCE_OPTION and
    // ADVANCE_GROUP) opens the Add Advance page directly — curriculum taps
    // can't be automated on this machine.
    const advanceType = String.fromEnvironment('ADVANCE_TYPE');
    if (advanceType.isNotEmpty) {
      const option = String.fromEnvironment('ADVANCE_OPTION');
      const group = String.fromEnvironment('ADVANCE_GROUP');
      return AddAdvancePage(
        initialType: advanceType,
        initialOption: option.isEmpty ? null : option,
        initialGroup: group.isEmpty ? null : group,
      );
    }
    // ITEM_PAGE (edit | patterns | check, with PATTERN=true) opens an item
    // page directly on the ITEM-th owned item (default the first) — the
    // buttons that lead there can't be clicked on this machine.
    const itemPage = String.fromEnvironment('ITEM_PAGE');
    if (itemPage.isNotEmpty) {
      final groups = ItemGroup.of(character.equipment);
      final group = groups[const int.fromEnvironment('ITEM')];
      return switch (itemPage) {
        'patterns' => ItemPatternsPage(group: group),
        'check' => BookCheckPage(differing: [
            for (final g in groups)
              if (g.differsFromBook) g
          ]),
        _ => AddItemPage(editing: group),
      };
    }
    return const CharacterEditor(initialTab: int.fromEnvironment('TAB'));
  }
}

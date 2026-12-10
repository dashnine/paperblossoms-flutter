import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Paper Blossoms'**
  String get appTitle;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @importCharacterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Import character'**
  String get importCharacterTooltip;

  /// No description provided for @newCharacter.
  ///
  /// In en, this message translates to:
  /// **'New Character'**
  String get newCharacter;

  /// No description provided for @noCharactersYet.
  ///
  /// In en, this message translates to:
  /// **'No characters yet.\nCreate one to begin your story.'**
  String get noCharactersYet;

  /// No description provided for @deleteCharacterTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteCharacterTitle(String name);

  /// No description provided for @deleteCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get deleteCannotBeUndone;

  /// No description provided for @rankN.
  ///
  /// In en, this message translates to:
  /// **'Rank {rank}'**
  String rankN(int rank);

  /// No description provided for @toolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get toolsTitle;

  /// No description provided for @languageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSection;

  /// No description provided for @appearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSection;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @rulesTextSection.
  ///
  /// In en, this message translates to:
  /// **'Rules text'**
  String get rulesTextSection;

  /// No description provided for @editRulesDescriptions.
  ///
  /// In en, this message translates to:
  /// **'Edit rules descriptions'**
  String get editRulesDescriptions;

  /// No description provided for @editRulesDescriptionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The bundled data ships no rules text. If you own the books, enter your own descriptions here; they appear in the editor and on the PDF sheet.'**
  String get editRulesDescriptionsSubtitle;

  /// No description provided for @importDescriptions.
  ///
  /// In en, this message translates to:
  /// **'Import descriptions…'**
  String get importDescriptions;

  /// No description provided for @importDescriptionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Merge descriptions from an exported JSON file or the original Paper Blossoms user_descriptions.csv; imported entries overwrite same-name ones.'**
  String get importDescriptionsSubtitle;

  /// No description provided for @exportDescriptions.
  ///
  /// In en, this message translates to:
  /// **'Export descriptions…'**
  String get exportDescriptions;

  /// No description provided for @exportDescriptionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save all descriptions to a JSON file for backup or sharing.'**
  String get exportDescriptionsSubtitle;

  /// No description provided for @homebrewSection.
  ///
  /// In en, this message translates to:
  /// **'Homebrew content'**
  String get homebrewSection;

  /// No description provided for @homebrewFolder.
  ///
  /// In en, this message translates to:
  /// **'Homebrew folder'**
  String get homebrewFolder;

  /// No description provided for @homebrewFolderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{path}\n\nDrop JSON files named like the bundled data (weapons.json, titles.json, techniques.json, …) with the same structure; entries are merged after the official content on launch.'**
  String homebrewFolderSubtitle(String path);

  /// No description provided for @reloadHomebrew.
  ///
  /// In en, this message translates to:
  /// **'Reload homebrew now'**
  String get reloadHomebrew;

  /// No description provided for @nothingMergedThisSession.
  ///
  /// In en, this message translates to:
  /// **'Nothing merged this session.'**
  String get nothingMergedThisSession;

  /// No description provided for @mergedFiles.
  ///
  /// In en, this message translates to:
  /// **'Merged: {files}'**
  String mergedFiles(String files);

  /// No description provided for @noHomebrewFilesFound.
  ///
  /// In en, this message translates to:
  /// **'No homebrew files found.'**
  String get noHomebrewFilesFound;

  /// No description provided for @horSection.
  ///
  /// In en, this message translates to:
  /// **'Heroes of Rokugan'**
  String get horSection;

  /// No description provided for @horModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Heroes of Rokugan mode'**
  String get horModeTitle;

  /// No description provided for @horModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'New characters follow the Heroes of Rokugan 5 community campaign\'s creation rules (unofficial, not affiliated with the campaign or Edge Studio). heroes-of-rokugan.net'**
  String get horModeSubtitle;

  /// No description provided for @wizErrHorRoninRing.
  ///
  /// In en, this message translates to:
  /// **'Choose the rōnin ring increase.'**
  String get wizErrHorRoninRing;

  /// No description provided for @wizErrHorBackground.
  ///
  /// In en, this message translates to:
  /// **'Choose a background.'**
  String get wizErrHorBackground;

  /// No description provided for @wizErrHorBackgroundRing.
  ///
  /// In en, this message translates to:
  /// **'Choose the background ring increase.'**
  String get wizErrHorBackgroundRing;

  /// No description provided for @wizErrHorBackgroundSkill.
  ///
  /// In en, this message translates to:
  /// **'Choose background skill increase {n}.'**
  String wizErrHorBackgroundSkill(int n);

  /// No description provided for @wizErrHorService.
  ///
  /// In en, this message translates to:
  /// **'Choose whom your character serves.'**
  String get wizErrHorService;

  /// No description provided for @wizErrHorQ5Skill.
  ///
  /// In en, this message translates to:
  /// **'Choose a skill related to your giri.'**
  String get wizErrHorQ5Skill;

  /// No description provided for @wizErrHorQ6Skill.
  ///
  /// In en, this message translates to:
  /// **'Choose a skill related to your ninjō (different from Question 5).'**
  String get wizErrHorQ6Skill;

  /// No description provided for @wizErrHorAccessory.
  ///
  /// In en, this message translates to:
  /// **'Choose a personal accessory.'**
  String get wizErrHorAccessory;

  /// No description provided for @wizErrHorHeritage.
  ///
  /// In en, this message translates to:
  /// **'Choose a heritage result.'**
  String get wizErrHorHeritage;

  /// No description provided for @wizErrHorQ19.
  ///
  /// In en, this message translates to:
  /// **'Choose the extra technique for Question 19.'**
  String get wizErrHorQ19;

  /// No description provided for @wizErrHorOutfitItem.
  ///
  /// In en, this message translates to:
  /// **'Choose which outfit item bears the Sacred and Forbidden qualities.'**
  String get wizErrHorOutfitItem;

  /// No description provided for @horRoninStatsLine.
  ///
  /// In en, this message translates to:
  /// **'Rōnin: +1 to any ring, +1 {skill}, Status {status}'**
  String horRoninStatsLine(String skill, int status);

  /// No description provided for @horRoninRingLabel.
  ///
  /// In en, this message translates to:
  /// **'Ring increase'**
  String get horRoninRingLabel;

  /// No description provided for @horBackgroundLabel.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get horBackgroundLabel;

  /// No description provided for @horBackgroundStatsLine.
  ///
  /// In en, this message translates to:
  /// **'Glory {glory}, starting wealth {wealth}'**
  String horBackgroundStatsLine(int glory, String wealth);

  /// No description provided for @horBackgroundRingLabel.
  ///
  /// In en, this message translates to:
  /// **'Background ring increase'**
  String get horBackgroundRingLabel;

  /// No description provided for @horBackgroundSkillN.
  ///
  /// In en, this message translates to:
  /// **'Background skill increase {n}'**
  String horBackgroundSkillN(int n);

  /// No description provided for @horAllSchoolSkills.
  ///
  /// In en, this message translates to:
  /// **'+1 to every starting skill:'**
  String get horAllSchoolSkills;

  /// No description provided for @horServiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get horServiceLabel;

  /// No description provided for @horRelatedSkill.
  ///
  /// In en, this message translates to:
  /// **'Related skill (+1)'**
  String get horRelatedSkill;

  /// No description provided for @horQ7Positive.
  ///
  /// In en, this message translates to:
  /// **'+5 glory and 1 rank in a skill listed for another family of your clan'**
  String get horQ7Positive;

  /// No description provided for @horQ7Negative.
  ///
  /// In en, this message translates to:
  /// **'−5 glory and 1 rank in a skill no family of your clan lists'**
  String get horQ7Negative;

  /// No description provided for @horQ8Pos.
  ///
  /// In en, this message translates to:
  /// **'+5 honor and 1 rank in a traditional samurai skill'**
  String get horQ8Pos;

  /// No description provided for @horQ8Neg.
  ///
  /// In en, this message translates to:
  /// **'−3 honor and 1 rank in a skill unbefitting a samurai'**
  String get horQ8Neg;

  /// No description provided for @horAccessoryRarity7.
  ///
  /// In en, this message translates to:
  /// **'Personal accessory (non-weapon, rarity 7 or lower)'**
  String get horAccessoryRarity7;

  /// No description provided for @horHeritageLabel.
  ///
  /// In en, this message translates to:
  /// **'Heritage (choose one)'**
  String get horHeritageLabel;

  /// No description provided for @horQ19TechniqueLabel.
  ///
  /// In en, this message translates to:
  /// **'Extra technique (school rank 1)'**
  String get horQ19TechniqueLabel;

  /// No description provided for @horCampaignTitleLine.
  ///
  /// In en, this message translates to:
  /// **'Campaign title: {title} — Status set to 40, stipend {stipend} koku per module.'**
  String horCampaignTitleLine(String title, int stipend);

  /// No description provided for @horInstallPack.
  ///
  /// In en, this message translates to:
  /// **'Install errata pack'**
  String get horInstallPack;

  /// No description provided for @horInstallPackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Copies the campaign\'s school erratas and equipment changes into your homebrew folder. They apply to all play until removed.'**
  String get horInstallPackSubtitle;

  /// No description provided for @horRemovePack.
  ///
  /// In en, this message translates to:
  /// **'Remove errata pack'**
  String get horRemovePack;

  /// No description provided for @horRemovePackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Removes only the entries the pack installed; your own homebrew is kept.'**
  String get horRemovePackSubtitle;

  /// No description provided for @horPackInstalledMsg.
  ///
  /// In en, this message translates to:
  /// **'HoR errata pack installed ({count} schools).'**
  String horPackInstalledMsg(int count);

  /// No description provided for @horPackRemovedMsg.
  ///
  /// In en, this message translates to:
  /// **'HoR errata pack removed.'**
  String get horPackRemovedMsg;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About Paper Blossoms'**
  String get aboutApp;

  /// No description provided for @aboutAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Version, credits, and licenses.'**
  String get aboutAppSubtitle;

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'A character generator for Legend of the Five Rings 5th Edition.'**
  String get aboutTagline;

  /// No description provided for @aboutPortNote.
  ///
  /// In en, this message translates to:
  /// **'A Flutter port of the original PaperBlossoms desktop application, by the same developer.'**
  String get aboutPortNote;

  /// No description provided for @aboutLegalese.
  ///
  /// In en, this message translates to:
  /// **'Fan-made and unaffiliated with Fantasy Flight Games, Edge Studio, or Asmodee. Legend of the Five Rings and all associated content are property of Fantasy Flight Games.'**
  String get aboutLegalese;

  /// No description provided for @importedDescriptions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Imported 1 description.} other{Imported {count} descriptions.}}'**
  String importedDescriptions(int count);

  /// No description provided for @exportedDescriptions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Exported 1 description.} other{Exported {count} descriptions.}}'**
  String exportedDescriptions(int count);

  /// No description provided for @couldNotReadDescriptionsFile.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read that file as descriptions JSON or CSV.'**
  String get couldNotReadDescriptionsFile;

  /// No description provided for @noDescriptionsToExport.
  ///
  /// In en, this message translates to:
  /// **'No descriptions to export.'**
  String get noDescriptionsToExport;

  /// No description provided for @exportDescriptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Export descriptions'**
  String get exportDescriptionsTitle;

  /// No description provided for @exportIncludeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Include empty entries'**
  String get exportIncludeEmpty;

  /// No description provided for @exportIncludeEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adds every describable entry with blank text, to fill in outside the app.'**
  String get exportIncludeEmptySubtitle;

  /// No description provided for @importedDescriptionsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Imported 1 description} other{Imported {count} descriptions}} (new: {added}, updated: {updated}).'**
  String importedDescriptionsSummary(int count, int added, int updated);

  /// No description provided for @noFilledDescriptionsInFile.
  ///
  /// In en, this message translates to:
  /// **'That file has no filled-in descriptions to import.'**
  String get noFilledDescriptionsInFile;

  /// No description provided for @unknownDescriptionNamesTitle.
  ///
  /// In en, this message translates to:
  /// **'Unknown names'**
  String get unknownDescriptionNamesTitle;

  /// No description provided for @unknownDescriptionNamesBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 imported entry matches no known name and won\'t appear in the app:} other{{count} imported entries match no known name and won\'t appear in the app:}}'**
  String unknownDescriptionNamesBody(int count);

  /// No description provided for @deleteAllDescriptions.
  ///
  /// In en, this message translates to:
  /// **'Delete all descriptions'**
  String get deleteAllDescriptions;

  /// No description provided for @deleteAllDescriptionsBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This deletes the description you entered.} other{This deletes all {count} descriptions you entered.}}'**
  String deleteAllDescriptionsBody(int count);

  /// No description provided for @tabCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get tabCharacter;

  /// No description provided for @tabBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get tabBackground;

  /// No description provided for @tabTraits.
  ///
  /// In en, this message translates to:
  /// **'Traits'**
  String get tabTraits;

  /// No description provided for @tabBonds.
  ///
  /// In en, this message translates to:
  /// **'Bonds'**
  String get tabBonds;

  /// No description provided for @tabTechniques.
  ///
  /// In en, this message translates to:
  /// **'Techniques'**
  String get tabTechniques;

  /// No description provided for @tabEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get tabEquipment;

  /// No description provided for @tabAdvancement.
  ///
  /// In en, this message translates to:
  /// **'Advancement'**
  String get tabAdvancement;

  /// No description provided for @unnamedSamurai.
  ///
  /// In en, this message translates to:
  /// **'Unnamed Samurai'**
  String get unnamedSamurai;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveUnsavedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Save (unsaved changes)'**
  String get saveUnsavedTooltip;

  /// No description provided for @exportTooltip.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportTooltip;

  /// No description provided for @printExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Print / export PDF sheet…'**
  String get printExportPdf;

  /// No description provided for @shareCharacterJson.
  ///
  /// In en, this message translates to:
  /// **'Share character JSON…'**
  String get shareCharacterJson;

  /// No description provided for @fullSkillTableOnSheet.
  ///
  /// In en, this message translates to:
  /// **'Full skill table on sheet'**
  String get fullSkillTableOnSheet;

  /// No description provided for @portraitOnSheet.
  ///
  /// In en, this message translates to:
  /// **'Portrait on sheet'**
  String get portraitOnSheet;

  /// No description provided for @unsavedChanges.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get unsavedChanges;

  /// No description provided for @saveBeforeClosing.
  ///
  /// In en, this message translates to:
  /// **'Save this character before closing?'**
  String get saveBeforeClosing;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @saveAndClose.
  ///
  /// In en, this message translates to:
  /// **'Save & close'**
  String get saveAndClose;

  /// No description provided for @characterExported.
  ///
  /// In en, this message translates to:
  /// **'Character exported.'**
  String get characterExported;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @familyLabel.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get familyLabel;

  /// No description provided for @noClan.
  ///
  /// In en, this message translates to:
  /// **'No clan'**
  String get noClan;

  /// No description provided for @noSchool.
  ///
  /// In en, this message translates to:
  /// **'No school'**
  String get noSchool;

  /// No description provided for @socialStandingSection.
  ///
  /// In en, this message translates to:
  /// **'Social Standing'**
  String get socialStandingSection;

  /// No description provided for @honor.
  ///
  /// In en, this message translates to:
  /// **'Honor'**
  String get honor;

  /// No description provided for @glory.
  ///
  /// In en, this message translates to:
  /// **'Glory'**
  String get glory;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @wealthSection.
  ///
  /// In en, this message translates to:
  /// **'Wealth'**
  String get wealthSection;

  /// No description provided for @koku.
  ///
  /// In en, this message translates to:
  /// **'Koku'**
  String get koku;

  /// No description provided for @bu.
  ///
  /// In en, this message translates to:
  /// **'Bu'**
  String get bu;

  /// No description provided for @zeni.
  ///
  /// In en, this message translates to:
  /// **'Zeni'**
  String get zeni;

  /// No description provided for @abilitiesSection.
  ///
  /// In en, this message translates to:
  /// **'Abilities'**
  String get abilitiesSection;

  /// No description provided for @noAbilitiesYet.
  ///
  /// In en, this message translates to:
  /// **'No abilities yet.'**
  String get noAbilitiesYet;

  /// No description provided for @ringsSection.
  ///
  /// In en, this message translates to:
  /// **'Rings'**
  String get ringsSection;

  /// No description provided for @derivedAttributesSection.
  ///
  /// In en, this message translates to:
  /// **'Derived Attributes'**
  String get derivedAttributesSection;

  /// No description provided for @endurance.
  ///
  /// In en, this message translates to:
  /// **'Endurance'**
  String get endurance;

  /// No description provided for @composure.
  ///
  /// In en, this message translates to:
  /// **'Composure'**
  String get composure;

  /// No description provided for @focusStat.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get focusStat;

  /// No description provided for @vigilance.
  ///
  /// In en, this message translates to:
  /// **'Vigilance'**
  String get vigilance;

  /// No description provided for @schoolRank.
  ///
  /// In en, this message translates to:
  /// **'School Rank'**
  String get schoolRank;

  /// No description provided for @fatigueStrifeSection.
  ///
  /// In en, this message translates to:
  /// **'Fatigue & Strife'**
  String get fatigueStrifeSection;

  /// No description provided for @fatigueOf.
  ///
  /// In en, this message translates to:
  /// **'Fatigue / {max}'**
  String fatigueOf(int max);

  /// No description provided for @strifeOf.
  ///
  /// In en, this message translates to:
  /// **'Strife / {max}'**
  String strifeOf(int max);

  /// No description provided for @clearAllFatigue.
  ///
  /// In en, this message translates to:
  /// **'Clear all fatigue'**
  String get clearAllFatigue;

  /// No description provided for @recover.
  ///
  /// In en, this message translates to:
  /// **'Recover'**
  String get recover;

  /// No description provided for @clearAllStrife.
  ///
  /// In en, this message translates to:
  /// **'Clear all strife'**
  String get clearAllStrife;

  /// No description provided for @unmask.
  ///
  /// In en, this message translates to:
  /// **'Unmask'**
  String get unmask;

  /// No description provided for @conditionsSection.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get conditionsSection;

  /// No description provided for @addCondition.
  ///
  /// In en, this message translates to:
  /// **'Add condition'**
  String get addCondition;

  /// No description provided for @noConditions.
  ///
  /// In en, this message translates to:
  /// **'No conditions.'**
  String get noConditions;

  /// No description provided for @incapacitatedRule.
  ///
  /// In en, this message translates to:
  /// **'Fatigue exceeds endurance: no actions requiring checks and no defending against damage.'**
  String get incapacitatedRule;

  /// No description provided for @compromisedRule.
  ///
  /// In en, this message translates to:
  /// **'Strife exceeds composure: cannot keep dice showing strife; vigilance counts as 1.'**
  String get compromisedRule;

  /// No description provided for @criticalStrike.
  ///
  /// In en, this message translates to:
  /// **'Critical strike…'**
  String get criticalStrike;

  /// No description provided for @skillsSection.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get skillsSection;

  /// No description provided for @heritageSection.
  ///
  /// In en, this message translates to:
  /// **'Heritage'**
  String get heritageSection;

  /// No description provided for @ninjoSection.
  ///
  /// In en, this message translates to:
  /// **'Ninjō (personal desire)'**
  String get ninjoSection;

  /// No description provided for @giriSection.
  ///
  /// In en, this message translates to:
  /// **'Giri (duty)'**
  String get giriSection;

  /// No description provided for @notesSection.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesSection;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @removedName.
  ///
  /// In en, this message translates to:
  /// **'Removed {name}'**
  String removedName(String name);

  /// No description provided for @unknownCustomSection.
  ///
  /// In en, this message translates to:
  /// **'Unknown (custom or missing data)'**
  String get unknownCustomSection;

  /// No description provided for @bondsSection.
  ///
  /// In en, this message translates to:
  /// **'Bonds'**
  String get bondsSection;

  /// No description provided for @addBond.
  ///
  /// In en, this message translates to:
  /// **'Add bond'**
  String get addBond;

  /// No description provided for @noBondsYet.
  ///
  /// In en, this message translates to:
  /// **'No bonds formed yet — tap + to add.'**
  String get noBondsYet;

  /// No description provided for @rankLabel.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get rankLabel;

  /// No description provided for @techniquesSection.
  ///
  /// In en, this message translates to:
  /// **'Techniques'**
  String get techniquesSection;

  /// No description provided for @noTechniquesYet.
  ///
  /// In en, this message translates to:
  /// **'No techniques known yet.'**
  String get noTechniquesYet;

  /// No description provided for @restrictionLabel.
  ///
  /// In en, this message translates to:
  /// **'Restriction: {restriction}'**
  String restrictionLabel(String restriction);

  /// No description provided for @customOrUnknownTechnique.
  ///
  /// In en, this message translates to:
  /// **'Custom or unknown technique'**
  String get customOrUnknownTechnique;

  /// No description provided for @weaponsSection.
  ///
  /// In en, this message translates to:
  /// **'Weapons'**
  String get weaponsSection;

  /// No description provided for @armorSection.
  ///
  /// In en, this message translates to:
  /// **'Armor'**
  String get armorSection;

  /// No description provided for @personalEffectsSection.
  ///
  /// In en, this message translates to:
  /// **'Personal Effects'**
  String get personalEffectsSection;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @noWeaponsYet.
  ///
  /// In en, this message translates to:
  /// **'No weapons yet — tap + to add.'**
  String get noWeaponsYet;

  /// No description provided for @noArmorYet.
  ///
  /// In en, this message translates to:
  /// **'No armor yet — tap + to add.'**
  String get noArmorYet;

  /// No description provided for @noPersonalEffectsYet.
  ///
  /// In en, this message translates to:
  /// **'No personal effects yet — tap + to add.'**
  String get noPersonalEffectsYet;

  /// No description provided for @gripStats.
  ///
  /// In en, this message translates to:
  /// **'{grip}: Range {min}-{max} · Dmg {damage} · Dls {deadliness}'**
  String gripStats(
    String grip,
    int min,
    int max,
    String damage,
    String deadliness,
  );

  /// No description provided for @armorStats.
  ///
  /// In en, this message translates to:
  /// **'Physical {physical} · Supernatural {supernatural}'**
  String armorStats(int physical, int supernatural);

  /// No description provided for @priceLine.
  ///
  /// In en, this message translates to:
  /// **'{price} {unit} · Rarity {rarity}'**
  String priceLine(int price, String unit, int rarity);

  /// No description provided for @colName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get colName;

  /// No description provided for @colCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get colCategory;

  /// No description provided for @colSkill.
  ///
  /// In en, this message translates to:
  /// **'Skill'**
  String get colSkill;

  /// No description provided for @colGrip.
  ///
  /// In en, this message translates to:
  /// **'Grip'**
  String get colGrip;

  /// No description provided for @colRange.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get colRange;

  /// No description provided for @colDamage.
  ///
  /// In en, this message translates to:
  /// **'Dmg'**
  String get colDamage;

  /// No description provided for @colDeadliness.
  ///
  /// In en, this message translates to:
  /// **'Dls'**
  String get colDeadliness;

  /// No description provided for @colQualities.
  ///
  /// In en, this message translates to:
  /// **'Qualities'**
  String get colQualities;

  /// No description provided for @colPhysical.
  ///
  /// In en, this message translates to:
  /// **'Physical'**
  String get colPhysical;

  /// No description provided for @colSupernatural.
  ///
  /// In en, this message translates to:
  /// **'Supernatural'**
  String get colSupernatural;

  /// No description provided for @addedAdvanceRankUp.
  ///
  /// In en, this message translates to:
  /// **'Added {name} — school rank is now {rank}!'**
  String addedAdvanceRankUp(String name, int rank);

  /// No description provided for @addedAdvance.
  ///
  /// In en, this message translates to:
  /// **'Added {name} — {cost} XP ({track})'**
  String addedAdvance(String name, int cost, String track);

  /// No description provided for @xpInRank.
  ///
  /// In en, this message translates to:
  /// **'XP in Rank'**
  String get xpInRank;

  /// No description provided for @xpSpentLabel.
  ///
  /// In en, this message translates to:
  /// **'XP Spent'**
  String get xpSpentLabel;

  /// No description provided for @noTitleInProgress.
  ///
  /// In en, this message translates to:
  /// **'No title in progress'**
  String get noTitleInProgress;

  /// No description provided for @currentTitleLine.
  ///
  /// In en, this message translates to:
  /// **'Current title: {title} — {xp} / {total} XP'**
  String currentTitleLine(String title, int xp, int total);

  /// No description provided for @curriculumSection.
  ///
  /// In en, this message translates to:
  /// **'Curriculum — {school}'**
  String curriculumSection(String school);

  /// No description provided for @noSchoolFallback.
  ///
  /// In en, this message translates to:
  /// **'no school'**
  String get noSchoolFallback;

  /// No description provided for @addAdvance.
  ///
  /// In en, this message translates to:
  /// **'Add advance'**
  String get addAdvance;

  /// No description provided for @noSchoolNoCurriculum.
  ///
  /// In en, this message translates to:
  /// **'No school chosen, so there is no curriculum.'**
  String get noSchoolNoCurriculum;

  /// No description provided for @currentLabel.
  ///
  /// In en, this message translates to:
  /// **'current'**
  String get currentLabel;

  /// No description provided for @skillRankLabel.
  ///
  /// In en, this message translates to:
  /// **'rank {rank}'**
  String skillRankLabel(int rank);

  /// No description provided for @specialAccess.
  ///
  /// In en, this message translates to:
  /// **'special access'**
  String get specialAccess;

  /// No description provided for @ranksRange.
  ///
  /// In en, this message translates to:
  /// **'ranks {min}-{max}'**
  String ranksRange(int min, int max);

  /// No description provided for @atRank5.
  ///
  /// In en, this message translates to:
  /// **'At rank 5'**
  String get atRank5;

  /// No description provided for @atRank6.
  ///
  /// In en, this message translates to:
  /// **'At rank 6'**
  String get atRank6;

  /// No description provided for @bonusCurriculumSection.
  ///
  /// In en, this message translates to:
  /// **'Bonus curriculum skills'**
  String get bonusCurriculumSection;

  /// No description provided for @addBonusCurriculumSkill.
  ///
  /// In en, this message translates to:
  /// **'Add bonus curriculum skill'**
  String get addBonusCurriculumSkill;

  /// No description provided for @bonusSkillLimitReached.
  ///
  /// In en, this message translates to:
  /// **'All picks for your school rank used'**
  String get bonusSkillLimitReached;

  /// No description provided for @bonusSkillsChosen.
  ///
  /// In en, this message translates to:
  /// **'{chosen} / {allowed} chosen'**
  String bonusSkillsChosen(int chosen, int allowed);

  /// No description provided for @noBonusSkillsYet.
  ///
  /// In en, this message translates to:
  /// **'No bonus skills chosen yet.'**
  String get noBonusSkillsYet;

  /// No description provided for @alreadyLearnedLabel.
  ///
  /// In en, this message translates to:
  /// **'Already learned'**
  String get alreadyLearnedLabel;

  /// No description provided for @buyThisAdvance.
  ///
  /// In en, this message translates to:
  /// **'Buy this advance'**
  String get buyThisAdvance;

  /// No description provided for @titlesSection.
  ///
  /// In en, this message translates to:
  /// **'Titles'**
  String get titlesSection;

  /// No description provided for @addTitle.
  ///
  /// In en, this message translates to:
  /// **'Add title'**
  String get addTitle;

  /// No description provided for @finishCurrentTitleFirst.
  ///
  /// In en, this message translates to:
  /// **'Finish the current title first'**
  String get finishCurrentTitleFirst;

  /// No description provided for @noTitlesYet.
  ///
  /// In en, this message translates to:
  /// **'No titles yet — tap + to add.'**
  String get noTitlesYet;

  /// No description provided for @inProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get inProgressLabel;

  /// No description provided for @completedWithAbility.
  ///
  /// In en, this message translates to:
  /// **'Completed — {ability}'**
  String completedWithAbility(String ability);

  /// No description provided for @maxRankLabel.
  ///
  /// In en, this message translates to:
  /// **'max rank {rank}'**
  String maxRankLabel(int rank);

  /// No description provided for @advancesTakenSection.
  ///
  /// In en, this message translates to:
  /// **'Advances Taken'**
  String get advancesTakenSection;

  /// No description provided for @noAdvancesYet.
  ///
  /// In en, this message translates to:
  /// **'No advances purchased yet — tap + or a curriculum entry.'**
  String get noAdvancesYet;

  /// No description provided for @advanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{type} · {track} · {cost} XP'**
  String advanceSubtitle(String type, String track, int cost);

  /// No description provided for @addAdvanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Advance'**
  String get addAdvanceTitle;

  /// No description provided for @advTypeSkill.
  ///
  /// In en, this message translates to:
  /// **'Skill'**
  String get advTypeSkill;

  /// No description provided for @advTypeRing.
  ///
  /// In en, this message translates to:
  /// **'Ring'**
  String get advTypeRing;

  /// No description provided for @advTypeTechnique.
  ///
  /// In en, this message translates to:
  /// **'Technique'**
  String get advTypeTechnique;

  /// No description provided for @advanceSection.
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get advanceSection;

  /// No description provided for @groupLabel.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get groupLabel;

  /// No description provided for @allGroups.
  ///
  /// In en, this message translates to:
  /// **'All groups'**
  String get allGroups;

  /// No description provided for @mahoWarning.
  ///
  /// In en, this message translates to:
  /// **'Mahō is forbidden. Learning it has consequences.'**
  String get mahoWarning;

  /// No description provided for @typeToFilter.
  ///
  /// In en, this message translates to:
  /// **'Type to filter'**
  String get typeToFilter;

  /// No description provided for @clearFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear filter'**
  String get clearFilter;

  /// No description provided for @techSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{subcategory} · Rank {rank} · {xp} XP'**
  String techSubtitle(String subcategory, int rank, int xp);

  /// No description provided for @ignoreRestrictions.
  ///
  /// In en, this message translates to:
  /// **'Ignore restrictions (rank, school access)'**
  String get ignoreRestrictions;

  /// No description provided for @trackSection.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get trackSection;

  /// No description provided for @trackCurriculumLabel.
  ///
  /// In en, this message translates to:
  /// **'Curriculum'**
  String get trackCurriculumLabel;

  /// No description provided for @trackTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get trackTitleLabel;

  /// No description provided for @trackFreeLabel.
  ///
  /// In en, this message translates to:
  /// **'Free (no XP cost)'**
  String get trackFreeLabel;

  /// No description provided for @reasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get reasonOptional;

  /// No description provided for @halfXpLabel.
  ///
  /// In en, this message translates to:
  /// **'Half XP (school/title discount)'**
  String get halfXpLabel;

  /// No description provided for @chooseAnAdvance.
  ///
  /// In en, this message translates to:
  /// **'Choose an advance.'**
  String get chooseAnAdvance;

  /// No description provided for @alreadyLearnedError.
  ///
  /// In en, this message translates to:
  /// **'\'{name}\' is already learned.'**
  String alreadyLearnedError(String name);

  /// No description provided for @costXp.
  ///
  /// In en, this message translates to:
  /// **'Cost: {cost} XP'**
  String costXp(int cost);

  /// No description provided for @addItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get addItemTitle;

  /// No description provided for @itemWeapon.
  ///
  /// In en, this message translates to:
  /// **'Weapon'**
  String get itemWeapon;

  /// No description provided for @itemArmor.
  ///
  /// In en, this message translates to:
  /// **'Armor'**
  String get itemArmor;

  /// No description provided for @itemPersonalEffect.
  ///
  /// In en, this message translates to:
  /// **'Personal Effect'**
  String get itemPersonalEffect;

  /// No description provided for @chooseWeapon.
  ///
  /// In en, this message translates to:
  /// **'Choose Weapon'**
  String get chooseWeapon;

  /// No description provided for @chooseArmor.
  ///
  /// In en, this message translates to:
  /// **'Choose Armor'**
  String get chooseArmor;

  /// No description provided for @choosePersonalEffect.
  ///
  /// In en, this message translates to:
  /// **'Choose Personal Effect'**
  String get choosePersonalEffect;

  /// No description provided for @weaponPickSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{category} · {skill} · Dmg {damage} · Dls {deadliness}'**
  String weaponPickSubtitle(
    String category,
    String skill,
    String damage,
    String deadliness,
  );

  /// No description provided for @chooseFromBook.
  ///
  /// In en, this message translates to:
  /// **'Choose from book…'**
  String get chooseFromBook;

  /// No description provided for @changeBaseItem.
  ///
  /// In en, this message translates to:
  /// **'Change base item…'**
  String get changeBaseItem;

  /// No description provided for @customItem.
  ///
  /// In en, this message translates to:
  /// **'Custom item'**
  String get customItem;

  /// No description provided for @detailsSection.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsSection;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceLabel;

  /// No description provided for @rarityLabel.
  ///
  /// In en, this message translates to:
  /// **'Rarity'**
  String get rarityLabel;

  /// No description provided for @qualitiesCommaSeparated.
  ///
  /// In en, this message translates to:
  /// **'Qualities (comma-separated)'**
  String get qualitiesCommaSeparated;

  /// No description provided for @addNGrips.
  ///
  /// In en, this message translates to:
  /// **'Add ({count} grips)'**
  String addNGrips(int count);

  /// No description provided for @gripEditorLabel.
  ///
  /// In en, this message translates to:
  /// **'Grip: {grip}'**
  String gripEditorLabel(String grip);

  /// No description provided for @minRange.
  ///
  /// In en, this message translates to:
  /// **'Min range'**
  String get minRange;

  /// No description provided for @maxRange.
  ///
  /// In en, this message translates to:
  /// **'Max range'**
  String get maxRange;

  /// No description provided for @damageLabel.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get damageLabel;

  /// No description provided for @deadlinessLabel.
  ///
  /// In en, this message translates to:
  /// **'Deadliness'**
  String get deadlinessLabel;

  /// No description provided for @addTrait.
  ///
  /// In en, this message translates to:
  /// **'Add Trait'**
  String get addTrait;

  /// No description provided for @addCategoryLower.
  ///
  /// In en, this message translates to:
  /// **'Add {category}'**
  String addCategoryLower(String category);

  /// No description provided for @addBondTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Bond'**
  String get addBondTitle;

  /// No description provided for @addTitleTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Title'**
  String get addTitleTitle;

  /// No description provided for @xpAmount.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP'**
  String xpAmount(int xp);

  /// No description provided for @criticalStrikeTitle.
  ///
  /// In en, this message translates to:
  /// **'Critical strike'**
  String get criticalStrikeTitle;

  /// No description provided for @severityLabel.
  ///
  /// In en, this message translates to:
  /// **'Severity (deadliness of the source)'**
  String get severityLabel;

  /// No description provided for @razorEdgedLabel.
  ///
  /// In en, this message translates to:
  /// **'Attack was Razor-Edged'**
  String get razorEdgedLabel;

  /// No description provided for @ringUsedToResist.
  ///
  /// In en, this message translates to:
  /// **'Ring used to resist'**
  String get ringUsedToResist;

  /// No description provided for @ringResistHelper.
  ///
  /// In en, this message translates to:
  /// **'Stance ring in a conflict, any in a narrative'**
  String get ringResistHelper;

  /// No description provided for @tnFitnessCheck.
  ///
  /// In en, this message translates to:
  /// **'TN 1 Fitness check succeeded'**
  String get tnFitnessCheck;

  /// No description provided for @rollOwnDice.
  ///
  /// In en, this message translates to:
  /// **'Roll your own dice; enter the result'**
  String get rollOwnDice;

  /// No description provided for @bonusSuccessesLabel.
  ///
  /// In en, this message translates to:
  /// **'Bonus successes (severity −1 each, on top of −1)'**
  String get bonusSuccessesLabel;

  /// No description provided for @finalSeverityLine.
  ///
  /// In en, this message translates to:
  /// **'Final severity {severity} — {band}'**
  String finalSeverityLine(int severity, String band);

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @chooseScarTitle.
  ///
  /// In en, this message translates to:
  /// **'{band}: choose a scar ({ring})'**
  String chooseScarTitle(String band, String ring);

  /// No description provided for @severityResult.
  ///
  /// In en, this message translates to:
  /// **'Severity {severity}: {band} — {effect}'**
  String severityResult(int severity, String band, String effect);

  /// No description provided for @rulesDescriptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rules Descriptions'**
  String get rulesDescriptionsTitle;

  /// No description provided for @shortDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Short description'**
  String get shortDescriptionLabel;

  /// No description provided for @fullDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Full description'**
  String get fullDescriptionLabel;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search…'**
  String get searchHint;

  /// No description provided for @withText.
  ///
  /// In en, this message translates to:
  /// **'With text'**
  String get withText;

  /// No description provided for @wizPart1.
  ///
  /// In en, this message translates to:
  /// **'Part 1: Clan and Family'**
  String get wizPart1;

  /// No description provided for @wizPart2.
  ///
  /// In en, this message translates to:
  /// **'Part 2: Role and School'**
  String get wizPart2;

  /// No description provided for @wizPart3.
  ///
  /// In en, this message translates to:
  /// **'Part 3: Honor and Glory'**
  String get wizPart3;

  /// No description provided for @wizPart4.
  ///
  /// In en, this message translates to:
  /// **'Part 4: Strengths and Weaknesses'**
  String get wizPart4;

  /// No description provided for @wizPart5.
  ///
  /// In en, this message translates to:
  /// **'Part 5: Personality and Behavior'**
  String get wizPart5;

  /// No description provided for @wizPart6.
  ///
  /// In en, this message translates to:
  /// **'Part 6: Ancestry and Family'**
  String get wizPart6;

  /// No description provided for @wizPart7.
  ///
  /// In en, this message translates to:
  /// **'Part 7: Death'**
  String get wizPart7;

  /// No description provided for @wizErrChooseClan.
  ///
  /// In en, this message translates to:
  /// **'Choose a clan (Question 1).'**
  String get wizErrChooseClan;

  /// No description provided for @wizErrChooseFamily.
  ///
  /// In en, this message translates to:
  /// **'Choose a family (Question 2).'**
  String get wizErrChooseFamily;

  /// No description provided for @wizErrChooseFamilyRing.
  ///
  /// In en, this message translates to:
  /// **'Choose your family ring increase.'**
  String get wizErrChooseFamilyRing;

  /// No description provided for @wizErrChooseRegion.
  ///
  /// In en, this message translates to:
  /// **'Choose a region (Question 1).'**
  String get wizErrChooseRegion;

  /// No description provided for @wizErrChooseUpbringing.
  ///
  /// In en, this message translates to:
  /// **'Choose an upbringing (Question 2).'**
  String get wizErrChooseUpbringing;

  /// No description provided for @wizErrChooseUpbringingRing.
  ///
  /// In en, this message translates to:
  /// **'Choose your upbringing ring increase.'**
  String get wizErrChooseUpbringingRing;

  /// No description provided for @wizErrChooseUpbringingSkill.
  ///
  /// In en, this message translates to:
  /// **'Choose upbringing skill {n}.'**
  String wizErrChooseUpbringingSkill(int n);

  /// No description provided for @wizErrChooseSchool.
  ///
  /// In en, this message translates to:
  /// **'Choose a school.'**
  String get wizErrChooseSchool;

  /// No description provided for @wizErrInsufficientSkills.
  ///
  /// In en, this message translates to:
  /// **'Insufficient skills selected.'**
  String get wizErrInsufficientSkills;

  /// No description provided for @wizErrSchoolRings.
  ///
  /// In en, this message translates to:
  /// **'Choose your school ring increases.'**
  String get wizErrSchoolRings;

  /// No description provided for @wizErrStandoutRing.
  ///
  /// In en, this message translates to:
  /// **'Choose your standout ring.'**
  String get wizErrStandoutRing;

  /// No description provided for @wizErrStartingTechniques.
  ///
  /// In en, this message translates to:
  /// **'Choose your starting techniques.'**
  String get wizErrStartingTechniques;

  /// No description provided for @wizErrQ7Option.
  ///
  /// In en, this message translates to:
  /// **'Choose an option for Question 7.'**
  String get wizErrQ7Option;

  /// No description provided for @wizErrQ7Skill.
  ///
  /// In en, this message translates to:
  /// **'Choose a skill for Question 7.'**
  String get wizErrQ7Skill;

  /// No description provided for @wizErrQ8Option.
  ///
  /// In en, this message translates to:
  /// **'Choose an option for Question 8.'**
  String get wizErrQ8Option;

  /// No description provided for @wizErrQ8Skill.
  ///
  /// In en, this message translates to:
  /// **'Choose a skill for Question 8.'**
  String get wizErrQ8Skill;

  /// No description provided for @wizErrQ8Item.
  ///
  /// In en, this message translates to:
  /// **'Choose an item for Question 8.'**
  String get wizErrQ8Item;

  /// No description provided for @wizErrDistinction.
  ///
  /// In en, this message translates to:
  /// **'Choose a distinction (Question 9).'**
  String get wizErrDistinction;

  /// No description provided for @wizErrAdversity.
  ///
  /// In en, this message translates to:
  /// **'Choose an adversity (Question 10).'**
  String get wizErrAdversity;

  /// No description provided for @wizErrPassion.
  ///
  /// In en, this message translates to:
  /// **'Choose a passion (Question 11).'**
  String get wizErrPassion;

  /// No description provided for @wizErrAnxiety.
  ///
  /// In en, this message translates to:
  /// **'Choose an anxiety (Question 12).'**
  String get wizErrAnxiety;

  /// No description provided for @wizErrQ13Option.
  ///
  /// In en, this message translates to:
  /// **'Choose an option for Question 13.'**
  String get wizErrQ13Option;

  /// No description provided for @wizErrQ13Advantage.
  ///
  /// In en, this message translates to:
  /// **'Choose an advantage for Question 13.'**
  String get wizErrQ13Advantage;

  /// No description provided for @wizErrQ13DisadvSkill.
  ///
  /// In en, this message translates to:
  /// **'Choose a disadvantage and skill for Question 13.'**
  String get wizErrQ13DisadvSkill;

  /// No description provided for @wizErrQ16Item.
  ///
  /// In en, this message translates to:
  /// **'Choose a memento item for Question 16.'**
  String get wizErrQ16Item;

  /// No description provided for @wizErrReplacementRings.
  ///
  /// In en, this message translates to:
  /// **'Please select replacement ring(s).'**
  String get wizErrReplacementRings;

  /// No description provided for @wizErrReplacementSkills.
  ///
  /// In en, this message translates to:
  /// **'Please select replacement skill(s).'**
  String get wizErrReplacementSkills;

  /// No description provided for @wizDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this character?'**
  String get wizDiscardTitle;

  /// No description provided for @wizDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'Your answers so far will be lost.'**
  String get wizDiscardBody;

  /// No description provided for @wizSummaryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Rings & skills so far'**
  String get wizSummaryTooltip;

  /// No description provided for @wizNoSkillsYet.
  ///
  /// In en, this message translates to:
  /// **'No skills yet.'**
  String get wizNoSkillsYet;

  /// No description provided for @wizStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {page} of {total}'**
  String wizStepOf(int page, int total);

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @characterTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Character type'**
  String get characterTypeLabel;

  /// No description provided for @wizQ1Clan.
  ///
  /// In en, this message translates to:
  /// **'1. What clan does your character belong to?'**
  String get wizQ1Clan;

  /// No description provided for @clanLabel.
  ///
  /// In en, this message translates to:
  /// **'Clan'**
  String get clanLabel;

  /// No description provided for @clanStatsLine.
  ///
  /// In en, this message translates to:
  /// **'+1 {ring} · +1 {skill} · Status {status} · {reference}'**
  String clanStatsLine(String ring, String skill, int status, String reference);

  /// No description provided for @wizQ2Family.
  ///
  /// In en, this message translates to:
  /// **'2. What family does your character belong to?'**
  String get wizQ2Family;

  /// No description provided for @familyStatsLine.
  ///
  /// In en, this message translates to:
  /// **'+1 {skills} · Glory {glory} · Wealth {wealth} koku'**
  String familyStatsLine(String skills, int glory, int wealth);

  /// No description provided for @familyRingIncrease.
  ///
  /// In en, this message translates to:
  /// **'Family ring increase'**
  String get familyRingIncrease;

  /// No description provided for @wizQ1Region.
  ///
  /// In en, this message translates to:
  /// **'1. Where does your character come from?'**
  String get wizQ1Region;

  /// No description provided for @regionLabel.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get regionLabel;

  /// No description provided for @wizQ2Upbringing.
  ///
  /// In en, this message translates to:
  /// **'2. What was your character\'s upbringing?'**
  String get wizQ2Upbringing;

  /// No description provided for @upbringingLabel.
  ///
  /// In en, this message translates to:
  /// **'Upbringing'**
  String get upbringingLabel;

  /// No description provided for @upbringingRingIncrease.
  ///
  /// In en, this message translates to:
  /// **'Upbringing ring increase'**
  String get upbringingRingIncrease;

  /// No description provided for @upbringingSkillN.
  ///
  /// In en, this message translates to:
  /// **'Upbringing skill {n}'**
  String upbringingSkillN(int n);

  /// No description provided for @wizQ3Samurai.
  ///
  /// In en, this message translates to:
  /// **'3. What is your school, and what roles does that school fall into?'**
  String get wizQ3Samurai;

  /// No description provided for @wizQ3Ronin.
  ///
  /// In en, this message translates to:
  /// **'3. What is your school, and what are its associated roles?'**
  String get wizQ3Ronin;

  /// No description provided for @showSchoolsOutsideClan.
  ///
  /// In en, this message translates to:
  /// **'Show schools outside my clan'**
  String get showSchoolsOutsideClan;

  /// No description provided for @schoolLabel.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get schoolLabel;

  /// No description provided for @schoolStatsLine.
  ///
  /// In en, this message translates to:
  /// **'{roles} · Honor {honor} · {reference}'**
  String schoolStatsLine(String roles, int honor, String reference);

  /// No description provided for @kitsuneImpersonate.
  ///
  /// In en, this message translates to:
  /// **'School to impersonate (outfit source)'**
  String get kitsuneImpersonate;

  /// No description provided for @additionalBurden.
  ///
  /// In en, this message translates to:
  /// **'Additional burden'**
  String get additionalBurden;

  /// No description provided for @chooseSchoolSkills.
  ///
  /// In en, this message translates to:
  /// **'Choose {size} school skills ({chosen} chosen)'**
  String chooseSchoolSkills(int size, int chosen);

  /// No description provided for @schoolRingIncreases.
  ///
  /// In en, this message translates to:
  /// **'School ring increases'**
  String get schoolRingIncreases;

  /// No description provided for @fixedRings.
  ///
  /// In en, this message translates to:
  /// **'Fixed: +1 {rings}'**
  String fixedRings(String rings);

  /// No description provided for @ringOfYourChoice.
  ///
  /// In en, this message translates to:
  /// **'Ring of your choice'**
  String get ringOfYourChoice;

  /// No description provided for @wizQ4Samurai.
  ///
  /// In en, this message translates to:
  /// **'4. How do you stand out within your school? (+1 ring)'**
  String get wizQ4Samurai;

  /// No description provided for @wizQ4Ronin.
  ///
  /// In en, this message translates to:
  /// **'4. What gets you in and out of trouble? (+1 ring)'**
  String get wizQ4Ronin;

  /// No description provided for @standoutRing.
  ///
  /// In en, this message translates to:
  /// **'Standout ring'**
  String get standoutRing;

  /// No description provided for @describeIt.
  ///
  /// In en, this message translates to:
  /// **'Describe it'**
  String get describeIt;

  /// No description provided for @startingTechniqueFixed.
  ///
  /// In en, this message translates to:
  /// **'Starting technique: {name}'**
  String startingTechniqueFixed(String name);

  /// No description provided for @chooseStartingTechnique.
  ///
  /// In en, this message translates to:
  /// **'Choose a starting technique'**
  String get chooseStartingTechnique;

  /// No description provided for @chooseTechniqueFrom.
  ///
  /// In en, this message translates to:
  /// **'Choose a starting technique: {group}'**
  String chooseTechniqueFrom(String group);

  /// No description provided for @startingOutfit.
  ///
  /// In en, this message translates to:
  /// **'Starting outfit'**
  String get startingOutfit;

  /// No description provided for @chooseAnItem.
  ///
  /// In en, this message translates to:
  /// **'Choose an item'**
  String get chooseAnItem;

  /// No description provided for @includedItems.
  ///
  /// In en, this message translates to:
  /// **'Included: {items}'**
  String includedItems(String items);

  /// No description provided for @wizQ5Samurai.
  ///
  /// In en, this message translates to:
  /// **'5. Who is your lord, and what is your duty to them? (Giri)'**
  String get wizQ5Samurai;

  /// No description provided for @wizQ5Ronin.
  ///
  /// In en, this message translates to:
  /// **'5. What is your past, and how does it affect you?'**
  String get wizQ5Ronin;

  /// No description provided for @answerLabel.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get answerLabel;

  /// No description provided for @wizQ6Samurai.
  ///
  /// In en, this message translates to:
  /// **'6. What do you long for, and how might this impede your duty? (Ninjō)'**
  String get wizQ6Samurai;

  /// No description provided for @wizQ6Ronin.
  ///
  /// In en, this message translates to:
  /// **'6. What do you long for, and how might your past impact your Ninjō?'**
  String get wizQ6Ronin;

  /// No description provided for @wizQ7Samurai.
  ///
  /// In en, this message translates to:
  /// **'7. What is your relationship with your clan?'**
  String get wizQ7Samurai;

  /// No description provided for @wizQ7Ronin.
  ///
  /// In en, this message translates to:
  /// **'7. What are you known for?'**
  String get wizQ7Ronin;

  /// No description provided for @q7Positive.
  ///
  /// In en, this message translates to:
  /// **'Positive (+5 Glory)'**
  String get q7Positive;

  /// No description provided for @q7Negative.
  ///
  /// In en, this message translates to:
  /// **'Negative (+1 rank in a skill you do not have)'**
  String get q7Negative;

  /// No description provided for @wizQ8.
  ///
  /// In en, this message translates to:
  /// **'8. What do you think of Bushidō?'**
  String get wizQ8;

  /// No description provided for @q8Pos.
  ///
  /// In en, this message translates to:
  /// **'Staunch orthodox belief (+10 Honor)'**
  String get q8Pos;

  /// No description provided for @q8Mid.
  ///
  /// In en, this message translates to:
  /// **'Pragmatic survivor (one item of rarity 5 or lower)'**
  String get q8Mid;

  /// No description provided for @q8Neg.
  ///
  /// In en, this message translates to:
  /// **'Diverges from common beliefs (+1 skill rank)'**
  String get q8Neg;

  /// No description provided for @itemLabel.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get itemLabel;

  /// No description provided for @wizQ9.
  ///
  /// In en, this message translates to:
  /// **'9. What is your greatest accomplishment so far? (Distinction)'**
  String get wizQ9;

  /// No description provided for @distinctionLabel.
  ///
  /// In en, this message translates to:
  /// **'Distinction'**
  String get distinctionLabel;

  /// No description provided for @wizQ10.
  ///
  /// In en, this message translates to:
  /// **'10. What holds your character back? (Adversity)'**
  String get wizQ10;

  /// No description provided for @adversityLabel.
  ///
  /// In en, this message translates to:
  /// **'Adversity'**
  String get adversityLabel;

  /// No description provided for @wizQ11.
  ///
  /// In en, this message translates to:
  /// **'11. What activity makes you feel at peace? (Passion)'**
  String get wizQ11;

  /// No description provided for @passionLabel.
  ///
  /// In en, this message translates to:
  /// **'Passion'**
  String get passionLabel;

  /// No description provided for @wizQ12.
  ///
  /// In en, this message translates to:
  /// **'12. What concern or fear keeps you up at night? (Anxiety)'**
  String get wizQ12;

  /// No description provided for @anxietyLabel.
  ///
  /// In en, this message translates to:
  /// **'Anxiety'**
  String get anxietyLabel;

  /// No description provided for @wizQ13.
  ///
  /// In en, this message translates to:
  /// **'13. Who is the person you trust most, and what is the nature of the relationship?'**
  String get wizQ13;

  /// No description provided for @q13GainAdvantage.
  ///
  /// In en, this message translates to:
  /// **'Gain an advantage'**
  String get q13GainAdvantage;

  /// No description provided for @q13GainDisadvantage.
  ///
  /// In en, this message translates to:
  /// **'Gain a disadvantage and +1 skill rank'**
  String get q13GainDisadvantage;

  /// No description provided for @advantageLabel.
  ///
  /// In en, this message translates to:
  /// **'Advantage'**
  String get advantageLabel;

  /// No description provided for @disadvantageLabel.
  ///
  /// In en, this message translates to:
  /// **'Disadvantage'**
  String get disadvantageLabel;

  /// No description provided for @describeRelationship.
  ///
  /// In en, this message translates to:
  /// **'Describe the relationship'**
  String get describeRelationship;

  /// No description provided for @wizQ14Samurai.
  ///
  /// In en, this message translates to:
  /// **'14. What do people notice first upon encountering you?'**
  String get wizQ14Samurai;

  /// No description provided for @wizQ14Ronin.
  ///
  /// In en, this message translates to:
  /// **'14. What is your character\'s most prized possession?'**
  String get wizQ14Ronin;

  /// No description provided for @possessionRarity5.
  ///
  /// In en, this message translates to:
  /// **'Possession (rarity 5 or lower)'**
  String get possessionRarity5;

  /// No description provided for @wizQ15.
  ///
  /// In en, this message translates to:
  /// **'15. How do you react to stressful situations?'**
  String get wizQ15;

  /// No description provided for @wizQ16Samurai.
  ///
  /// In en, this message translates to:
  /// **'16. What are your preexisting relationships with other clans, families, organizations, and traditions?'**
  String get wizQ16Samurai;

  /// No description provided for @wizQ16Ronin.
  ///
  /// In en, this message translates to:
  /// **'16. What are your relationships to your family, the clans, peasants, and others?'**
  String get wizQ16Ronin;

  /// No description provided for @mementoRarity7.
  ///
  /// In en, this message translates to:
  /// **'Memento item (rarity 7 or lower)'**
  String get mementoRarity7;

  /// No description provided for @describeThem.
  ///
  /// In en, this message translates to:
  /// **'Describe them'**
  String get describeThem;

  /// No description provided for @wizQ17Parents.
  ///
  /// In en, this message translates to:
  /// **'17. How would your parents describe you? (+1 skill rank)'**
  String get wizQ17Parents;

  /// No description provided for @wizQ17Raised.
  ///
  /// In en, this message translates to:
  /// **'18. Who raised you? (+1 skill rank)'**
  String get wizQ17Raised;

  /// No description provided for @wizQ17Bond.
  ///
  /// In en, this message translates to:
  /// **'17. With whom do you share a bond?'**
  String get wizQ17Bond;

  /// No description provided for @bondLabel.
  ///
  /// In en, this message translates to:
  /// **'Bond'**
  String get bondLabel;

  /// No description provided for @wizQ18Ancestry.
  ///
  /// In en, this message translates to:
  /// **'18. What is your duty to your family, and who among your ancestors do you exemplify?'**
  String get wizQ18Ancestry;

  /// No description provided for @heritageTable.
  ///
  /// In en, this message translates to:
  /// **'Heritage table'**
  String get heritageTable;

  /// No description provided for @ancestorN.
  ///
  /// In en, this message translates to:
  /// **'Ancestor {n}'**
  String ancestorN(int n);

  /// No description provided for @rollTooltip.
  ///
  /// In en, this message translates to:
  /// **'Roll (1d10)'**
  String get rollTooltip;

  /// No description provided for @heritageHeader.
  ///
  /// In en, this message translates to:
  /// **'Heritage: {name}'**
  String heritageHeader(String name);

  /// No description provided for @grantedLabel.
  ///
  /// In en, this message translates to:
  /// **'Granted: {name}'**
  String grantedLabel(String name);

  /// No description provided for @bonusSkill.
  ///
  /// In en, this message translates to:
  /// **'Bonus skill'**
  String get bonusSkill;

  /// No description provided for @traitGained.
  ///
  /// In en, this message translates to:
  /// **'Trait gained'**
  String get traitGained;

  /// No description provided for @heirloomCategory.
  ///
  /// In en, this message translates to:
  /// **'Heirloom category'**
  String get heirloomCategory;

  /// No description provided for @lostHeirloomCategory.
  ///
  /// In en, this message translates to:
  /// **'Lost heirloom category'**
  String get lostHeirloomCategory;

  /// No description provided for @techniqueGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Technique group'**
  String get techniqueGroupLabel;

  /// No description provided for @effectLabel.
  ///
  /// In en, this message translates to:
  /// **'Effect'**
  String get effectLabel;

  /// No description provided for @giftLabel.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get giftLabel;

  /// No description provided for @ringToRaise.
  ///
  /// In en, this message translates to:
  /// **'Ring to raise'**
  String get ringToRaise;

  /// No description provided for @ringToLower.
  ///
  /// In en, this message translates to:
  /// **'Ring to lower'**
  String get ringToLower;

  /// No description provided for @qualityYourChoice.
  ///
  /// In en, this message translates to:
  /// **'Quality (your choice)'**
  String get qualityYourChoice;

  /// No description provided for @qualityGmChoice.
  ///
  /// In en, this message translates to:
  /// **'Quality (GM\'s choice)'**
  String get qualityGmChoice;

  /// No description provided for @wizQ19.
  ///
  /// In en, this message translates to:
  /// **'19. What is your name?'**
  String get wizQ19;

  /// No description provided for @personalNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Personal name'**
  String get personalNameLabel;

  /// No description provided for @wizQ20.
  ///
  /// In en, this message translates to:
  /// **'20. How should your character die?'**
  String get wizQ20;

  /// No description provided for @answerOptional.
  ///
  /// In en, this message translates to:
  /// **'Answer (optional)'**
  String get answerOptional;

  /// No description provided for @ringOverflowMsg.
  ///
  /// In en, this message translates to:
  /// **'A ring exceeds the creation cap of 3. Choose {n} replacement ring(s):'**
  String ringOverflowMsg(int n);

  /// No description provided for @skillOverflowMsg.
  ///
  /// In en, this message translates to:
  /// **'A skill exceeds the creation cap of 3. Choose {n} replacement skill(s):'**
  String skillOverflowMsg(int n);

  /// No description provided for @replacementRingN.
  ///
  /// In en, this message translates to:
  /// **'Replacement ring {n}'**
  String replacementRingN(int n);

  /// No description provided for @replacementSkillN.
  ///
  /// In en, this message translates to:
  /// **'Replacement skill {n}'**
  String replacementSkillN(int n);

  /// No description provided for @readyHeader.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get readyHeader;

  /// No description provided for @finishCreates.
  ///
  /// In en, this message translates to:
  /// **'Finish creates the character and opens the editor.'**
  String get finishCreates;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @tapToTypeValue.
  ///
  /// In en, this message translates to:
  /// **'Tap to type a value'**
  String get tapToTypeValue;

  /// No description provided for @unlockIdentityTooltip.
  ///
  /// In en, this message translates to:
  /// **'Unlock name, family, ninjō, and giri'**
  String get unlockIdentityTooltip;

  /// No description provided for @lockIdentityTooltip.
  ///
  /// In en, this message translates to:
  /// **'Lock name, family, ninjō, and giri'**
  String get lockIdentityTooltip;

  /// No description provided for @changePortraitTooltip.
  ///
  /// In en, this message translates to:
  /// **'Tap to change portrait, long-press to remove'**
  String get changePortraitTooltip;

  /// No description provided for @addPortraitTooltip.
  ///
  /// In en, this message translates to:
  /// **'Tap to add a portrait'**
  String get addPortraitTooltip;

  /// No description provided for @pdfFatigueStrifeConditions.
  ///
  /// In en, this message translates to:
  /// **'Fatigue, Strife & Conditions'**
  String get pdfFatigueStrifeConditions;

  /// No description provided for @pdfWealthProgress.
  ///
  /// In en, this message translates to:
  /// **'Wealth & Progress'**
  String get pdfWealthProgress;

  /// No description provided for @pdfWealthLine.
  ///
  /// In en, this message translates to:
  /// **'Wealth: {koku} koku, {bu} bu, {zeni} zeni    ·    XP: {spent} spent / {total} total    ·    XP in rank: {inRank}'**
  String pdfWealthLine(
    int koku,
    int bu,
    int zeni,
    int spent,
    int total,
    int inRank,
  );

  /// No description provided for @pdfTitlePart.
  ///
  /// In en, this message translates to:
  /// **'    ·    Title: {title} ({xp} XP)'**
  String pdfTitlePart(String title, int xp);

  /// No description provided for @pdfTraitsHeader.
  ///
  /// In en, this message translates to:
  /// **'Distinctions & Adversities'**
  String get pdfTraitsHeader;

  /// No description provided for @sheetStyleTitle.
  ///
  /// In en, this message translates to:
  /// **'Character sheet style'**
  String get sheetStyleTitle;

  /// No description provided for @sheetStyleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Layout used when printing or exporting the PDF sheet.'**
  String get sheetStyleSubtitle;

  /// No description provided for @sheetStyleMinimalist.
  ///
  /// In en, this message translates to:
  /// **'Minimalist'**
  String get sheetStyleMinimalist;

  /// No description provided for @sheetStyleStructured.
  ///
  /// In en, this message translates to:
  /// **'Structured'**
  String get sheetStyleStructured;

  /// No description provided for @pdfPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} / {total}'**
  String pdfPageOf(int page, int total);

  /// No description provided for @pdfVoidPoints.
  ///
  /// In en, this message translates to:
  /// **'Void Points'**
  String get pdfVoidPoints;

  /// No description provided for @pdfOverflow.
  ///
  /// In en, this message translates to:
  /// **'Overflow'**
  String get pdfOverflow;

  /// No description provided for @pdfApproaches.
  ///
  /// In en, this message translates to:
  /// **'Approaches'**
  String get pdfApproaches;

  /// No description provided for @pdfApproachArtisan.
  ///
  /// In en, this message translates to:
  /// **'Artisan'**
  String get pdfApproachArtisan;

  /// No description provided for @pdfApproachSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get pdfApproachSocial;

  /// No description provided for @pdfApproachScholar.
  ///
  /// In en, this message translates to:
  /// **'Scholar'**
  String get pdfApproachScholar;

  /// No description provided for @pdfApproachMartial.
  ///
  /// In en, this message translates to:
  /// **'Martial'**
  String get pdfApproachMartial;

  /// No description provided for @pdfApproachTrade.
  ///
  /// In en, this message translates to:
  /// **'Trade'**
  String get pdfApproachTrade;

  /// No description provided for @pdfApproachArtisanAir.
  ///
  /// In en, this message translates to:
  /// **'Refine'**
  String get pdfApproachArtisanAir;

  /// No description provided for @pdfApproachArtisanEarth.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get pdfApproachArtisanEarth;

  /// No description provided for @pdfApproachArtisanFire.
  ///
  /// In en, this message translates to:
  /// **'Invent'**
  String get pdfApproachArtisanFire;

  /// No description provided for @pdfApproachArtisanWater.
  ///
  /// In en, this message translates to:
  /// **'Adapt'**
  String get pdfApproachArtisanWater;

  /// No description provided for @pdfApproachArtisanVoid.
  ///
  /// In en, this message translates to:
  /// **'Attune'**
  String get pdfApproachArtisanVoid;

  /// No description provided for @pdfApproachSocialAir.
  ///
  /// In en, this message translates to:
  /// **'Trick'**
  String get pdfApproachSocialAir;

  /// No description provided for @pdfApproachSocialEarth.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get pdfApproachSocialEarth;

  /// No description provided for @pdfApproachSocialFire.
  ///
  /// In en, this message translates to:
  /// **'Incite'**
  String get pdfApproachSocialFire;

  /// No description provided for @pdfApproachSocialWater.
  ///
  /// In en, this message translates to:
  /// **'Charm'**
  String get pdfApproachSocialWater;

  /// No description provided for @pdfApproachSocialVoid.
  ///
  /// In en, this message translates to:
  /// **'Enlighten'**
  String get pdfApproachSocialVoid;

  /// No description provided for @pdfApproachScholarAir.
  ///
  /// In en, this message translates to:
  /// **'Theorize'**
  String get pdfApproachScholarAir;

  /// No description provided for @pdfApproachScholarEarth.
  ///
  /// In en, this message translates to:
  /// **'Recall'**
  String get pdfApproachScholarEarth;

  /// No description provided for @pdfApproachScholarFire.
  ///
  /// In en, this message translates to:
  /// **'Innovate'**
  String get pdfApproachScholarFire;

  /// No description provided for @pdfApproachScholarWater.
  ///
  /// In en, this message translates to:
  /// **'Survey'**
  String get pdfApproachScholarWater;

  /// No description provided for @pdfApproachScholarVoid.
  ///
  /// In en, this message translates to:
  /// **'Sense'**
  String get pdfApproachScholarVoid;

  /// No description provided for @pdfApproachMartialAir.
  ///
  /// In en, this message translates to:
  /// **'Feint'**
  String get pdfApproachMartialAir;

  /// No description provided for @pdfApproachMartialEarth.
  ///
  /// In en, this message translates to:
  /// **'Withstand'**
  String get pdfApproachMartialEarth;

  /// No description provided for @pdfApproachMartialFire.
  ///
  /// In en, this message translates to:
  /// **'Overwhelm'**
  String get pdfApproachMartialFire;

  /// No description provided for @pdfApproachMartialWater.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get pdfApproachMartialWater;

  /// No description provided for @pdfApproachMartialVoid.
  ///
  /// In en, this message translates to:
  /// **'Sacrifice'**
  String get pdfApproachMartialVoid;

  /// No description provided for @pdfApproachTradeAir.
  ///
  /// In en, this message translates to:
  /// **'Con'**
  String get pdfApproachTradeAir;

  /// No description provided for @pdfApproachTradeEarth.
  ///
  /// In en, this message translates to:
  /// **'Produce'**
  String get pdfApproachTradeEarth;

  /// No description provided for @pdfApproachTradeFire.
  ///
  /// In en, this message translates to:
  /// **'Rush'**
  String get pdfApproachTradeFire;

  /// No description provided for @pdfApproachTradeWater.
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get pdfApproachTradeWater;

  /// No description provided for @pdfApproachTradeVoid.
  ///
  /// In en, this message translates to:
  /// **'Subsist'**
  String get pdfApproachTradeVoid;

  /// No description provided for @pdfStancesHeader.
  ///
  /// In en, this message translates to:
  /// **'Conflict Quick Reference: Stances'**
  String get pdfStancesHeader;

  /// No description provided for @colStance.
  ///
  /// In en, this message translates to:
  /// **'Stance'**
  String get colStance;

  /// No description provided for @colEffect.
  ///
  /// In en, this message translates to:
  /// **'Effect'**
  String get colEffect;

  /// No description provided for @pdfStanceAir.
  ///
  /// In en, this message translates to:
  /// **'Attack and Scheme action checks targeting you increase their TN by 1.'**
  String get pdfStanceAir;

  /// No description provided for @pdfStanceEarth.
  ///
  /// In en, this message translates to:
  /// **'Opponents cannot spend Opportunity on Attack and Scheme action checks targeting you to inflict critical strikes or conditions.'**
  String get pdfStanceEarth;

  /// No description provided for @pdfStanceFire.
  ///
  /// In en, this message translates to:
  /// **'When you succeed on a check, gain one additional bonus success.'**
  String get pdfStanceFire;

  /// No description provided for @pdfStanceWater.
  ///
  /// In en, this message translates to:
  /// **'Once per turn, you may perform one additional Move or Support action that does not require a check.'**
  String get pdfStanceWater;

  /// No description provided for @pdfStanceVoid.
  ///
  /// In en, this message translates to:
  /// **'You do not receive strife from strife symbols on your checks.'**
  String get pdfStanceVoid;

  /// No description provided for @pdfOtherCategory.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get pdfOtherCategory;

  /// No description provided for @pdfXpTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'XP Total'**
  String get pdfXpTotalLabel;

  /// No description provided for @pdfTitleBox.
  ///
  /// In en, this message translates to:
  /// **'Title: {title} ({xp} XP)'**
  String pdfTitleBox(String title, int xp);

  /// No description provided for @colAbility.
  ///
  /// In en, this message translates to:
  /// **'Ability'**
  String get colAbility;

  /// No description provided for @ninjoHeader.
  ///
  /// In en, this message translates to:
  /// **'Ninjō'**
  String get ninjoHeader;

  /// No description provided for @giriHeader.
  ///
  /// In en, this message translates to:
  /// **'Giri'**
  String get giriHeader;

  /// No description provided for @customSchools.
  ///
  /// In en, this message translates to:
  /// **'Custom schools'**
  String get customSchools;

  /// No description provided for @customSchoolsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Build your own school with the Path of Waves rules (p. 76) and manage homebrew schools.'**
  String get customSchoolsSubtitle;

  /// No description provided for @homebrewFolderIos.
  ///
  /// In en, this message translates to:
  /// **'The paperblossoms folder is visible in the Files app (On My iPhone/iPad). Drop JSON files named like the bundled data there; they merge on launch.'**
  String get homebrewFolderIos;

  /// No description provided for @homebrewFolderAndroid.
  ///
  /// In en, this message translates to:
  /// **'Homebrew is managed in-app on Android; use the school builder and its import/export.'**
  String get homebrewFolderAndroid;

  /// No description provided for @sbStep1.
  ///
  /// In en, this message translates to:
  /// **'Step 1: School Role'**
  String get sbStep1;

  /// No description provided for @sbStep2.
  ///
  /// In en, this message translates to:
  /// **'Step 2: Affiliation & Summary'**
  String get sbStep2;

  /// No description provided for @sbStep3.
  ///
  /// In en, this message translates to:
  /// **'Step 3: School Ability'**
  String get sbStep3;

  /// No description provided for @sbStep4.
  ///
  /// In en, this message translates to:
  /// **'Step 4: Ring Increases'**
  String get sbStep4;

  /// No description provided for @sbStep5.
  ///
  /// In en, this message translates to:
  /// **'Step 5: Starting Skills'**
  String get sbStep5;

  /// No description provided for @sbStep6.
  ///
  /// In en, this message translates to:
  /// **'Step 6: Techniques'**
  String get sbStep6;

  /// No description provided for @sbStep7.
  ///
  /// In en, this message translates to:
  /// **'Step 7: Curriculum & Mastery'**
  String get sbStep7;

  /// No description provided for @sbStep8.
  ///
  /// In en, this message translates to:
  /// **'Step 8: Starting Outfit'**
  String get sbStep8;

  /// No description provided for @sbStep9.
  ///
  /// In en, this message translates to:
  /// **'Step 9: Name & Save'**
  String get sbStep9;

  /// No description provided for @sbSaveSchool.
  ///
  /// In en, this message translates to:
  /// **'Save school'**
  String get sbSaveSchool;

  /// No description provided for @sbSaveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get sbSaveAnyway;

  /// No description provided for @sbUnnamedSchool.
  ///
  /// In en, this message translates to:
  /// **'(unnamed school)'**
  String get sbUnnamedSchool;

  /// No description provided for @sbDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this school?'**
  String get sbDiscardTitle;

  /// No description provided for @sbDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'Your answers so far will be lost.'**
  String get sbDiscardBody;

  /// No description provided for @sbErrChooseRole.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one role.'**
  String get sbErrChooseRole;

  /// No description provided for @sbErrAbilityName.
  ///
  /// In en, this message translates to:
  /// **'Name the school ability.'**
  String get sbErrAbilityName;

  /// No description provided for @sbErrRings.
  ///
  /// In en, this message translates to:
  /// **'Choose both ring increases.'**
  String get sbErrRings;

  /// No description provided for @sbErrNoSkills.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one skill.'**
  String get sbErrNoSkills;

  /// No description provided for @sbErrSkillPicks.
  ///
  /// In en, this message translates to:
  /// **'The school must offer at least as many skills as the {picks} a player picks.'**
  String sbErrSkillPicks(int picks);

  /// No description provided for @sbWarnSkillCount.
  ///
  /// In en, this message translates to:
  /// **'The book\'s recipe for this role is {count} skills (Table 2–7).'**
  String sbWarnSkillCount(int count);

  /// No description provided for @sbErrDirectiveAlone.
  ///
  /// In en, this message translates to:
  /// **'A “Rarity … or Lower” choice must be the only option in its row, or character creation would silently skip it.'**
  String get sbErrDirectiveAlone;

  /// No description provided for @sbAffiliationNone.
  ///
  /// In en, this message translates to:
  /// **'None (unaffiliated)'**
  String get sbAffiliationNone;

  /// No description provided for @sbAffiliationCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get sbAffiliationCustom;

  /// No description provided for @sbErrCategory.
  ///
  /// In en, this message translates to:
  /// **'Open at least one technique category.'**
  String get sbErrCategory;

  /// No description provided for @sbErrChoiceSet.
  ///
  /// In en, this message translates to:
  /// **'Every choice row needs options, and at least as many options as picks.'**
  String get sbErrChoiceSet;

  /// No description provided for @sbErrCurriculumIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Fill every advance in ranks 1–5 (rank {rank} has empty slots).'**
  String sbErrCurriculumIncomplete(int rank);

  /// No description provided for @sbErrMasteryName.
  ///
  /// In en, this message translates to:
  /// **'Name the mastery ability.'**
  String get sbErrMasteryName;

  /// No description provided for @sbErrName.
  ///
  /// In en, this message translates to:
  /// **'Name the school.'**
  String get sbErrName;

  /// No description provided for @sbOverrideBundledTitle.
  ///
  /// In en, this message translates to:
  /// **'Override official school?'**
  String get sbOverrideBundledTitle;

  /// No description provided for @sbOverrideBundledBody.
  ///
  /// In en, this message translates to:
  /// **'“{name}” matches an official school; your homebrew version will replace it until deleted.'**
  String sbOverrideBundledBody(String name);

  /// No description provided for @sbOverwriteHomebrewTitle.
  ///
  /// In en, this message translates to:
  /// **'Overwrite homebrew school?'**
  String get sbOverwriteHomebrewTitle;

  /// No description provided for @sbOverwriteHomebrewBody.
  ///
  /// In en, this message translates to:
  /// **'A homebrew school named “{name}” already exists.'**
  String sbOverwriteHomebrewBody(String name);

  /// No description provided for @sbRolesQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which role or roles does the school embody?'**
  String get sbRolesQuestion;

  /// No description provided for @sbRolesHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose one or two roles (up to three for a complex school). The primary role drives the suggested tables that prefill later steps.'**
  String get sbRolesHelp;

  /// No description provided for @sbWarnThreeRoles.
  ///
  /// In en, this message translates to:
  /// **'The book recommends at most two roles.'**
  String get sbWarnThreeRoles;

  /// No description provided for @sbRolesOrder.
  ///
  /// In en, this message translates to:
  /// **'Role order'**
  String get sbRolesOrder;

  /// No description provided for @sbPrimaryRole.
  ///
  /// In en, this message translates to:
  /// **'Primary role'**
  String get sbPrimaryRole;

  /// No description provided for @sbMakePrimary.
  ///
  /// In en, this message translates to:
  /// **'Make primary'**
  String get sbMakePrimary;

  /// No description provided for @sbAffiliationQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which clan or faction is the school associated with?'**
  String get sbAffiliationQuestion;

  /// No description provided for @sbCustomAffiliationLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom affiliation'**
  String get sbCustomAffiliationLabel;

  /// No description provided for @sbNoteRonin.
  ///
  /// In en, this message translates to:
  /// **'A Rōnin school appears for rōnin and peasant characters in the New Character wizard.'**
  String get sbNoteRonin;

  /// No description provided for @sbNoteNoAffiliation.
  ///
  /// In en, this message translates to:
  /// **'An unaffiliated school is only reachable via the “any school” checkbox in the New Character wizard.'**
  String get sbNoteNoAffiliation;

  /// No description provided for @sbNoteCustomAffiliation.
  ///
  /// In en, this message translates to:
  /// **'A custom faction matches no clan or region, so the school is only reachable via the “any school” checkbox in the New Character wizard.'**
  String get sbNoteCustomAffiliation;

  /// No description provided for @sbSummaryHeader.
  ///
  /// In en, this message translates to:
  /// **'School summary'**
  String get sbSummaryHeader;

  /// No description provided for @sbSummaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Summary (the book asks for 3–5 sentences)'**
  String get sbSummaryLabel;

  /// No description provided for @sbSummaryShortLabel.
  ///
  /// In en, this message translates to:
  /// **'One-line summary (shown under the school in dropdowns)'**
  String get sbSummaryShortLabel;

  /// No description provided for @sbWarnNoSummary.
  ///
  /// In en, this message translates to:
  /// **'No summary yet — the book asks for a 3–5 sentence selling point.'**
  String get sbWarnNoSummary;

  /// No description provided for @sbAbilityQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is the school ability?'**
  String get sbAbilityQuestion;

  /// No description provided for @sbAbilityHelp.
  ///
  /// In en, this message translates to:
  /// **'The ability must scale with school rank. Start from a generic template (Table 2–4) or invent your own; the rules text is stored as your own description, like the descriptions editor.'**
  String get sbAbilityHelp;

  /// No description provided for @sbAbilityTemplate.
  ///
  /// In en, this message translates to:
  /// **'Start from a template (Table 2–4)'**
  String get sbAbilityTemplate;

  /// No description provided for @sbSeeBook.
  ///
  /// In en, this message translates to:
  /// **'Template text from Path of Waves p. {page} filled in below — edit freely.'**
  String sbSeeBook(String page);

  /// No description provided for @sbAbilityName.
  ///
  /// In en, this message translates to:
  /// **'School ability name'**
  String get sbAbilityName;

  /// No description provided for @sbAbilityText.
  ///
  /// In en, this message translates to:
  /// **'School ability rules text'**
  String get sbAbilityText;

  /// No description provided for @sbWarnNoAbilityText.
  ///
  /// In en, this message translates to:
  /// **'No rules text entered; you can add it later in the descriptions editor.'**
  String get sbWarnNoAbilityText;

  /// No description provided for @sbShortDescLabel.
  ///
  /// In en, this message translates to:
  /// **'Short description (one line)'**
  String get sbShortDescLabel;

  /// No description provided for @sbRingsQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which two rings does the school increase?'**
  String get sbRingsQuestion;

  /// No description provided for @sbHintFirstRing.
  ///
  /// In en, this message translates to:
  /// **'{role} schools usually take their first increase in {rings} (Table 2–5).'**
  String sbHintFirstRing(String role, String rings);

  /// No description provided for @sbHintShugenjaRing.
  ///
  /// In en, this message translates to:
  /// **'Shugenja schools usually raise the element the school is attuned to (Table 2–5).'**
  String get sbHintShugenjaRing;

  /// No description provided for @sbRing1.
  ///
  /// In en, this message translates to:
  /// **'First ring increase'**
  String get sbRing1;

  /// No description provided for @sbRing2.
  ///
  /// In en, this message translates to:
  /// **'Second ring increase'**
  String get sbRing2;

  /// No description provided for @sbWarnDoubledRing.
  ///
  /// In en, this message translates to:
  /// **'Both increases on one ring is rare but legal (the Isawa Tensai schools do it).'**
  String get sbWarnDoubledRing;

  /// No description provided for @sbWarnRingsSuggestion.
  ///
  /// In en, this message translates to:
  /// **'This differs from the book\'s suggestion for a {role} school. That\'s allowed — many schools break the mold.'**
  String sbWarnRingsSuggestion(String role);

  /// No description provided for @sbSecondRingHintsTitle.
  ///
  /// In en, this message translates to:
  /// **'Second ring by what the school is known for (Table 2–6)'**
  String get sbSecondRingHintsTitle;

  /// No description provided for @sbRingTraitAir.
  ///
  /// In en, this message translates to:
  /// **'Precision, grace, or manners'**
  String get sbRingTraitAir;

  /// No description provided for @sbRingTraitEarth.
  ///
  /// In en, this message translates to:
  /// **'Patience, tradition, or resilience'**
  String get sbRingTraitEarth;

  /// No description provided for @sbRingTraitFire.
  ///
  /// In en, this message translates to:
  /// **'Inventiveness, ferocity, or speed'**
  String get sbRingTraitFire;

  /// No description provided for @sbRingTraitVoid.
  ///
  /// In en, this message translates to:
  /// **'Philosophy, selflessness, or insight'**
  String get sbRingTraitVoid;

  /// No description provided for @sbRingTraitWater.
  ///
  /// In en, this message translates to:
  /// **'Adaptability, flexibility, or awareness'**
  String get sbRingTraitWater;

  /// No description provided for @sbSkillsQuestion.
  ///
  /// In en, this message translates to:
  /// **'Choose the {count} skills the school offers'**
  String sbSkillsQuestion(int count);

  /// No description provided for @sbSkillsProgress.
  ///
  /// In en, this message translates to:
  /// **'{selected} of {count} selected — players will pick {picks} of them at character creation (Table 2–7).'**
  String sbSkillsProgress(int selected, int count, int picks);

  /// No description provided for @sbAccessQuestion.
  ///
  /// In en, this message translates to:
  /// **'Open technique access'**
  String get sbAccessQuestion;

  /// No description provided for @sbAccessHelp.
  ///
  /// In en, this message translates to:
  /// **'Most schools have Rituals plus two of Kata, Kihō, Invocations, and Shūji. Expand a category to grant only some of its subcategories instead (limited access).'**
  String get sbAccessHelp;

  /// No description provided for @sbWarnForbidden.
  ///
  /// In en, this message translates to:
  /// **'Ninjutsu and mahō are forbidden arts — the book grants them only in unique cases.'**
  String get sbWarnForbidden;

  /// No description provided for @sbWarnManyCategories.
  ///
  /// In en, this message translates to:
  /// **'Typical schools open Rituals plus two other categories.'**
  String get sbWarnManyCategories;

  /// No description provided for @sbWarnShugenjaInvocations.
  ///
  /// In en, this message translates to:
  /// **'Shugenja schools normally have open access to Invocations.'**
  String get sbWarnShugenjaInvocations;

  /// No description provided for @sbStartingTechniques.
  ///
  /// In en, this message translates to:
  /// **'Starting techniques'**
  String get sbStartingTechniques;

  /// No description provided for @sbStartingTechniquesHelp.
  ///
  /// In en, this message translates to:
  /// **'A {role} school grants {count} starting techniques (Table 2–8). Each row can offer a choice, like “1 of these 2 kata”.'**
  String sbStartingTechniquesHelp(int count, String role);

  /// No description provided for @sbShowAllTechniques.
  ///
  /// In en, this message translates to:
  /// **'Show all techniques (not just rank 1 within access)'**
  String get sbShowAllTechniques;

  /// No description provided for @sbAddRow.
  ///
  /// In en, this message translates to:
  /// **'Add row'**
  String get sbAddRow;

  /// No description provided for @sbWarnCommune.
  ///
  /// In en, this message translates to:
  /// **'Shugenja schools start with Commune with the Spirits (Table 2–8).'**
  String get sbWarnCommune;

  /// No description provided for @sbWarnStartingTechRank.
  ///
  /// In en, this message translates to:
  /// **'{name} is above rank 1 or outside the school\'s open access — fine if intended (the book allows it).'**
  String sbWarnStartingTechRank(String name);

  /// No description provided for @sbSlotSkillGroup.
  ///
  /// In en, this message translates to:
  /// **'Skill group'**
  String get sbSlotSkillGroup;

  /// No description provided for @sbSlotSkill.
  ///
  /// In en, this message translates to:
  /// **'Skill'**
  String get sbSlotSkill;

  /// No description provided for @sbSlotTechniqueGroup.
  ///
  /// In en, this message translates to:
  /// **'Technique group'**
  String get sbSlotTechniqueGroup;

  /// No description provided for @sbSlotTechnique.
  ///
  /// In en, this message translates to:
  /// **'Technique'**
  String get sbSlotTechnique;

  /// No description provided for @sbChooseTechnique.
  ///
  /// In en, this message translates to:
  /// **'Choose technique…'**
  String get sbChooseTechnique;

  /// No description provided for @sbCopyPrevRank.
  ///
  /// In en, this message translates to:
  /// **'Copy from rank {rank}'**
  String sbCopyPrevRank(int rank);

  /// No description provided for @sbClearRank.
  ///
  /// In en, this message translates to:
  /// **'Clear rank'**
  String get sbClearRank;

  /// No description provided for @sbMaxTechRank.
  ///
  /// In en, this message translates to:
  /// **'Max technique rank:'**
  String get sbMaxTechRank;

  /// No description provided for @sbMaxTechRankDefault.
  ///
  /// In en, this message translates to:
  /// **'Up to school rank'**
  String get sbMaxTechRankDefault;

  /// No description provided for @sbSpecialAccessChip.
  ///
  /// In en, this message translates to:
  /// **'Special access'**
  String get sbSpecialAccessChip;

  /// No description provided for @sbSpecialAccessWhy.
  ///
  /// In en, this message translates to:
  /// **'Students may take this even though it is above the curriculum rank or outside the school\'s open access. Derived automatically.'**
  String get sbSpecialAccessWhy;

  /// No description provided for @sbWarnSkillInGroup.
  ///
  /// In en, this message translates to:
  /// **'This skill is already covered by this rank\'s skill group — the book suggests picking skills from outside it.'**
  String get sbWarnSkillInGroup;

  /// No description provided for @sbWarnRankShape.
  ///
  /// In en, this message translates to:
  /// **'This rank deviates from the book\'s shape (1 skill group, 3 skills, 1 technique group, 2 techniques). Allowed, but the book says to use it sparingly.'**
  String get sbWarnRankShape;

  /// No description provided for @sbMastery.
  ///
  /// In en, this message translates to:
  /// **'Mastery'**
  String get sbMastery;

  /// No description provided for @sbMasteryQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is the mastery ability?'**
  String get sbMasteryQuestion;

  /// No description provided for @sbMasteryHelp.
  ///
  /// In en, this message translates to:
  /// **'Rank 6 contains only the mastery ability — something powerful and awe-inspiring. Use a template (Table 2–10) or invent one; purely narrative abilities work best limited to once per session.'**
  String get sbMasteryHelp;

  /// No description provided for @sbMasteryTemplate.
  ///
  /// In en, this message translates to:
  /// **'Start from a template (Table 2–10)'**
  String get sbMasteryTemplate;

  /// No description provided for @sbMasteryName.
  ///
  /// In en, this message translates to:
  /// **'Mastery ability name'**
  String get sbMasteryName;

  /// No description provided for @sbMasteryText.
  ///
  /// In en, this message translates to:
  /// **'Mastery ability rules text'**
  String get sbMasteryText;

  /// No description provided for @sbOutfitQuestion.
  ///
  /// In en, this message translates to:
  /// **'Starting outfit'**
  String get sbOutfitQuestion;

  /// No description provided for @sbOutfitHelp.
  ///
  /// In en, this message translates to:
  /// **'Table 2–11 suggests an outfit for the primary role; it is prefilled here and freely editable. Rows like “One Weapon of Rarity 6 or Lower” become pickers at character creation.'**
  String get sbOutfitHelp;

  /// No description provided for @sbWarnNoOutfit.
  ///
  /// In en, this message translates to:
  /// **'No outfit rows — characters from this school will start with no equipment.'**
  String get sbWarnNoOutfit;

  /// No description provided for @sbNameQuestion.
  ///
  /// In en, this message translates to:
  /// **'Name the school'**
  String get sbNameQuestion;

  /// No description provided for @sbNameLabel.
  ///
  /// In en, this message translates to:
  /// **'School name'**
  String get sbNameLabel;

  /// No description provided for @sbHonorLabel.
  ///
  /// In en, this message translates to:
  /// **'Starting honor (suggested for the role; the book doesn\'t chart honor)'**
  String get sbHonorLabel;

  /// No description provided for @sbRefBookLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference book'**
  String get sbRefBookLabel;

  /// No description provided for @sbRefPageLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference page'**
  String get sbRefPageLabel;

  /// No description provided for @sbReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get sbReviewTitle;

  /// No description provided for @sbReviewRoles.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get sbReviewRoles;

  /// No description provided for @sbReviewRings.
  ///
  /// In en, this message translates to:
  /// **'Rings'**
  String get sbReviewRings;

  /// No description provided for @sbReviewSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills / picks'**
  String get sbReviewSkills;

  /// No description provided for @sbReviewAccess.
  ///
  /// In en, this message translates to:
  /// **'Technique access'**
  String get sbReviewAccess;

  /// No description provided for @sbReviewCurriculum.
  ///
  /// In en, this message translates to:
  /// **'Curriculum advances'**
  String get sbReviewCurriculum;

  /// No description provided for @sbChooseOf.
  ///
  /// In en, this message translates to:
  /// **'Choose {size} of:'**
  String sbChooseOf(int size);

  /// No description provided for @sbAddOption.
  ///
  /// In en, this message translates to:
  /// **'Add option'**
  String get sbAddOption;

  /// No description provided for @sbRemoveRow.
  ///
  /// In en, this message translates to:
  /// **'Remove row'**
  String get sbRemoveRow;

  /// No description provided for @sbBuildNew.
  ///
  /// In en, this message translates to:
  /// **'Build a new school'**
  String get sbBuildNew;

  /// No description provided for @sbBuildNewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A nine-step wizard following Path of Waves pp. 76–84.'**
  String get sbBuildNewSubtitle;

  /// No description provided for @sbEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No homebrew schools yet.\nBuild one, or drop a schools.json in the homebrew folder.'**
  String get sbEmptyHint;

  /// No description provided for @sbSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Saved “{name}” to homebrew/schools.json — it now appears in the New Character wizard.'**
  String sbSavedSnack(String name);

  /// No description provided for @sbDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String sbDeleteTitle(String name);

  /// No description provided for @sbDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Existing characters keep the school by name but lose its curriculum and abilities.'**
  String get sbDeleteBody;

  /// No description provided for @sbDeleteAlsoText.
  ///
  /// In en, this message translates to:
  /// **'Also remove its rules text (summary, school ability, mastery ability)'**
  String get sbDeleteAlsoText;

  /// No description provided for @sbDeleteAll.
  ///
  /// In en, this message translates to:
  /// **'Remove all homebrew schools'**
  String get sbDeleteAll;

  /// No description provided for @sbDeleteAllBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes every school in homebrew/schools.json.'**
  String get sbDeleteAllBody;

  /// No description provided for @sbImportSchools.
  ///
  /// In en, this message translates to:
  /// **'Import schools…'**
  String get sbImportSchools;

  /// No description provided for @sbExportSchools.
  ///
  /// In en, this message translates to:
  /// **'Export schools…'**
  String get sbExportSchools;

  /// No description provided for @sbImportedSchools.
  ///
  /// In en, this message translates to:
  /// **'{count} schools imported'**
  String sbImportedSchools(int count);

  /// No description provided for @sbExportedSchools.
  ///
  /// In en, this message translates to:
  /// **'{count} schools exported'**
  String sbExportedSchools(int count);

  /// No description provided for @sbNoSchoolsToExport.
  ///
  /// In en, this message translates to:
  /// **'No homebrew schools to export.'**
  String get sbNoSchoolsToExport;

  /// No description provided for @sbCouldNotReadSchoolsFile.
  ///
  /// In en, this message translates to:
  /// **'That file could not be read as a schools JSON array.'**
  String get sbCouldNotReadSchoolsFile;

  /// No description provided for @gmSection.
  ///
  /// In en, this message translates to:
  /// **'Game master'**
  String get gmSection;

  /// No description provided for @npcLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'NPCs & stat blocks'**
  String get npcLibraryTitle;

  /// No description provided for @npcLibrarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sample NPCs, quick building with templates, and your custom NPCs'**
  String get npcLibrarySubtitle;

  /// No description provided for @encountersTitle.
  ///
  /// In en, this message translates to:
  /// **'Encounters'**
  String get encountersTitle;

  /// No description provided for @encountersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Build NPC rosters and gauge their challenge'**
  String get encountersSubtitle;

  /// No description provided for @npcFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get npcFilterAll;

  /// No description provided for @npcFilterMinions.
  ///
  /// In en, this message translates to:
  /// **'Minions'**
  String get npcFilterMinions;

  /// No description provided for @npcFilterAdversaries.
  ///
  /// In en, this message translates to:
  /// **'Adversaries'**
  String get npcFilterAdversaries;

  /// No description provided for @npcFilterCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get npcFilterCustom;

  /// No description provided for @npcTypeMinion.
  ///
  /// In en, this message translates to:
  /// **'Minion'**
  String get npcTypeMinion;

  /// No description provided for @npcTypeAdversary.
  ///
  /// In en, this message translates to:
  /// **'Adversary'**
  String get npcTypeAdversary;

  /// No description provided for @npcCombatIntrigue.
  ///
  /// In en, this message translates to:
  /// **'Combat {combat} · Intrigue {intrigue}'**
  String npcCombatIntrigue(int combat, int intrigue);

  /// No description provided for @npcQuickBuild.
  ///
  /// In en, this message translates to:
  /// **'Quick build'**
  String get npcQuickBuild;

  /// No description provided for @npcImport.
  ///
  /// In en, this message translates to:
  /// **'Import custom NPCs…'**
  String get npcImport;

  /// No description provided for @npcExport.
  ///
  /// In en, this message translates to:
  /// **'Export custom NPCs…'**
  String get npcExport;

  /// No description provided for @npcDeleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all custom NPCs'**
  String get npcDeleteAll;

  /// No description provided for @npcDeleteAllBody.
  ///
  /// In en, this message translates to:
  /// **'This removes every custom NPC. Bundled sample NPCs are unaffected.'**
  String get npcDeleteAllBody;

  /// No description provided for @npcImported.
  ///
  /// In en, this message translates to:
  /// **'{count} NPCs imported'**
  String npcImported(int count);

  /// No description provided for @npcExported.
  ///
  /// In en, this message translates to:
  /// **'{count} NPCs exported'**
  String npcExported(int count);

  /// No description provided for @npcCouldNotRead.
  ///
  /// In en, this message translates to:
  /// **'That file could not be read as an NPC JSON array.'**
  String get npcCouldNotRead;

  /// No description provided for @npcNoneToExport.
  ///
  /// In en, this message translates to:
  /// **'No custom NPCs to export.'**
  String get npcNoneToExport;

  /// No description provided for @npcDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String npcDeleteTitle(String name);

  /// No description provided for @npcDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the custom NPC. Encounters that reference it will show it as missing.'**
  String get npcDeleteBody;

  /// No description provided for @npcEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No NPCs match.'**
  String get npcEmptyHint;

  /// No description provided for @npcPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an NPC'**
  String get npcPickTitle;

  /// No description provided for @npcDemeanorLabel.
  ///
  /// In en, this message translates to:
  /// **'Demeanor'**
  String get npcDemeanorLabel;

  /// No description provided for @npcDemeanorTnMods.
  ///
  /// In en, this message translates to:
  /// **'Social check TN modifiers: {mods}'**
  String npcDemeanorTnMods(String mods);

  /// No description provided for @npcUnmasking.
  ///
  /// In en, this message translates to:
  /// **'Common way of unmasking: {way}'**
  String npcUnmasking(String way);

  /// No description provided for @npcAdvantagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Advantages'**
  String get npcAdvantagesLabel;

  /// No description provided for @npcDisadvantagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Disadvantages'**
  String get npcDisadvantagesLabel;

  /// No description provided for @npcWeaponsGear.
  ///
  /// In en, this message translates to:
  /// **'Favored weapons & gear'**
  String get npcWeaponsGear;

  /// No description provided for @npcGearEquipped.
  ///
  /// In en, this message translates to:
  /// **'Gear (equipped)'**
  String get npcGearEquipped;

  /// No description provided for @npcGearOther.
  ///
  /// In en, this message translates to:
  /// **'Gear (other)'**
  String get npcGearOther;

  /// No description provided for @npcSkillGroupsLabel.
  ///
  /// In en, this message translates to:
  /// **'Skill groups'**
  String get npcSkillGroupsLabel;

  /// No description provided for @npcTechniquesLabel.
  ///
  /// In en, this message translates to:
  /// **'Techniques'**
  String get npcTechniquesLabel;

  /// No description provided for @npcTechniqueImportHint.
  ///
  /// In en, this message translates to:
  /// **'Full technique text appears if you import rules descriptions (Tools → Rules text).'**
  String get npcTechniqueImportHint;

  /// No description provided for @npcMinionRules.
  ///
  /// In en, this message translates to:
  /// **'Minion: defeated when fatigue exceeds endurance (slain if the defeating damage is 7 or higher, otherwise dispatched non-lethally). Would-be critical strikes instead inflict fatigue equal to their severity. Minions generally spend Opportunity only on their listed abilities.'**
  String get npcMinionRules;

  /// No description provided for @npcUseAsBase.
  ///
  /// In en, this message translates to:
  /// **'Use as base'**
  String get npcUseAsBase;

  /// No description provided for @npcEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get npcEditAction;

  /// No description provided for @npcDuplicateEdit.
  ///
  /// In en, this message translates to:
  /// **'Duplicate & edit'**
  String get npcDuplicateEdit;

  /// No description provided for @npcAddToEncounter.
  ///
  /// In en, this message translates to:
  /// **'Add to encounter…'**
  String get npcAddToEncounter;

  /// No description provided for @npcPrintSheet.
  ///
  /// In en, this message translates to:
  /// **'Print stat block…'**
  String get npcPrintSheet;

  /// No description provided for @npcConflictRank.
  ///
  /// In en, this message translates to:
  /// **'Conflict rank'**
  String get npcConflictRank;

  /// No description provided for @npcQuickBuildTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick NPC build'**
  String get npcQuickBuildTitle;

  /// No description provided for @npcBaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Base profile'**
  String get npcBaseLabel;

  /// No description provided for @npcChooseBase.
  ///
  /// In en, this message translates to:
  /// **'Choose a base NPC…'**
  String get npcChooseBase;

  /// No description provided for @npcTemplatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get npcTemplatesLabel;

  /// No description provided for @npcSuggestedAdv.
  ///
  /// In en, this message translates to:
  /// **'Suggested advantages (add 0–2)'**
  String get npcSuggestedAdv;

  /// No description provided for @npcSuggestedDisadv.
  ///
  /// In en, this message translates to:
  /// **'Suggested disadvantages (add 0–2)'**
  String get npcSuggestedDisadv;

  /// No description provided for @npcAddTechnique.
  ///
  /// In en, this message translates to:
  /// **'Add technique'**
  String get npcAddTechnique;

  /// No description provided for @npcResultLabel.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get npcResultLabel;

  /// No description provided for @npcSaveAndPrint.
  ///
  /// In en, this message translates to:
  /// **'Save & print…'**
  String get npcSaveAndPrint;

  /// No description provided for @npcSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Saved {name}.'**
  String npcSavedSnack(String name);

  /// No description provided for @npcEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit NPC'**
  String get npcEditTitle;

  /// No description provided for @npcNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New NPC'**
  String get npcNewTitle;

  /// No description provided for @npcBlurbLabel.
  ///
  /// In en, this message translates to:
  /// **'Summary line'**
  String get npcBlurbLabel;

  /// No description provided for @npcCombatRank.
  ///
  /// In en, this message translates to:
  /// **'Combat'**
  String get npcCombatRank;

  /// No description provided for @npcIntrigueRank.
  ///
  /// In en, this message translates to:
  /// **'Intrigue'**
  String get npcIntrigueRank;

  /// No description provided for @npcAutoDerived.
  ///
  /// In en, this message translates to:
  /// **'Recompute derived stats from rings'**
  String get npcAutoDerived;

  /// No description provided for @npcAbilityTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Rules text'**
  String get npcAbilityTextLabel;

  /// No description provided for @npcAddAbility.
  ///
  /// In en, this message translates to:
  /// **'Add ability'**
  String get npcAddAbility;

  /// No description provided for @npcAddWeapon.
  ///
  /// In en, this message translates to:
  /// **'Add weapon'**
  String get npcAddWeapon;

  /// No description provided for @npcAddAdvantage.
  ///
  /// In en, this message translates to:
  /// **'Add advantage'**
  String get npcAddAdvantage;

  /// No description provided for @npcAddDisadvantage.
  ///
  /// In en, this message translates to:
  /// **'Add disadvantage'**
  String get npcAddDisadvantage;

  /// No description provided for @npcRingLabel.
  ///
  /// In en, this message translates to:
  /// **'Ring'**
  String get npcRingLabel;

  /// No description provided for @npcGroupsLabel.
  ///
  /// In en, this message translates to:
  /// **'Skill groups (comma-separated)'**
  String get npcGroupsLabel;

  /// No description provided for @npcTypesLabel.
  ///
  /// In en, this message translates to:
  /// **'Types (comma-separated)'**
  String get npcTypesLabel;

  /// No description provided for @npcGearEquippedLabel.
  ///
  /// In en, this message translates to:
  /// **'Gear, equipped (one per line)'**
  String get npcGearEquippedLabel;

  /// No description provided for @npcGearOtherLabel.
  ///
  /// In en, this message translates to:
  /// **'Gear, other (one per line)'**
  String get npcGearOtherLabel;

  /// No description provided for @encNew.
  ///
  /// In en, this message translates to:
  /// **'New encounter'**
  String get encNew;

  /// No description provided for @encAddNpc.
  ///
  /// In en, this message translates to:
  /// **'Add NPC…'**
  String get encAddNpc;

  /// No description provided for @encCombatRank.
  ///
  /// In en, this message translates to:
  /// **'Combat encounter rank: {rank}'**
  String encCombatRank(int rank);

  /// No description provided for @encIntrigueRank.
  ///
  /// In en, this message translates to:
  /// **'Intrigue encounter rank: {rank}'**
  String encIntrigueRank(int rank);

  /// No description provided for @encThresholdsTitle.
  ///
  /// In en, this message translates to:
  /// **'Party group-rank guide (Core p. 310)'**
  String get encThresholdsTitle;

  /// No description provided for @encGroupRankHint.
  ///
  /// In en, this message translates to:
  /// **'Group rank = sum of the party\'s school ranks.'**
  String get encGroupRankHint;

  /// No description provided for @encEven.
  ///
  /// In en, this message translates to:
  /// **'≈ {rank}: evenly matched'**
  String encEven(int rank);

  /// No description provided for @encEasy.
  ///
  /// In en, this message translates to:
  /// **'{rank} or more: strong edge for the party'**
  String encEasy(int rank);

  /// No description provided for @encHard.
  ///
  /// In en, this message translates to:
  /// **'{rank} or less: party significantly outmatched'**
  String encHard(int rank);

  /// No description provided for @encMissing.
  ///
  /// In en, this message translates to:
  /// **'{name} (missing)'**
  String encMissing(String name);

  /// No description provided for @encEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No encounters yet. An encounter is a saved roster of NPCs with its challenge math.'**
  String get encEmptyHint;

  /// No description provided for @encDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the saved encounter.'**
  String get encDeleteBody;

  /// No description provided for @encNpcCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} NPCs'**
  String encNpcCountLabel(int count);

  /// No description provided for @encPrint.
  ///
  /// In en, this message translates to:
  /// **'Print encounter…'**
  String get encPrint;

  /// No description provided for @encImport.
  ///
  /// In en, this message translates to:
  /// **'Import encounters…'**
  String get encImport;

  /// No description provided for @encExport.
  ///
  /// In en, this message translates to:
  /// **'Export encounters…'**
  String get encExport;

  /// No description provided for @encImported.
  ///
  /// In en, this message translates to:
  /// **'{count} encounters imported'**
  String encImported(int count);

  /// No description provided for @encExported.
  ///
  /// In en, this message translates to:
  /// **'{count} encounters exported'**
  String encExported(int count);

  /// No description provided for @encCouldNotRead.
  ///
  /// In en, this message translates to:
  /// **'That file could not be read as an encounters JSON array.'**
  String get encCouldNotRead;

  /// No description provided for @encNoneToExport.
  ///
  /// In en, this message translates to:
  /// **'No encounters to export.'**
  String get encNoneToExport;

  /// No description provided for @nameRequiredSnack.
  ///
  /// In en, this message translates to:
  /// **'Enter a name first.'**
  String get nameRequiredSnack;

  /// No description provided for @npcDemeanorNone.
  ///
  /// In en, this message translates to:
  /// **'No demeanor'**
  String get npcDemeanorNone;

  /// No description provided for @legacyInsteadOfHeritage.
  ///
  /// In en, this message translates to:
  /// **'Take a Legacy instead of rolling the heritage table'**
  String get legacyInsteadOfHeritage;

  /// No description provided for @legacyInsteadOfHeritageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Legacies of War p. 5: the table\'s results are not applied. You still name the ancestor you are named for.'**
  String get legacyInsteadOfHeritageSubtitle;

  /// No description provided for @legacyLabel.
  ///
  /// In en, this message translates to:
  /// **'Legacy'**
  String get legacyLabel;

  /// No description provided for @legacyInstructions.
  ///
  /// In en, this message translates to:
  /// **'A Legacy is a new kind of advantage linking this character to a predecessor. It may exceed the creation limit on advantages; its requirement, charge and effects are in the entry\'s rules text.'**
  String get legacyInstructions;

  /// No description provided for @wizErrLegacy.
  ///
  /// In en, this message translates to:
  /// **'Choose a Legacy or switch back to the heritage table.'**
  String get wizErrLegacy;

  /// No description provided for @wizErrLegacyAlly.
  ///
  /// In en, this message translates to:
  /// **'{legacy} requires {ally} or {support} as a creation advantage (question 9 or 13).'**
  String wizErrLegacyAlly(String legacy, String ally, String support);

  /// No description provided for @createCustomLegacy.
  ///
  /// In en, this message translates to:
  /// **'Create custom Legacy…'**
  String get createCustomLegacy;

  /// No description provided for @customLegacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Legacy'**
  String get customLegacyTitle;

  /// No description provided for @customLegacyEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Legacy'**
  String get customLegacyEditTitle;

  /// No description provided for @customLegacyNameHint.
  ///
  /// In en, this message translates to:
  /// **'Legacy of …'**
  String get customLegacyNameHint;

  /// No description provided for @customLegacyRing.
  ///
  /// In en, this message translates to:
  /// **'Ring'**
  String get customLegacyRing;

  /// No description provided for @customLegacyTypes.
  ///
  /// In en, this message translates to:
  /// **'Types'**
  String get customLegacyTypes;

  /// No description provided for @customLegacyTemplate.
  ///
  /// In en, this message translates to:
  /// **'Start from a template'**
  String get customLegacyTemplate;

  /// No description provided for @customLegacyTemplateNone.
  ///
  /// In en, this message translates to:
  /// **'Blank'**
  String get customLegacyTemplateNone;

  /// No description provided for @customLegacyRequirement.
  ///
  /// In en, this message translates to:
  /// **'Requirement'**
  String get customLegacyRequirement;

  /// No description provided for @customLegacyRequirementHint.
  ///
  /// In en, this message translates to:
  /// **'What the predecessor must have achieved or been.'**
  String get customLegacyRequirementHint;

  /// No description provided for @customLegacyCharge.
  ///
  /// In en, this message translates to:
  /// **'Charge'**
  String get customLegacyCharge;

  /// No description provided for @customLegacyChargeHint.
  ///
  /// In en, this message translates to:
  /// **'End-of-scene conditions that remove 3 strife, or add 3 strife and 1 Void point.'**
  String get customLegacyChargeHint;

  /// No description provided for @customLegacyEffects.
  ///
  /// In en, this message translates to:
  /// **'Effects'**
  String get customLegacyEffects;

  /// No description provided for @customLegacyEffectsHint.
  ///
  /// In en, this message translates to:
  /// **'The narrative boon, and the checks on which up to two dice may be rerolled.'**
  String get customLegacyEffectsHint;

  /// No description provided for @customLegacySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved “{name}” to homebrew/legacies.json.'**
  String customLegacySaved(String name);

  /// No description provided for @customLegacyNameTaken.
  ///
  /// In en, this message translates to:
  /// **'That name already belongs to another advantage.'**
  String get customLegacyNameTaken;

  /// No description provided for @customLegacies.
  ///
  /// In en, this message translates to:
  /// **'Custom Legacies'**
  String get customLegacies;

  /// No description provided for @customLegaciesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Build Legacy templates for the successors of retired characters (Legacies of War p. 12).'**
  String get customLegaciesSubtitle;

  /// No description provided for @customLegacyEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No custom Legacies yet.\nCreate one here or from a character\'s traits tab.'**
  String get customLegacyEmptyHint;

  /// No description provided for @customLegacyDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Characters holding it keep the name but lose its ring, types and rules text.'**
  String get customLegacyDeleteBody;

  /// No description provided for @customLegacyDeleteAlsoText.
  ///
  /// In en, this message translates to:
  /// **'Also remove its rules text'**
  String get customLegacyDeleteAlsoText;

  /// No description provided for @customLegacyDeleteAll.
  ///
  /// In en, this message translates to:
  /// **'Remove all custom Legacies'**
  String get customLegacyDeleteAll;

  /// No description provided for @customLegacyDeleteAllBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes every entry in homebrew/legacies.json.'**
  String get customLegacyDeleteAllBody;

  /// No description provided for @pricedTraitBody.
  ///
  /// In en, this message translates to:
  /// **'Bought in play for {cost} XP. It belongs to no curriculum, so it counts for half credit toward the track you choose.'**
  String pricedTraitBody(int cost);

  /// No description provided for @shadowBrandSection.
  ///
  /// In en, this message translates to:
  /// **'Shadow brand'**
  String get shadowBrandSection;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreActions;

  /// No description provided for @shadowBrandGainTitle.
  ///
  /// In en, this message translates to:
  /// **'Gain a shadow brand?'**
  String get shadowBrandGainTitle;

  /// No description provided for @shadowBrandGainBody.
  ///
  /// In en, this message translates to:
  /// **'You learn one rank 1 inversion for free and may buy more with XP ({xp} XP each, up to your school rank). While branded, becoming Compromised sets off a random inversion you know. Losing the brand costs you every inversion and a critical strike.'**
  String shadowBrandGainBody(int xp);

  /// No description provided for @shadowBrandGainNoFree.
  ///
  /// In en, this message translates to:
  /// **'You already know every rank 1 inversion, so there is no free one to learn.'**
  String get shadowBrandGainNoFree;

  /// No description provided for @shadowBrandPreviousHint.
  ///
  /// In en, this message translates to:
  /// **'This character has borne a brand before. Restore it with the inversions it lost, or start a new brand with a fresh free inversion (lost ones stay lost, and can still be restored one at a time).'**
  String get shadowBrandPreviousHint;

  /// No description provided for @chooseInversion.
  ///
  /// In en, this message translates to:
  /// **'Choose inversion'**
  String get chooseInversion;

  /// No description provided for @newBrand.
  ///
  /// In en, this message translates to:
  /// **'New brand'**
  String get newBrand;

  /// No description provided for @gainBrand.
  ///
  /// In en, this message translates to:
  /// **'Gain brand'**
  String get gainBrand;

  /// No description provided for @restorePreviousBrand.
  ///
  /// In en, this message translates to:
  /// **'Restore previous brand'**
  String get restorePreviousBrand;

  /// No description provided for @freeInversionTitle.
  ///
  /// In en, this message translates to:
  /// **'Free rank 1 inversion'**
  String get freeInversionTitle;

  /// No description provided for @shadowBrandGained.
  ///
  /// In en, this message translates to:
  /// **'Shadow brand gained. Learned {name}.'**
  String shadowBrandGained(String name);

  /// No description provided for @shadowBrandGainedNoInversion.
  ///
  /// In en, this message translates to:
  /// **'Shadow brand gained.'**
  String get shadowBrandGainedNoInversion;

  /// No description provided for @brandCardRank.
  ///
  /// In en, this message translates to:
  /// **'Inversions up to rank {rank} can be bought ({xp} XP each).'**
  String brandCardRank(int rank, int xp);

  /// No description provided for @brandCardImprint.
  ///
  /// In en, this message translates to:
  /// **'If you become Compromised, a random inversion you know occurs at magnitude 3.'**
  String get brandCardImprint;

  /// No description provided for @inversionsKnown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No inversions known} =1{1 inversion known} other{{count} inversions known}}'**
  String inversionsKnown(int count);

  /// No description provided for @buyInversion.
  ///
  /// In en, this message translates to:
  /// **'Buy inversion'**
  String get buyInversion;

  /// No description provided for @loseBrandMenu.
  ///
  /// In en, this message translates to:
  /// **'Lose brand…'**
  String get loseBrandMenu;

  /// No description provided for @loseBrandTitle.
  ///
  /// In en, this message translates to:
  /// **'Lose the shadow brand?'**
  String get loseBrandTitle;

  /// No description provided for @brandLostInPlay.
  ///
  /// In en, this message translates to:
  /// **'Lost in play'**
  String get brandLostInPlay;

  /// No description provided for @brandLostInPlayDetail.
  ///
  /// In en, this message translates to:
  /// **'Lose every inversion you know ({count}) and suffer a critical strike of severity {severity}. XP spent is kept; each inversion can be restored later.'**
  String brandLostInPlayDetail(int count, int severity);

  /// No description provided for @brandWaived.
  ///
  /// In en, this message translates to:
  /// **'GM waives the penalty'**
  String get brandWaived;

  /// No description provided for @brandWaivedDetail.
  ///
  /// In en, this message translates to:
  /// **'Remove the brand and keep your inversions. No critical strike.'**
  String get brandWaivedDetail;

  /// No description provided for @brandMistake.
  ///
  /// In en, this message translates to:
  /// **'Added by mistake'**
  String get brandMistake;

  /// No description provided for @brandMistakeDetail.
  ///
  /// In en, this message translates to:
  /// **'Remove the brand and its free inversion. Inversions bought with XP stay on the advance list.'**
  String get brandMistakeDetail;

  /// No description provided for @removeBrand.
  ///
  /// In en, this message translates to:
  /// **'Remove brand'**
  String get removeBrand;

  /// No description provided for @brandRemovedKept.
  ///
  /// In en, this message translates to:
  /// **'Shadow brand removed. Inversions kept.'**
  String get brandRemovedKept;

  /// No description provided for @brandRemoved.
  ///
  /// In en, this message translates to:
  /// **'Shadow brand removed.'**
  String get brandRemoved;

  /// No description provided for @brandLost.
  ///
  /// In en, this message translates to:
  /// **'Shadow brand lost.'**
  String get brandLost;

  /// No description provided for @brandLostCritSkipped.
  ///
  /// In en, this message translates to:
  /// **'Shadow brand lost. Critical strike (severity {severity}) not applied.'**
  String brandLostCritSkipped(int severity);

  /// No description provided for @restoreLost.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreLost;

  /// No description provided for @lostRestored.
  ///
  /// In en, this message translates to:
  /// **'{name} restored.'**
  String lostRestored(Object name);

  /// No description provided for @brandRestored.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Shadow brand restored.} =1{Shadow brand restored with 1 inversion.} other{Shadow brand restored with {count} inversions.}} Conditions or scars from the critical strike are not removed.'**
  String brandRestored(int count);

  /// No description provided for @brandRestoredSkipped.
  ///
  /// In en, this message translates to:
  /// **'Already known again, not restored: {names}. Use Restore on the row to swap the later purchase for the original.'**
  String brandRestoredSkipped(String names);

  /// No description provided for @restoreRebuyTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore {name}?'**
  String restoreRebuyTitle(String name);

  /// No description provided for @restoreRebuyBody.
  ///
  /// In en, this message translates to:
  /// **'{name} was bought again for {cost} XP. Restoring the original removes that later purchase and refunds its XP.'**
  String restoreRebuyBody(String name, int cost);

  /// No description provided for @rebuyLostWarning.
  ///
  /// In en, this message translates to:
  /// **'You lost this technique earlier. Restore it from the advance list instead of paying again?'**
  String get rebuyLostWarning;

  /// No description provided for @imprintTitle.
  ///
  /// In en, this message translates to:
  /// **'Unstable Imprint'**
  String get imprintTitle;

  /// No description provided for @imprintBanner.
  ///
  /// In en, this message translates to:
  /// **'Unstable Imprint: a random inversion you know occurs at magnitude 3.'**
  String get imprintBanner;

  /// No description provided for @imprintNone.
  ///
  /// In en, this message translates to:
  /// **'Unstable Imprint: you know no inversions, so nothing happens.'**
  String get imprintNone;

  /// No description provided for @imprintResult.
  ///
  /// In en, this message translates to:
  /// **'Unstable Imprint: {name} occurs at magnitude 3.'**
  String imprintResult(String name);

  /// No description provided for @imprintRolled.
  ///
  /// In en, this message translates to:
  /// **'rolled {roll} of {count}'**
  String imprintRolled(int roll, int count);

  /// No description provided for @imprintOwnDie.
  ///
  /// In en, this message translates to:
  /// **'Rolling your own die? Tap the result.'**
  String get imprintOwnDie;

  /// No description provided for @roll.
  ///
  /// In en, this message translates to:
  /// **'Roll'**
  String get roll;

  /// No description provided for @rollAgain.
  ///
  /// In en, this message translates to:
  /// **'Roll again'**
  String get rollAgain;

  /// No description provided for @creditFull.
  ///
  /// In en, this message translates to:
  /// **'Counts in full toward school rank {rank}.'**
  String creditFull(int rank);

  /// No description provided for @creditHalf.
  ///
  /// In en, this message translates to:
  /// **'Counts {xp} XP toward school rank {rank} (not in your curriculum).'**
  String creditHalf(int xp, int rank);

  /// No description provided for @creditTitleFull.
  ///
  /// In en, this message translates to:
  /// **'Counts in full toward {title}.'**
  String creditTitleFull(String title);

  /// No description provided for @creditTitleHalf.
  ///
  /// In en, this message translates to:
  /// **'Counts {xp} XP toward {title} (not on its list).'**
  String creditTitleHalf(int xp, String title);

  /// No description provided for @creditNoTitle.
  ///
  /// In en, this message translates to:
  /// **'No title in progress: this XP will count toward neither a title nor school rank.'**
  String get creditNoTitle;

  /// No description provided for @progressRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String progressRemoveTitle(String name);

  /// No description provided for @progressRefund.
  ///
  /// In en, this message translates to:
  /// **'Refunds {xp} XP.'**
  String progressRefund(int xp);

  /// No description provided for @progressRankChange.
  ///
  /// In en, this message translates to:
  /// **'School rank {from} → {to}.'**
  String progressRankChange(int from, int to);

  /// No description provided for @progressTitleReopens.
  ///
  /// In en, this message translates to:
  /// **'{title} reopens ({xp} of {total} XP); its ability is suspended until completed.'**
  String progressTitleReopens(String title, int xp, int total);

  /// No description provided for @shadowBrandSummary.
  ///
  /// In en, this message translates to:
  /// **'Inversions may be bought with XP. On becoming Compromised, a random known inversion occurs at magnitude 3. If the brand is lost, all inversions are lost and you suffer a critical strike of severity 10 + inversions lost.'**
  String get shadowBrandSummary;

  /// No description provided for @awardAmount.
  ///
  /// In en, this message translates to:
  /// **'{attribute} {amount}'**
  String awardAmount(String attribute, String amount);

  /// No description provided for @awardToMin.
  ///
  /// In en, this message translates to:
  /// **'{award}, to a minimum of {n}'**
  String awardToMin(String award, int n);

  /// No description provided for @awardToMax.
  ///
  /// In en, this message translates to:
  /// **'{award}, to a maximum of {n}'**
  String awardToMax(String award, int n);

  /// No description provided for @awardBetween.
  ///
  /// In en, this message translates to:
  /// **'{award}, between {low} and {high}'**
  String awardBetween(String award, int low, int high);

  /// No description provided for @awardSetTo.
  ///
  /// In en, this message translates to:
  /// **'{attribute} set to {n}'**
  String awardSetTo(String attribute, int n);

  /// No description provided for @titleAwardLabel.
  ///
  /// In en, this message translates to:
  /// **'Award: {awards}'**
  String titleAwardLabel(String awards);

  /// No description provided for @titleAddedName.
  ///
  /// In en, this message translates to:
  /// **'Added {title}.'**
  String titleAddedName(String title);

  /// No description provided for @titleGainedTrait.
  ///
  /// In en, this message translates to:
  /// **'Gained {name}.'**
  String titleGainedTrait(String name);

  /// No description provided for @titleLearnedFree.
  ///
  /// In en, this message translates to:
  /// **'Learned at no cost: {names}.'**
  String titleLearnedFree(String names);

  /// No description provided for @titleAwardPrompt.
  ///
  /// In en, this message translates to:
  /// **'Apply the title\'s award now? If not, set the values by hand on the Character tab.'**
  String get titleAwardPrompt;

  /// No description provided for @awardChange.
  ///
  /// In en, this message translates to:
  /// **'{attribute} {from} → {to}'**
  String awardChange(String attribute, int from, int to);

  /// No description provided for @applyAward.
  ///
  /// In en, this message translates to:
  /// **'Apply award'**
  String get applyAward;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @awardApplied.
  ///
  /// In en, this message translates to:
  /// **'Award applied: {changes}.'**
  String awardApplied(String changes);

  /// No description provided for @shadowBrandAlready.
  ///
  /// In en, this message translates to:
  /// **'Already shadow branded: no new free inversion.'**
  String get shadowBrandAlready;

  /// No description provided for @titleNotAdded.
  ///
  /// In en, this message translates to:
  /// **'{title} not added: the shadow brand was not accepted.'**
  String titleNotAdded(String title);

  /// No description provided for @wizBrandAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept the shadow brand (−3 honor, −3 glory)'**
  String get wizBrandAccept;

  /// No description provided for @freeInversionLabel.
  ///
  /// In en, this message translates to:
  /// **'Free inversion'**
  String get freeInversionLabel;

  /// No description provided for @wizErrBrandInversion.
  ///
  /// In en, this message translates to:
  /// **'Choose the free inversion for your shadow brand (Question 18).'**
  String get wizErrBrandInversion;

  /// No description provided for @wizErrHeritageSkill.
  ///
  /// In en, this message translates to:
  /// **'Choose the skill your heritage grants (Question 18).'**
  String get wizErrHeritageSkill;

  /// No description provided for @wizErrHeritageUnheldSkill.
  ///
  /// In en, this message translates to:
  /// **'Your heritage skill must be one in which you have no ranks (Question 18).'**
  String get wizErrHeritageUnheldSkill;

  /// No description provided for @wizQ1Ningyo.
  ///
  /// In en, this message translates to:
  /// **'1. Which clan\'s lands did your character grow up in?'**
  String get wizQ1Ningyo;

  /// No description provided for @ningyoClanLine.
  ///
  /// In en, this message translates to:
  /// **'+1 {ring} · +1 {skill} · Status of your choice, 20 to 24 (Core p. 306)'**
  String ningyoClanLine(String ring, String skill);

  /// No description provided for @wizQ2Ningyo.
  ///
  /// In en, this message translates to:
  /// **'2. Who is your family?'**
  String get wizQ2Ningyo;

  /// No description provided for @ningyoFamilyLine.
  ///
  /// In en, this message translates to:
  /// **'Peasant family: +1 to one ring, +1 to two Trade skills · Glory 25 · 10 zeni'**
  String get ningyoFamilyLine;

  /// No description provided for @ningyoTradeSkillN.
  ///
  /// In en, this message translates to:
  /// **'Trade skill {n}'**
  String ningyoTradeSkillN(int n);

  /// No description provided for @wizQ7Skipped.
  ///
  /// In en, this message translates to:
  /// **'7. Skipped for this character (Core p. 306).'**
  String get wizQ7Skipped;

  /// No description provided for @wizQ18Ningyo.
  ///
  /// In en, this message translates to:
  /// **'18. Who was your character named after? (one inherited item of rarity 5 or lower)'**
  String get wizQ18Ningyo;

  /// No description provided for @inheritedItemLabel.
  ///
  /// In en, this message translates to:
  /// **'Inherited item'**
  String get inheritedItemLabel;

  /// No description provided for @wizErrNingyoRing.
  ///
  /// In en, this message translates to:
  /// **'Choose the ring your family raises (Question 2).'**
  String get wizErrNingyoRing;

  /// No description provided for @wizErrNingyoTradeSkills.
  ///
  /// In en, this message translates to:
  /// **'Choose two different Trade skills (Question 2).'**
  String get wizErrNingyoTradeSkills;

  /// No description provided for @wizErrNingyoHeirloom.
  ///
  /// In en, this message translates to:
  /// **'Choose the item you inherited (Question 18).'**
  String get wizErrNingyoHeirloom;

  /// No description provided for @mistsongsSection.
  ///
  /// In en, this message translates to:
  /// **'Mistsongs'**
  String get mistsongsSection;

  /// No description provided for @mistsongsChosen.
  ///
  /// In en, this message translates to:
  /// **'{chosen} of {allowed} learned (one free Water invocation per school rank)'**
  String mistsongsChosen(int chosen, int allowed);

  /// No description provided for @chooseMistsong.
  ///
  /// In en, this message translates to:
  /// **'Choose mistsong'**
  String get chooseMistsong;

  /// No description provided for @mistsongLimitReached.
  ///
  /// In en, this message translates to:
  /// **'All mistsongs for this school rank are chosen'**
  String get mistsongLimitReached;

  /// No description provided for @noMistsongsYet.
  ///
  /// In en, this message translates to:
  /// **'No mistsong chosen yet.'**
  String get noMistsongsYet;

  /// No description provided for @mistsongTag.
  ///
  /// In en, this message translates to:
  /// **'Mistsong'**
  String get mistsongTag;

  /// No description provided for @mistsongUsesPerformance.
  ///
  /// In en, this message translates to:
  /// **'Once per scene, one mistsong may be activated with Performance (Water) instead of Theology.'**
  String get mistsongUsesPerformance;

  /// No description provided for @shadowBrandAdd.
  ///
  /// In en, this message translates to:
  /// **'Add…'**
  String get shadowBrandAdd;

  /// No description provided for @shadowBrandNone.
  ///
  /// In en, this message translates to:
  /// **'No shadow brand. One is bestowed by a kagenari master or the Nothing (Hand of Secrets p. 107).'**
  String get shadowBrandNone;

  /// No description provided for @removeConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You can undo this right afterwards.'**
  String get removeConfirmBody;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @editItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Item'**
  String get editItemTitle;

  /// No description provided for @itemNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get itemNotesLabel;

  /// No description provided for @itemNotesHint.
  ///
  /// In en, this message translates to:
  /// **'A special rule, a ruling, where it came from…'**
  String get itemNotesHint;

  /// No description provided for @noQualities.
  ///
  /// In en, this message translates to:
  /// **'No qualities'**
  String get noQualities;

  /// No description provided for @otherQualities.
  ///
  /// In en, this message translates to:
  /// **'Other qualities'**
  String get otherQualities;

  /// No description provided for @noneOption.
  ///
  /// In en, this message translates to:
  /// **'(none)'**
  String get noneOption;

  /// No description provided for @sameAsWeapon.
  ///
  /// In en, this message translates to:
  /// **'Same as weapon'**
  String get sameAsWeapon;

  /// No description provided for @bookItemHint.
  ///
  /// In en, this message translates to:
  /// **'Book item, shown as “{name}”. You can give it a name of its own; it stays linked to its book entry.'**
  String bookItemHint(String name);

  /// No description provided for @resetToBook.
  ///
  /// In en, this message translates to:
  /// **'Reset to book values'**
  String get resetToBook;

  /// No description provided for @gripAlso.
  ///
  /// In en, this message translates to:
  /// **'This grip also: {qualities}'**
  String gripAlso(String qualities);

  /// No description provided for @withPatterns.
  ///
  /// In en, this message translates to:
  /// **'With patterns: {value}'**
  String withPatterns(String value);

  /// No description provided for @patternsButton.
  ///
  /// In en, this message translates to:
  /// **'Patterns…'**
  String get patternsButton;

  /// No description provided for @patternsSection.
  ///
  /// In en, this message translates to:
  /// **'Patterns'**
  String get patternsSection;

  /// No description provided for @patternsTitle.
  ///
  /// In en, this message translates to:
  /// **'Patterns: {name}'**
  String patternsTitle(String name);

  /// No description provided for @noPatternsOnItem.
  ///
  /// In en, this message translates to:
  /// **'No pattern. An item made in a pattern can be crafted, bought or found.'**
  String get noPatternsOnItem;

  /// No description provided for @addPattern.
  ///
  /// In en, this message translates to:
  /// **'Add pattern…'**
  String get addPattern;

  /// No description provided for @choosePattern.
  ///
  /// In en, this message translates to:
  /// **'Choose a pattern'**
  String get choosePattern;

  /// No description provided for @patternKnown.
  ///
  /// In en, this message translates to:
  /// **'Known'**
  String get patternKnown;

  /// No description provided for @patternAutoAdjust.
  ///
  /// In en, this message translates to:
  /// **'Auto-adjust item stats'**
  String get patternAutoAdjust;

  /// No description provided for @patternLabelOnly.
  ///
  /// In en, this message translates to:
  /// **'Label only: it does not change this item’s stats'**
  String get patternLabelOnly;

  /// No description provided for @patternBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Part of this item'**
  String get patternBuiltIn;

  /// No description provided for @patternNoChange.
  ///
  /// In en, this message translates to:
  /// **'No change to the stats'**
  String get patternNoChange;

  /// No description provided for @patternSituational.
  ///
  /// In en, this message translates to:
  /// **'Also has effects in play: see {reference}'**
  String patternSituational(String reference);

  /// No description provided for @patternSecondNote.
  ///
  /// In en, this message translates to:
  /// **'Two patterns on one item take {ability}.'**
  String patternSecondNote(String ability);

  /// No description provided for @patternMadeFor.
  ///
  /// In en, this message translates to:
  /// **'Made for {kind}'**
  String patternMadeFor(String kind);

  /// No description provided for @patternAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add {pattern}?'**
  String patternAddTitle(String pattern);

  /// No description provided for @patternAddAsLabel.
  ///
  /// In en, this message translates to:
  /// **'Add as label only'**
  String get patternAddAsLabel;

  /// No description provided for @warnNotMadeFor.
  ///
  /// In en, this message translates to:
  /// **'It is made for {kind}, not for this item.'**
  String warnNotMadeFor(String kind);

  /// No description provided for @warnNotMadeForPlain.
  ///
  /// In en, this message translates to:
  /// **'It is not made for this kind of item.'**
  String get warnNotMadeForPlain;

  /// No description provided for @warnMoreThanTwo.
  ///
  /// In en, this message translates to:
  /// **'The rules stop at two patterns on one item.'**
  String get warnMoreThanTwo;

  /// No description provided for @warnPartlyNotShown.
  ///
  /// In en, this message translates to:
  /// **'Part of what it does has no place on this kind of item; apply it yourself.'**
  String get warnPartlyNotShown;

  /// No description provided for @warnPartlyUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This version of the app cannot apply part of this pattern.'**
  String get warnPartlyUnsupported;

  /// No description provided for @madeForBladed.
  ///
  /// In en, this message translates to:
  /// **'bladed weapons'**
  String get madeForBladed;

  /// No description provided for @madeForBlunt.
  ///
  /// In en, this message translates to:
  /// **'blunt weapons'**
  String get madeForBlunt;

  /// No description provided for @madeForPolearm.
  ///
  /// In en, this message translates to:
  /// **'polearms'**
  String get madeForPolearm;

  /// No description provided for @madeForBow.
  ///
  /// In en, this message translates to:
  /// **'bows'**
  String get madeForBow;

  /// No description provided for @madeForWeapon.
  ///
  /// In en, this message translates to:
  /// **'weapons'**
  String get madeForWeapon;

  /// No description provided for @madeForArmor.
  ///
  /// In en, this message translates to:
  /// **'armor'**
  String get madeForArmor;

  /// No description provided for @madeForWeaponOrArmor.
  ///
  /// In en, this message translates to:
  /// **'weapons and armor'**
  String get madeForWeaponOrArmor;

  /// No description provided for @madeForBlastingPowder.
  ///
  /// In en, this message translates to:
  /// **'blasting powder'**
  String get madeForBlastingPowder;

  /// No description provided for @madeForParchment.
  ///
  /// In en, this message translates to:
  /// **'parchment and scrolls'**
  String get madeForParchment;

  /// No description provided for @madeForAnyItem.
  ///
  /// In en, this message translates to:
  /// **'any item'**
  String get madeForAnyItem;

  /// No description provided for @changeGains.
  ///
  /// In en, this message translates to:
  /// **'gains {quality}'**
  String changeGains(String quality);

  /// No description provided for @changeLoses.
  ///
  /// In en, this message translates to:
  /// **'loses {quality}'**
  String changeLoses(String quality);

  /// No description provided for @changeCancelled.
  ///
  /// In en, this message translates to:
  /// **'{quality} cancelled by {by}'**
  String changeCancelled(String quality, String by);

  /// No description provided for @changeNotShown.
  ///
  /// In en, this message translates to:
  /// **'{change} (not shown on this item)'**
  String changeNotShown(String change);

  /// No description provided for @removedBy.
  ///
  /// In en, this message translates to:
  /// **'Removed by {pattern}'**
  String removedBy(String pattern);

  /// No description provided for @addedBy.
  ///
  /// In en, this message translates to:
  /// **'{quality} (from {pattern})'**
  String addedBy(String quality, String pattern);

  /// No description provided for @outOfDateTitle.
  ///
  /// In en, this message translates to:
  /// **'These stats are not what the patterns give now'**
  String get outOfDateTitle;

  /// No description provided for @outOfDateBody.
  ///
  /// In en, this message translates to:
  /// **'The pattern rules changed, or a pattern is no longer in your game data. Nothing has been changed.'**
  String get outOfDateBody;

  /// No description provided for @outOfDateUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update the stats'**
  String get outOfDateUpdate;

  /// No description provided for @outOfDateUpdateRemoves.
  ///
  /// In en, this message translates to:
  /// **'Updating removes {patterns} and what it changed.'**
  String outOfDateUpdateRemoves(String patterns);

  /// No description provided for @outOfDateKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep these stats'**
  String get outOfDateKeep;

  /// No description provided for @outOfDateKeepNote.
  ///
  /// In en, this message translates to:
  /// **'Keeping them turns the patterns into labels.'**
  String get outOfDateKeepNote;

  /// No description provided for @itemChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed {name}'**
  String itemChanged(String name);

  /// No description provided for @itemAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {name}'**
  String itemAdded(String name);

  /// No description provided for @itemsReset.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Reset 1 item to book values} other{Reset {count} items to book values}}'**
  String itemsReset(int count);

  /// No description provided for @bookCheckButton.
  ///
  /// In en, this message translates to:
  /// **'Check items against the book'**
  String get bookCheckButton;

  /// No description provided for @bookCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Items that differ from the book'**
  String get bookCheckTitle;

  /// No description provided for @bookCheckBody.
  ///
  /// In en, this message translates to:
  /// **'Tick the items to reset to their book values. Anything you changed on purpose can stay as it is.'**
  String get bookCheckBody;

  /// No description provided for @bookCheckNone.
  ///
  /// In en, this message translates to:
  /// **'Every book item matches its book entry.'**
  String get bookCheckNone;

  /// No description provided for @bookCheckReset.
  ///
  /// In en, this message translates to:
  /// **'Reset ticked items'**
  String get bookCheckReset;

  /// No description provided for @bookCheckBadge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item differs from the book} other{{count} items differ from the book}}'**
  String bookCheckBadge(int count);

  /// No description provided for @patternApplyHint.
  ///
  /// In en, this message translates to:
  /// **'Put it on an item from the Equipment tab.'**
  String get patternApplyHint;

  /// No description provided for @editingBaseStats.
  ///
  /// In en, this message translates to:
  /// **'Patterns auto-adjust this item. You are editing its base stats; “Now” shows what each one becomes.'**
  String get editingBaseStats;

  /// No description provided for @discardItemChanges.
  ///
  /// In en, this message translates to:
  /// **'Leave without keeping your changes to this item?'**
  String get discardItemChanges;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @nowValue.
  ///
  /// In en, this message translates to:
  /// **'Now {value}'**
  String nowValue(String value);

  /// No description provided for @separateWithCommas.
  ///
  /// In en, this message translates to:
  /// **'Separate with commas'**
  String get separateWithCommas;

  /// No description provided for @patternLabelSuffix.
  ///
  /// In en, this message translates to:
  /// **'{pattern} (label only)'**
  String patternLabelSuffix(String pattern);

  /// No description provided for @patternWouldApply.
  ///
  /// In en, this message translates to:
  /// **'Switched on, it applies: {changes}'**
  String patternWouldApply(String changes);

  /// No description provided for @outOfDateKeepLost.
  ///
  /// In en, this message translates to:
  /// **'{patterns} is no longer in your game data and stays on the item as a plain quality.'**
  String outOfDateKeepLost(String patterns);

  /// No description provided for @bookItemRenamedHint.
  ///
  /// In en, this message translates to:
  /// **'Book item: {name}, under a name of its own.'**
  String bookItemRenamedHint(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

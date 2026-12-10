// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Paper Blossoms';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get importCharacterTooltip => 'Importer un personnage';

  @override
  String get newCharacter => 'Nouveau personnage';

  @override
  String get noCharactersYet =>
      'Aucun personnage pour l’instant.\nCréez-en un pour commencer votre histoire.';

  @override
  String deleteCharacterTitle(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String get deleteCannotBeUndone => 'Cette action est irréversible.';

  @override
  String rankN(int rank) {
    return 'Rang $rank';
  }

  @override
  String get toolsTitle => 'Outils';

  @override
  String get languageSection => 'Langue';

  @override
  String get appearanceSection => 'Apparence';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeSystem => 'Système';

  @override
  String get rulesTextSection => 'Textes de règles';

  @override
  String get editRulesDescriptions => 'Modifier les descriptions de règles';

  @override
  String get editRulesDescriptionsSubtitle =>
      'Les données fournies ne contiennent aucun texte de règles. Si vous possédez les livres, saisissez vos propres descriptions ici ; elles apparaîtront dans l’éditeur et sur la fiche PDF.';

  @override
  String get importDescriptions => 'Importer des descriptions…';

  @override
  String get importDescriptionsSubtitle =>
      'Fusionne les descriptions d’un fichier JSON exporté ou du user_descriptions.csv du Paper Blossoms original ; les entrées importées remplacent celles du même nom.';

  @override
  String get exportDescriptions => 'Exporter les descriptions…';

  @override
  String get exportDescriptionsSubtitle =>
      'Enregistre toutes les descriptions dans un fichier JSON pour sauvegarde ou partage.';

  @override
  String get homebrewSection => 'Contenu maison';

  @override
  String get homebrewFolder => 'Dossier de contenu maison';

  @override
  String homebrewFolderSubtitle(String path) {
    return '$path\n\nDéposez-y des fichiers JSON nommés comme les données fournies (weapons.json, titles.json, techniques.json, …) avec la même structure ; les entrées sont fusionnées après le contenu officiel au lancement.';
  }

  @override
  String get reloadHomebrew => 'Recharger le contenu maison';

  @override
  String get nothingMergedThisSession => 'Rien n’a été fusionné cette session.';

  @override
  String mergedFiles(String files) {
    return 'Fusionné : $files';
  }

  @override
  String get noHomebrewFilesFound => 'Aucun fichier de contenu maison trouvé.';

  @override
  String get horSection => 'Heroes of Rokugan';

  @override
  String get horModeTitle => 'Mode Heroes of Rokugan';

  @override
  String get horModeSubtitle =>
      'Les nouveaux personnages suivent les règles de création de la campagne communautaire Heroes of Rokugan 5 (non officiel, sans affiliation avec la campagne ni Edge Studio). heroes-of-rokugan.net';

  @override
  String get wizErrHorRoninRing =>
      'Choisissez l\'augmentation d\'anneau du rōnin.';

  @override
  String get wizErrHorBackground => 'Choisissez un passé de rōnin.';

  @override
  String get wizErrHorBackgroundRing => 'Choisissez l\'anneau du passé.';

  @override
  String wizErrHorBackgroundSkill(int n) {
    return 'Choisissez la compétence $n du passé.';
  }

  @override
  String get wizErrHorService => 'Choisissez qui votre personnage sert.';

  @override
  String get wizErrHorQ5Skill => 'Choisissez une compétence liée à votre giri.';

  @override
  String get wizErrHorQ6Skill =>
      'Choisissez une compétence liée à votre ninjō (différente de la question 5).';

  @override
  String get wizErrHorAccessory => 'Choisissez un accessoire personnel.';

  @override
  String get wizErrHorHeritage => 'Choisissez un résultat d\'héritage.';

  @override
  String get wizErrHorQ19 =>
      'Choisissez la technique supplémentaire de la question 19.';

  @override
  String get wizErrHorOutfitItem =>
      'Choisissez quel objet de l\'équipement porte les qualités Sacré et Interdit.';

  @override
  String horRoninStatsLine(String skill, int status) {
    return 'Rōnin : +1 à un anneau au choix, +1 $skill, Statut $status';
  }

  @override
  String get horRoninRingLabel => 'Augmentation d\'anneau';

  @override
  String get horBackgroundLabel => 'Passé';

  @override
  String horBackgroundStatsLine(int glory, String wealth) {
    return 'Gloire $glory, richesse de départ $wealth';
  }

  @override
  String get horBackgroundRingLabel => 'Anneau du passé';

  @override
  String horBackgroundSkillN(int n) {
    return 'Compétence du passé $n';
  }

  @override
  String get horAllSchoolSkills => '+1 à chaque compétence de départ :';

  @override
  String get horServiceLabel => 'Service';

  @override
  String get horRelatedSkill => 'Compétence liée (+1)';

  @override
  String get horQ7Positive =>
      '+5 de gloire et 1 rang dans une compétence d\'une autre famille de votre clan';

  @override
  String get horQ7Negative =>
      '−5 de gloire et 1 rang dans une compétence qu\'aucune famille de votre clan ne propose';

  @override
  String get horQ8Pos =>
      '+5 d\'honneur et 1 rang dans une compétence traditionnelle de samouraï';

  @override
  String get horQ8Neg =>
      '−3 d\'honneur et 1 rang dans une compétence indigne d\'un samouraï';

  @override
  String get horAccessoryRarity7 =>
      'Accessoire personnel (pas une arme, rareté 7 ou moins)';

  @override
  String get horHeritageLabel => 'Héritage (choisissez-en un)';

  @override
  String get horQ19TechniqueLabel =>
      'Technique supplémentaire (rang d\'école 1)';

  @override
  String horCampaignTitleLine(String title, int stipend) {
    return 'Titre de campagne : $title — Statut fixé à 40, solde de $stipend koku par module.';
  }

  @override
  String get horInstallPack => 'Installer le pack d\'errata';

  @override
  String get horInstallPackSubtitle =>
      'Copie les erratas d\'écoles et les modifications d\'équipement de la campagne dans votre dossier de contenu maison. Ils s\'appliquent à toutes les parties jusqu\'au retrait.';

  @override
  String get horRemovePack => 'Retirer le pack d\'errata';

  @override
  String get horRemovePackSubtitle =>
      'Ne retire que les entrées installées par le pack ; votre propre contenu maison est conservé.';

  @override
  String horPackInstalledMsg(int count) {
    return 'Pack d\'errata HoR installé ($count écoles).';
  }

  @override
  String get horPackRemovedMsg => 'Pack d\'errata HoR retiré.';

  @override
  String get aboutSection => 'À propos';

  @override
  String get aboutApp => 'À propos de Paper Blossoms';

  @override
  String get aboutAppSubtitle => 'Version, crédits et licences.';

  @override
  String get aboutTagline =>
      'Un générateur de personnages pour La Légende des Cinq Anneaux 5e édition.';

  @override
  String get aboutPortNote =>
      'Portage Flutter de l’application de bureau PaperBlossoms d’origine, par le même développeur.';

  @override
  String get aboutLegalese =>
      'Projet de fans, sans affiliation avec Fantasy Flight Games, Edge Studio ou Asmodee. La Légende des Cinq Anneaux et tout le contenu associé sont la propriété de Fantasy Flight Games.';

  @override
  String importedDescriptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descriptions importées.',
      one: '1 description importée.',
    );
    return '$_temp0';
  }

  @override
  String exportedDescriptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descriptions exportées.',
      one: '1 description exportée.',
    );
    return '$_temp0';
  }

  @override
  String get couldNotReadDescriptionsFile =>
      'Impossible de lire ce fichier comme descriptions JSON ou CSV.';

  @override
  String get noDescriptionsToExport => 'Aucune description à exporter.';

  @override
  String get exportDescriptionsTitle => 'Exporter les descriptions';

  @override
  String get exportIncludeEmpty => 'Inclure les entrées vides';

  @override
  String get exportIncludeEmptySubtitle =>
      'Ajoute chaque entrée descriptible avec un texte vide, à remplir hors de l’application.';

  @override
  String importedDescriptionsSummary(int count, int added, int updated) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descriptions importées',
      one: '1 description importée',
    );
    return '$_temp0 (nouvelles : $added, mises à jour : $updated).';
  }

  @override
  String get noFilledDescriptionsInFile =>
      'Ce fichier ne contient aucune description remplie à importer.';

  @override
  String get unknownDescriptionNamesTitle => 'Noms inconnus';

  @override
  String unknownDescriptionNamesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count entrées importées ne correspondent à aucun nom connu et n’apparaîtront pas dans l’application :',
      one:
          '1 entrée importée ne correspond à aucun nom connu et n’apparaîtra pas dans l’application :',
    );
    return '$_temp0';
  }

  @override
  String get deleteAllDescriptions => 'Supprimer toutes les descriptions';

  @override
  String deleteAllDescriptionsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supprime les $count descriptions que vous avez saisies.',
      one: 'Supprime la description que vous avez saisie.',
    );
    return '$_temp0';
  }

  @override
  String get tabCharacter => 'Personnage';

  @override
  String get tabBackground => 'Passé';

  @override
  String get tabTraits => 'Traits';

  @override
  String get tabBonds => 'Liens';

  @override
  String get tabTechniques => 'Techniques';

  @override
  String get tabEquipment => 'Équipement';

  @override
  String get tabAdvancement => 'Progression';

  @override
  String get unnamedSamurai => 'Samouraï sans nom';

  @override
  String get saved => 'Enregistré';

  @override
  String get save => 'Enregistrer';

  @override
  String get saveUnsavedTooltip =>
      'Enregistrer (modifications non enregistrées)';

  @override
  String get exportTooltip => 'Exporter';

  @override
  String get printExportPdf => 'Imprimer / exporter la fiche PDF…';

  @override
  String get shareCharacterJson => 'Partager le personnage en JSON…';

  @override
  String get fullSkillTableOnSheet =>
      'Table complète des compétences sur la fiche';

  @override
  String get portraitOnSheet => 'Portrait sur la fiche';

  @override
  String get unsavedChanges => 'Modifications non enregistrées';

  @override
  String get saveBeforeClosing => 'Enregistrer ce personnage avant de fermer ?';

  @override
  String get keepEditing => 'Continuer l’édition';

  @override
  String get discard => 'Abandonner';

  @override
  String get saveAndClose => 'Enregistrer et fermer';

  @override
  String get characterExported => 'Personnage exporté.';

  @override
  String get nameLabel => 'Nom';

  @override
  String get familyLabel => 'Famille';

  @override
  String get noClan => 'Sans clan';

  @override
  String get noSchool => 'Sans école';

  @override
  String get socialStandingSection => 'Position sociale';

  @override
  String get honor => 'Honneur';

  @override
  String get glory => 'Gloire';

  @override
  String get statusLabel => 'Statut';

  @override
  String get wealthSection => 'Fortune';

  @override
  String get koku => 'Koku';

  @override
  String get bu => 'Bu';

  @override
  String get zeni => 'Zeni';

  @override
  String get abilitiesSection => 'Capacités';

  @override
  String get noAbilitiesYet => 'Aucune capacité pour l’instant.';

  @override
  String get ringsSection => 'Anneaux';

  @override
  String get derivedAttributesSection => 'Attributs dérivés';

  @override
  String get endurance => 'Endurance';

  @override
  String get composure => 'Sang-froid';

  @override
  String get focusStat => 'Concentration';

  @override
  String get vigilance => 'Vigilance';

  @override
  String get schoolRank => 'Rang d’école';

  @override
  String get fatigueStrifeSection => 'Fatigue et Conflit';

  @override
  String fatigueOf(int max) {
    return 'Fatigue / $max';
  }

  @override
  String strifeOf(int max) {
    return 'Conflit / $max';
  }

  @override
  String get clearAllFatigue => 'Effacer toute la fatigue';

  @override
  String get recover => 'Récupérer';

  @override
  String get clearAllStrife => 'Effacer tout le conflit';

  @override
  String get unmask => 'Se démasquer';

  @override
  String get conditionsSection => 'États';

  @override
  String get addCondition => 'Ajouter un état';

  @override
  String get noConditions => 'Aucun état.';

  @override
  String get incapacitatedRule =>
      'La fatigue dépasse l’endurance : aucune action nécessitant un test et aucune défense contre les dégâts.';

  @override
  String get compromisedRule =>
      'Le conflit dépasse le sang-froid : impossible de conserver des dés montrant du conflit ; la vigilance compte pour 1.';

  @override
  String get criticalStrike => 'Coup critique…';

  @override
  String get skillsSection => 'Compétences';

  @override
  String get heritageSection => 'Héritage';

  @override
  String get ninjoSection => 'Ninjō (désir personnel)';

  @override
  String get giriSection => 'Giri (devoir)';

  @override
  String get notesSection => 'Notes';

  @override
  String get add => 'Ajouter';

  @override
  String get remove => 'Retirer';

  @override
  String get undo => 'Annuler';

  @override
  String removedName(String name) {
    return '$name retiré';
  }

  @override
  String get unknownCustomSection =>
      'Inconnu (personnalisé ou données manquantes)';

  @override
  String get bondsSection => 'Liens';

  @override
  String get addBond => 'Ajouter un lien';

  @override
  String get noBondsYet =>
      'Aucun lien noué pour l’instant — touchez + pour en ajouter.';

  @override
  String get rankLabel => 'Rang';

  @override
  String get techniquesSection => 'Techniques';

  @override
  String get noTechniquesYet => 'Aucune technique connue pour l’instant.';

  @override
  String restrictionLabel(String restriction) {
    return 'Restriction : $restriction';
  }

  @override
  String get customOrUnknownTechnique => 'Technique personnalisée ou inconnue';

  @override
  String get weaponsSection => 'Armes';

  @override
  String get armorSection => 'Armures';

  @override
  String get personalEffectsSection => 'Effets personnels';

  @override
  String get addItem => 'Ajouter un objet';

  @override
  String get noWeaponsYet =>
      'Aucune arme pour l’instant — touchez + pour en ajouter.';

  @override
  String get noArmorYet =>
      'Aucune armure pour l’instant — touchez + pour en ajouter.';

  @override
  String get noPersonalEffectsYet =>
      'Aucun effet personnel pour l’instant — touchez + pour en ajouter.';

  @override
  String gripStats(
    String grip,
    int min,
    int max,
    String damage,
    String deadliness,
  ) {
    return '$grip : Portée $min-$max · Dég $damage · Mor $deadliness';
  }

  @override
  String armorStats(int physical, int supernatural) {
    return 'Physique $physical · Surnaturel $supernatural';
  }

  @override
  String priceLine(int price, String unit, int rarity) {
    return '$price $unit · Rareté $rarity';
  }

  @override
  String get colName => 'Nom';

  @override
  String get colCategory => 'Catégorie';

  @override
  String get colSkill => 'Compétence';

  @override
  String get colGrip => 'Prise';

  @override
  String get colRange => 'Portée';

  @override
  String get colDamage => 'Dég';

  @override
  String get colDeadliness => 'Mor';

  @override
  String get colQualities => 'Qualités';

  @override
  String get colPhysical => 'Physique';

  @override
  String get colSupernatural => 'Surnaturel';

  @override
  String addedAdvanceRankUp(String name, int rank) {
    return '$name ajouté — le rang d’école passe à $rank !';
  }

  @override
  String addedAdvance(String name, int cost, String track) {
    return '$name ajouté — $cost XP ($track)';
  }

  @override
  String get xpInRank => 'XP dans le rang';

  @override
  String get xpSpentLabel => 'XP dépensés';

  @override
  String get noTitleInProgress => 'Aucun titre en cours';

  @override
  String currentTitleLine(String title, int xp, int total) {
    return 'Titre en cours : $title — $xp / $total XP';
  }

  @override
  String curriculumSection(String school) {
    return 'Cursus — $school';
  }

  @override
  String get noSchoolFallback => 'sans école';

  @override
  String get addAdvance => 'Ajouter une amélioration';

  @override
  String get noSchoolNoCurriculum =>
      'Aucune école choisie, donc pas de cursus.';

  @override
  String get currentLabel => 'actuel';

  @override
  String skillRankLabel(int rank) {
    return 'rang $rank';
  }

  @override
  String get specialAccess => 'accès spécial';

  @override
  String ranksRange(int min, int max) {
    return 'rangs $min-$max';
  }

  @override
  String get atRank5 => 'Au rang 5';

  @override
  String get atRank6 => 'Au rang 6';

  @override
  String get bonusCurriculumSection => 'Compétences bonus du cursus';

  @override
  String get addBonusCurriculumSkill =>
      'Ajouter une compétence bonus au cursus';

  @override
  String get bonusSkillLimitReached =>
      'Tous les choix pour votre rang d’école sont utilisés';

  @override
  String bonusSkillsChosen(int chosen, int allowed) {
    return '$chosen / $allowed choisies';
  }

  @override
  String get noBonusSkillsYet =>
      'Aucune compétence bonus choisie pour l’instant.';

  @override
  String get alreadyLearnedLabel => 'Déjà appris';

  @override
  String get buyThisAdvance => 'Acheter cette amélioration';

  @override
  String get titlesSection => 'Titres';

  @override
  String get addTitle => 'Ajouter un titre';

  @override
  String get finishCurrentTitleFirst => 'Terminez d’abord le titre en cours';

  @override
  String get noTitlesYet =>
      'Aucun titre pour l’instant — touchez + pour en ajouter.';

  @override
  String get inProgressLabel => 'En cours';

  @override
  String completedWithAbility(String ability) {
    return 'Terminé — $ability';
  }

  @override
  String maxRankLabel(int rank) {
    return 'rang max $rank';
  }

  @override
  String get advancesTakenSection => 'Améliorations acquises';

  @override
  String get noAdvancesYet =>
      'Aucune amélioration achetée pour l’instant — touchez + ou une entrée du cursus.';

  @override
  String advanceSubtitle(String type, String track, int cost) {
    return '$type · $track · $cost XP';
  }

  @override
  String get addAdvanceTitle => 'Ajouter une amélioration';

  @override
  String get advTypeSkill => 'Compétence';

  @override
  String get advTypeRing => 'Anneau';

  @override
  String get advTypeTechnique => 'Technique';

  @override
  String get advanceSection => 'Amélioration';

  @override
  String get groupLabel => 'Groupe';

  @override
  String get allGroups => 'Tous les groupes';

  @override
  String get mahoWarning =>
      'Le mahō est interdit. L’apprendre a des conséquences.';

  @override
  String get typeToFilter => 'Tapez pour filtrer';

  @override
  String get clearFilter => 'Effacer le filtre';

  @override
  String techSubtitle(String subcategory, int rank, int xp) {
    return '$subcategory · Rang $rank · $xp XP';
  }

  @override
  String get ignoreRestrictions =>
      'Ignorer les restrictions (rang, accès d’école)';

  @override
  String get trackSection => 'Voie';

  @override
  String get trackCurriculumLabel => 'Cursus';

  @override
  String get trackTitleLabel => 'Titre';

  @override
  String get trackFreeLabel => 'Libre (sans coût en XP)';

  @override
  String get reasonOptional => 'Raison (facultatif)';

  @override
  String get halfXpLabel => 'Demi-XP (remise d’école/de titre)';

  @override
  String get chooseAnAdvance => 'Choisissez une amélioration.';

  @override
  String alreadyLearnedError(String name) {
    return '« $name » est déjà appris.';
  }

  @override
  String costXp(int cost) {
    return 'Coût : $cost XP';
  }

  @override
  String get addItemTitle => 'Ajouter un objet';

  @override
  String get itemWeapon => 'Arme';

  @override
  String get itemArmor => 'Armure';

  @override
  String get itemPersonalEffect => 'Effet personnel';

  @override
  String get chooseWeapon => 'Choisir une arme';

  @override
  String get chooseArmor => 'Choisir une armure';

  @override
  String get choosePersonalEffect => 'Choisir un effet personnel';

  @override
  String weaponPickSubtitle(
    String category,
    String skill,
    String damage,
    String deadliness,
  ) {
    return '$category · $skill · Dég $damage · Mor $deadliness';
  }

  @override
  String get chooseFromBook => 'Choisir dans le livre…';

  @override
  String get changeBaseItem => 'Changer l’objet de base…';

  @override
  String get customItem => 'Objet personnalisé';

  @override
  String get detailsSection => 'Détails';

  @override
  String get priceLabel => 'Prix';

  @override
  String get rarityLabel => 'Rareté';

  @override
  String get qualitiesCommaSeparated => 'Qualités (séparées par des virgules)';

  @override
  String addNGrips(int count) {
    return 'Ajouter ($count prises)';
  }

  @override
  String gripEditorLabel(String grip) {
    return 'Prise : $grip';
  }

  @override
  String get minRange => 'Portée min';

  @override
  String get maxRange => 'Portée max';

  @override
  String get damageLabel => 'Dégâts';

  @override
  String get deadlinessLabel => 'Létalité';

  @override
  String get addTrait => 'Ajouter un trait';

  @override
  String addCategoryLower(String category) {
    return 'Ajouter : $category';
  }

  @override
  String get addBondTitle => 'Ajouter un lien';

  @override
  String get addTitleTitle => 'Ajouter un titre';

  @override
  String xpAmount(int xp) {
    return '$xp XP';
  }

  @override
  String get criticalStrikeTitle => 'Coup critique';

  @override
  String get severityLabel => 'Gravité (létalité de la source)';

  @override
  String get razorEdgedLabel => 'L’attaque était Affûtée';

  @override
  String get ringUsedToResist => 'Anneau utilisé pour résister';

  @override
  String get ringResistHelper =>
      'Anneau de posture en conflit, au choix en narration';

  @override
  String get tnFitnessCheck => 'Test de Forme physique ND 1 réussi';

  @override
  String get rollOwnDice => 'Lancez vos propres dés et saisissez le résultat';

  @override
  String get bonusSuccessesLabel =>
      'Succès bonus (gravité −1 chacun, en plus du −1)';

  @override
  String finalSeverityLine(int severity, String band) {
    return 'Gravité finale $severity — $band';
  }

  @override
  String get apply => 'Appliquer';

  @override
  String chooseScarTitle(String band, String ring) {
    return '$band : choisissez une cicatrice ($ring)';
  }

  @override
  String severityResult(int severity, String band, String effect) {
    return 'Gravité $severity : $band — $effect';
  }

  @override
  String get rulesDescriptionsTitle => 'Descriptions de règles';

  @override
  String get shortDescriptionLabel => 'Description courte';

  @override
  String get fullDescriptionLabel => 'Description complète';

  @override
  String get searchHint => 'Rechercher…';

  @override
  String get withText => 'Avec texte';

  @override
  String get wizPart1 => 'Partie 1 : Clan et famille';

  @override
  String get wizPart2 => 'Partie 2 : Rôle et école';

  @override
  String get wizPart3 => 'Partie 3 : Honneur et gloire';

  @override
  String get wizPart4 => 'Partie 4 : Forces et faiblesses';

  @override
  String get wizPart5 => 'Partie 5 : Personnalité et comportement';

  @override
  String get wizPart6 => 'Partie 6 : Ascendance et famille';

  @override
  String get wizPart7 => 'Partie 7 : Mort';

  @override
  String get wizErrChooseClan => 'Choisissez un clan (question 1).';

  @override
  String get wizErrChooseFamily => 'Choisissez une famille (question 2).';

  @override
  String get wizErrChooseFamilyRing =>
      'Choisissez l’augmentation d’anneau de votre famille.';

  @override
  String get wizErrChooseRegion => 'Choisissez une région (question 1).';

  @override
  String get wizErrChooseUpbringing => 'Choisissez une éducation (question 2).';

  @override
  String get wizErrChooseUpbringingRing =>
      'Choisissez l’augmentation d’anneau de votre éducation.';

  @override
  String wizErrChooseUpbringingSkill(int n) {
    return 'Choisissez la compétence d’éducation $n.';
  }

  @override
  String get wizErrChooseSchool => 'Choisissez une école.';

  @override
  String get wizErrInsufficientSkills =>
      'Compétences sélectionnées insuffisantes.';

  @override
  String get wizErrSchoolRings =>
      'Choisissez les augmentations d’anneaux de votre école.';

  @override
  String get wizErrStandoutRing => 'Choisissez votre anneau distinctif.';

  @override
  String get wizErrStartingTechniques => 'Choisissez vos techniques de départ.';

  @override
  String get wizErrQ7Option => 'Choisissez une option pour la question 7.';

  @override
  String get wizErrQ7Skill => 'Choisissez une compétence pour la question 7.';

  @override
  String get wizErrQ8Option => 'Choisissez une option pour la question 8.';

  @override
  String get wizErrQ8Skill => 'Choisissez une compétence pour la question 8.';

  @override
  String get wizErrQ8Item => 'Choisissez un objet pour la question 8.';

  @override
  String get wizErrDistinction => 'Choisissez une distinction (question 9).';

  @override
  String get wizErrAdversity => 'Choisissez une adversité (question 10).';

  @override
  String get wizErrPassion => 'Choisissez une passion (question 11).';

  @override
  String get wizErrAnxiety => 'Choisissez une anxiété (question 12).';

  @override
  String get wizErrQ13Option => 'Choisissez une option pour la question 13.';

  @override
  String get wizErrQ13Advantage =>
      'Choisissez un avantage pour la question 13.';

  @override
  String get wizErrQ13DisadvSkill =>
      'Choisissez un désavantage et une compétence pour la question 13.';

  @override
  String get wizErrQ16Item =>
      'Choisissez un objet souvenir pour la question 16.';

  @override
  String get wizErrReplacementRings =>
      'Veuillez sélectionner un ou des anneaux de remplacement.';

  @override
  String get wizErrReplacementSkills =>
      'Veuillez sélectionner une ou des compétences de remplacement.';

  @override
  String get wizDiscardTitle => 'Abandonner ce personnage ?';

  @override
  String get wizDiscardBody => 'Vos réponses seront perdues.';

  @override
  String get wizSummaryTooltip => 'Anneaux et compétences en cours';

  @override
  String get wizNoSkillsYet => 'Aucune compétence pour l’instant.';

  @override
  String wizStepOf(int page, int total) {
    return 'Étape $page sur $total';
  }

  @override
  String get back => 'Retour';

  @override
  String get next => 'Suivant';

  @override
  String get finish => 'Terminer';

  @override
  String get characterTypeLabel => 'Type de personnage';

  @override
  String get wizQ1Clan => '1. À quel clan votre personnage appartient-il ?';

  @override
  String get clanLabel => 'Clan';

  @override
  String clanStatsLine(
    String ring,
    String skill,
    int status,
    String reference,
  ) {
    return '+1 $ring · +1 $skill · Statut $status · $reference';
  }

  @override
  String get wizQ2Family =>
      '2. À quelle famille votre personnage appartient-il ?';

  @override
  String familyStatsLine(String skills, int glory, int wealth) {
    return '+1 $skills · Gloire $glory · Fortune $wealth koku';
  }

  @override
  String get familyRingIncrease => 'Augmentation d’anneau de la famille';

  @override
  String get wizQ1Region => '1. D’où vient votre personnage ?';

  @override
  String get regionLabel => 'Région';

  @override
  String get wizQ2Upbringing =>
      '2. Quelle a été l’éducation de votre personnage ?';

  @override
  String get upbringingLabel => 'Éducation';

  @override
  String get upbringingRingIncrease => 'Augmentation d’anneau de l’éducation';

  @override
  String upbringingSkillN(int n) {
    return 'Compétence d’éducation $n';
  }

  @override
  String get wizQ3Samurai =>
      '3. Quelle est votre école, et de quels rôles relève-t-elle ?';

  @override
  String get wizQ3Ronin =>
      '3. Quelle est votre école, et quels sont ses rôles associés ?';

  @override
  String get showSchoolsOutsideClan => 'Afficher les écoles hors de mon clan';

  @override
  String get schoolLabel => 'École';

  @override
  String schoolStatsLine(String roles, int honor, String reference) {
    return '$roles · Honneur $honor · $reference';
  }

  @override
  String get kitsuneImpersonate => 'École à imiter (source de l’équipement)';

  @override
  String get additionalBurden => 'Fardeau supplémentaire';

  @override
  String chooseSchoolSkills(int size, int chosen) {
    return 'Choisissez $size compétences d’école ($chosen choisies)';
  }

  @override
  String get schoolRingIncreases => 'Augmentations d’anneaux de l’école';

  @override
  String fixedRings(String rings) {
    return 'Fixe : +1 $rings';
  }

  @override
  String get ringOfYourChoice => 'Anneau de votre choix';

  @override
  String get wizQ4Samurai =>
      '4. Comment vous distinguez-vous au sein de votre école ? (+1 anneau)';

  @override
  String get wizQ4Ronin =>
      '4. Qu’est-ce qui vous attire des ennuis — et vous en sort ? (+1 anneau)';

  @override
  String get standoutRing => 'Anneau distinctif';

  @override
  String get describeIt => 'Décrivez-le';

  @override
  String startingTechniqueFixed(String name) {
    return 'Technique de départ : $name';
  }

  @override
  String get chooseStartingTechnique => 'Choisissez une technique de départ';

  @override
  String chooseTechniqueFrom(String group) {
    return 'Choisissez une technique de départ : $group';
  }

  @override
  String get startingOutfit => 'Équipement de départ';

  @override
  String get chooseAnItem => 'Choisissez un objet';

  @override
  String includedItems(String items) {
    return 'Inclus : $items';
  }

  @override
  String get wizQ5Samurai =>
      '5. Qui est votre seigneur, et quel est votre devoir envers lui ? (Giri)';

  @override
  String get wizQ5Ronin =>
      '5. Quel est votre passé, et comment vous affecte-t-il ?';

  @override
  String get answerLabel => 'Réponse';

  @override
  String get wizQ6Samurai =>
      '6. À quoi aspirez-vous, et en quoi cela pourrait-il gêner votre devoir ? (Ninjō)';

  @override
  String get wizQ6Ronin =>
      '6. À quoi aspirez-vous, et en quoi votre passé pourrait-il influer sur votre Ninjō ?';

  @override
  String get wizQ7Samurai => '7. Quelle est votre relation avec votre clan ?';

  @override
  String get wizQ7Ronin => '7. Pour quoi êtes-vous connu ?';

  @override
  String get q7Positive => 'Positive (+5 Gloire)';

  @override
  String get q7Negative =>
      'Négative (+1 rang dans une compétence que vous n’avez pas)';

  @override
  String get wizQ8 => '8. Que pensez-vous du Bushidō ?';

  @override
  String get q8Pos => 'Croyance orthodoxe inébranlable (+10 Honneur)';

  @override
  String get q8Mid => 'Survivant pragmatique (un objet de rareté 5 ou moins)';

  @override
  String get q8Neg => 'S’écarte des croyances communes (+1 rang de compétence)';

  @override
  String get itemLabel => 'Objet';

  @override
  String get wizQ9 =>
      '9. Quel est votre plus grand accomplissement à ce jour ? (Distinction)';

  @override
  String get distinctionLabel => 'Distinction';

  @override
  String get wizQ10 =>
      '10. Qu’est-ce qui retient votre personnage ? (Adversité)';

  @override
  String get adversityLabel => 'Adversité';

  @override
  String get wizQ11 => '11. Quelle activité vous apaise ? (Passion)';

  @override
  String get passionLabel => 'Passion';

  @override
  String get wizQ12 =>
      '12. Quelle inquiétude ou peur vous empêche de dormir ? (Anxiété)';

  @override
  String get anxietyLabel => 'Anxiété';

  @override
  String get wizQ13 =>
      '13. Qui est la personne en qui vous avez le plus confiance, et quelle est la nature de cette relation ?';

  @override
  String get q13GainAdvantage => 'Gagner un avantage';

  @override
  String get q13GainDisadvantage =>
      'Gagner un désavantage et +1 rang de compétence';

  @override
  String get advantageLabel => 'Avantage';

  @override
  String get disadvantageLabel => 'Désavantage';

  @override
  String get describeRelationship => 'Décrivez la relation';

  @override
  String get wizQ14Samurai =>
      '14. Que remarque-t-on d’abord en vous rencontrant ?';

  @override
  String get wizQ14Ronin =>
      '14. Quel est le bien le plus précieux de votre personnage ?';

  @override
  String get possessionRarity5 => 'Possession (rareté 5 ou moins)';

  @override
  String get wizQ15 =>
      '15. Comment réagissez-vous aux situations stressantes ?';

  @override
  String get wizQ16Samurai =>
      '16. Quelles sont vos relations préexistantes avec les autres clans, familles, organisations et traditions ?';

  @override
  String get wizQ16Ronin =>
      '16. Quelles sont vos relations avec votre famille, les clans, les paysans et les autres ?';

  @override
  String get mementoRarity7 => 'Objet souvenir (rareté 7 ou moins)';

  @override
  String get describeThem => 'Décrivez-les';

  @override
  String get wizQ17Parents =>
      '17. Comment vos parents vous décriraient-ils ? (+1 rang de compétence)';

  @override
  String get wizQ17Raised => '18. Qui vous a élevé ? (+1 rang de compétence)';

  @override
  String get wizQ17Bond => '17. Avec qui partagez-vous un lien ?';

  @override
  String get bondLabel => 'Lien';

  @override
  String get wizQ18Ancestry =>
      '18. Quel est votre devoir envers votre famille, et quel ancêtre incarnez-vous ?';

  @override
  String get heritageTable => 'Table d’héritage';

  @override
  String ancestorN(int n) {
    return 'Ancêtre $n';
  }

  @override
  String get rollTooltip => 'Lancer (1d10)';

  @override
  String heritageHeader(String name) {
    return 'Héritage : $name';
  }

  @override
  String grantedLabel(String name) {
    return 'Accordé : $name';
  }

  @override
  String get bonusSkill => 'Compétence bonus';

  @override
  String get traitGained => 'Trait gagné';

  @override
  String get heirloomCategory => 'Catégorie d’héritage';

  @override
  String get lostHeirloomCategory => 'Catégorie d’héritage perdu';

  @override
  String get techniqueGroupLabel => 'Groupe de techniques';

  @override
  String get effectLabel => 'Effet';

  @override
  String get giftLabel => 'Don';

  @override
  String get ringToRaise => 'Anneau à augmenter';

  @override
  String get ringToLower => 'Anneau à réduire';

  @override
  String get qualityYourChoice => 'Qualité (votre choix)';

  @override
  String get qualityGmChoice => 'Qualité (choix du MJ)';

  @override
  String get wizQ19 => '19. Quel est votre nom ?';

  @override
  String get personalNameLabel => 'Nom personnel';

  @override
  String get wizQ20 => '20. Comment votre personnage devrait-il mourir ?';

  @override
  String get answerOptional => 'Réponse (facultatif)';

  @override
  String ringOverflowMsg(int n) {
    return 'Un anneau dépasse le plafond de création de 3. Choisissez $n anneau(x) de remplacement :';
  }

  @override
  String skillOverflowMsg(int n) {
    return 'Une compétence dépasse le plafond de création de 3. Choisissez $n compétence(s) de remplacement :';
  }

  @override
  String replacementRingN(int n) {
    return 'Anneau de remplacement $n';
  }

  @override
  String replacementSkillN(int n) {
    return 'Compétence de remplacement $n';
  }

  @override
  String get readyHeader => 'Prêt';

  @override
  String get finishCreates => 'Terminer crée le personnage et ouvre l’éditeur.';

  @override
  String get ok => 'OK';

  @override
  String get tapToTypeValue => 'Touchez pour saisir une valeur';

  @override
  String get unlockIdentityTooltip =>
      'Déverrouiller nom, famille, ninjō et giri';

  @override
  String get lockIdentityTooltip => 'Verrouiller nom, famille, ninjō et giri';

  @override
  String get changePortraitTooltip =>
      'Touchez pour changer le portrait, appui long pour le retirer';

  @override
  String get addPortraitTooltip => 'Touchez pour ajouter un portrait';

  @override
  String get pdfFatigueStrifeConditions => 'Fatigue, Conflit et États';

  @override
  String get pdfWealthProgress => 'Fortune et progression';

  @override
  String pdfWealthLine(
    int koku,
    int bu,
    int zeni,
    int spent,
    int total,
    int inRank,
  ) {
    return 'Fortune : $koku koku, $bu bu, $zeni zeni    ·    XP : $spent dépensés / $total au total    ·    XP dans le rang : $inRank';
  }

  @override
  String pdfTitlePart(String title, int xp) {
    return '    ·    Titre : $title ($xp XP)';
  }

  @override
  String get pdfTraitsHeader => 'Distinctions et Adversités';

  @override
  String get sheetStyleTitle => 'Style de la fiche de personnage';

  @override
  String get sheetStyleSubtitle =>
      'Mise en page utilisée pour l\'impression et l\'export PDF.';

  @override
  String get sheetStyleMinimalist => 'Minimaliste';

  @override
  String get sheetStyleStructured => 'Structurée';

  @override
  String pdfPageOf(int page, int total) {
    return 'Page $page / $total';
  }

  @override
  String get pdfVoidPoints => 'Points de Vide';

  @override
  String get pdfOverflow => 'Excédent';

  @override
  String get pdfApproaches => 'Approches';

  @override
  String get pdfApproachArtisan => 'Artisanat';

  @override
  String get pdfApproachSocial => 'Social';

  @override
  String get pdfApproachScholar => 'Érudition';

  @override
  String get pdfApproachMartial => 'Martial';

  @override
  String get pdfApproachTrade => 'Commerce';

  @override
  String get pdfApproachArtisanAir => 'Affiner';

  @override
  String get pdfApproachArtisanEarth => 'Restaurer';

  @override
  String get pdfApproachArtisanFire => 'Inventer';

  @override
  String get pdfApproachArtisanWater => 'Adapter';

  @override
  String get pdfApproachArtisanVoid => 'Harmoniser';

  @override
  String get pdfApproachSocialAir => 'Duper';

  @override
  String get pdfApproachSocialEarth => 'Raisonner';

  @override
  String get pdfApproachSocialFire => 'Inciter';

  @override
  String get pdfApproachSocialWater => 'Charmer';

  @override
  String get pdfApproachSocialVoid => 'Éclairer';

  @override
  String get pdfApproachScholarAir => 'Théoriser';

  @override
  String get pdfApproachScholarEarth => 'Mémoriser';

  @override
  String get pdfApproachScholarFire => 'Innover';

  @override
  String get pdfApproachScholarWater => 'Examiner';

  @override
  String get pdfApproachScholarVoid => 'Ressentir';

  @override
  String get pdfApproachMartialAir => 'Feinter';

  @override
  String get pdfApproachMartialEarth => 'Résister';

  @override
  String get pdfApproachMartialFire => 'Submerger';

  @override
  String get pdfApproachMartialWater => 'Esquiver';

  @override
  String get pdfApproachMartialVoid => 'Sacrifier';

  @override
  String get pdfApproachTradeAir => 'Arnaquer';

  @override
  String get pdfApproachTradeEarth => 'Produire';

  @override
  String get pdfApproachTradeFire => 'Presser';

  @override
  String get pdfApproachTradeWater => 'Échanger';

  @override
  String get pdfApproachTradeVoid => 'Subsister';

  @override
  String get pdfStancesHeader => 'Aide de jeu — Postures de conflit';

  @override
  String get colStance => 'Posture';

  @override
  String get colEffect => 'Effet';

  @override
  String get pdfStanceAir =>
      'Les tests d\'action d\'Attaque et d\'Intrigue qui vous ciblent augmentent leur ND de 1.';

  @override
  String get pdfStanceEarth =>
      'Les adversaires ne peuvent pas dépenser d\'Opportunité sur les tests d\'Attaque et d\'Intrigue qui vous ciblent pour infliger coups critiques ou états.';

  @override
  String get pdfStanceFire =>
      'Quand vous réussissez un test, gagnez un succès bonus supplémentaire.';

  @override
  String get pdfStanceWater =>
      'Une fois par tour, vous pouvez effectuer une action de Déplacement ou de Soutien supplémentaire ne demandant pas de test.';

  @override
  String get pdfStanceVoid =>
      'Vous ne subissez pas de Conflit des symboles de conflit sur vos tests.';

  @override
  String get pdfOtherCategory => 'Autres';

  @override
  String get pdfXpTotalLabel => 'XP au total';

  @override
  String pdfTitleBox(String title, int xp) {
    return 'Titre : $title ($xp XP)';
  }

  @override
  String get colAbility => 'Capacité';

  @override
  String get ninjoHeader => 'Ninjō';

  @override
  String get giriHeader => 'Giri';

  @override
  String get customSchools => 'Écoles personnalisées';

  @override
  String get customSchoolsSubtitle =>
      'Créez votre propre école avec les règles de Path of Waves (p. 76) et gérez les écoles maison.';

  @override
  String get homebrewFolderIos =>
      'Le dossier paperblossoms est visible dans l’app Fichiers (Sur mon iPhone/iPad). Déposez-y des fichiers JSON nommés comme les données incluses ; ils sont fusionnés au lancement.';

  @override
  String get homebrewFolderAndroid =>
      'Sur Android, le contenu maison se gère dans l’app ; utilisez le créateur d’école et son import/export.';

  @override
  String get sbStep1 => 'Étape 1 : Rôle de l’école';

  @override
  String get sbStep2 => 'Étape 2 : Affiliation et résumé';

  @override
  String get sbStep3 => 'Étape 3 : Capacité d’école';

  @override
  String get sbStep4 => 'Étape 4 : Augmentations d’anneaux';

  @override
  String get sbStep5 => 'Étape 5 : Compétences de départ';

  @override
  String get sbStep6 => 'Étape 6 : Techniques';

  @override
  String get sbStep7 => 'Étape 7 : Cursus et maîtrise';

  @override
  String get sbStep8 => 'Étape 8 : Équipement de départ';

  @override
  String get sbStep9 => 'Étape 9 : Nom et enregistrement';

  @override
  String get sbSaveSchool => 'Enregistrer l’école';

  @override
  String get sbSaveAnyway => 'Enregistrer';

  @override
  String get sbUnnamedSchool => '(école sans nom)';

  @override
  String get sbDiscardTitle => 'Abandonner cette école ?';

  @override
  String get sbDiscardBody => 'Vos réponses seront perdues.';

  @override
  String get sbErrChooseRole => 'Choisissez au moins un rôle.';

  @override
  String get sbErrAbilityName => 'Nommez la capacité d’école.';

  @override
  String get sbErrRings => 'Choisissez les deux augmentations d’anneaux.';

  @override
  String get sbErrNoSkills => 'Choisissez au moins une compétence.';

  @override
  String sbErrSkillPicks(int picks) {
    return 'L’école doit proposer au moins autant de compétences que les $picks qu’un joueur choisit.';
  }

  @override
  String sbWarnSkillCount(int count) {
    return 'La recette du livre pour ce rôle est de $count compétences (table 2–7).';
  }

  @override
  String get sbErrDirectiveAlone =>
      'Un choix « rareté … ou moins » doit être la seule option de sa ligne, sinon la création de personnage l’ignorera silencieusement.';

  @override
  String get sbAffiliationNone => 'Aucune (sans affiliation)';

  @override
  String get sbAffiliationCustom => 'Personnalisée…';

  @override
  String get sbErrCategory => 'Ouvrez au moins une catégorie de techniques.';

  @override
  String get sbErrChoiceSet =>
      'Chaque ligne de choix doit proposer des options, au moins autant que de choix.';

  @override
  String sbErrCurriculumIncomplete(int rank) {
    return 'Remplissez chaque progression des rangs 1 à 5 (le rang $rank a des cases vides).';
  }

  @override
  String get sbErrMasteryName => 'Nommez la capacité de maîtrise.';

  @override
  String get sbErrName => 'Nommez l’école.';

  @override
  String get sbOverrideBundledTitle => 'Remplacer l’école officielle ?';

  @override
  String sbOverrideBundledBody(String name) {
    return '« $name » correspond à une école officielle ; votre version maison la remplacera jusqu’à sa suppression.';
  }

  @override
  String get sbOverwriteHomebrewTitle => 'Écraser l’école maison ?';

  @override
  String sbOverwriteHomebrewBody(String name) {
    return 'Une école maison nommée « $name » existe déjà.';
  }

  @override
  String get sbRolesQuestion => 'Quel(s) rôle(s) l’école incarne-t-elle ?';

  @override
  String get sbRolesHelp =>
      'Choisissez un ou deux rôles (jusqu’à trois pour une école complexe). Le rôle principal détermine les tables suggérées qui préremplissent les étapes suivantes.';

  @override
  String get sbWarnThreeRoles => 'Le livre recommande au plus deux rôles.';

  @override
  String get sbRolesOrder => 'Ordre des rôles';

  @override
  String get sbPrimaryRole => 'Rôle principal';

  @override
  String get sbMakePrimary => 'Rendre principal';

  @override
  String get sbAffiliationQuestion =>
      'À quel clan ou faction l’école est-elle associée ?';

  @override
  String get sbCustomAffiliationLabel => 'Affiliation personnalisée';

  @override
  String get sbNoteRonin =>
      'Une école Rōnin apparaît pour les personnages rōnin et paysans dans l’assistant Nouveau personnage.';

  @override
  String get sbNoteNoAffiliation =>
      'Une école sans affiliation n’est accessible que via la case « toute école » de l’assistant Nouveau personnage.';

  @override
  String get sbNoteCustomAffiliation =>
      'Une faction personnalisée ne correspond à aucun clan ni région : l’école n’est accessible que via la case « toute école » de l’assistant Nouveau personnage.';

  @override
  String get sbSummaryHeader => 'Résumé de l’école';

  @override
  String get sbSummaryLabel => 'Résumé (le livre demande 3 à 5 phrases)';

  @override
  String get sbSummaryShortLabel =>
      'Résumé en une ligne (affiché sous l’école dans les listes)';

  @override
  String get sbWarnNoSummary =>
      'Pas encore de résumé — le livre demande un argumentaire de 3 à 5 phrases.';

  @override
  String get sbAbilityQuestion => 'Quelle est la capacité d’école ?';

  @override
  String get sbAbilityHelp =>
      'La capacité doit évoluer avec le rang d’école. Partez d’un modèle générique (table 2–4) ou inventez la vôtre ; le texte des règles est stocké comme votre propre description, comme dans l’éditeur de descriptions.';

  @override
  String get sbAbilityTemplate => 'Partir d’un modèle (table 2–4)';

  @override
  String sbSeeBook(String page) {
    return 'Texte du modèle de Path of Waves p. $page inséré ci-dessous — modifiez-le librement.';
  }

  @override
  String get sbAbilityName => 'Nom de la capacité d’école';

  @override
  String get sbAbilityText => 'Texte des règles de la capacité';

  @override
  String get sbWarnNoAbilityText =>
      'Aucun texte de règles saisi ; vous pourrez l’ajouter plus tard dans l’éditeur de descriptions.';

  @override
  String get sbShortDescLabel => 'Description courte (une ligne)';

  @override
  String get sbRingsQuestion => 'Quels deux anneaux l’école augmente-t-elle ?';

  @override
  String sbHintFirstRing(String role, String rings) {
    return 'Les écoles $role prennent généralement leur première augmentation en $rings (table 2–5).';
  }

  @override
  String get sbHintShugenjaRing =>
      'Les écoles de shugenja augmentent généralement l’élément auquel l’école est liée (table 2–5).';

  @override
  String get sbRing1 => 'Première augmentation d’anneau';

  @override
  String get sbRing2 => 'Seconde augmentation d’anneau';

  @override
  String get sbWarnDoubledRing =>
      'Deux augmentations sur le même anneau, c’est rare mais permis (les écoles Isawa Tensai le font).';

  @override
  String sbWarnRingsSuggestion(String role) {
    return 'Cela diffère de la suggestion du livre pour une école $role. C’est permis — beaucoup d’écoles sortent du moule.';
  }

  @override
  String get sbSecondRingHintsTitle =>
      'Second anneau selon ce qui fait la renommée de l’école (table 2–6)';

  @override
  String get sbRingTraitAir => 'Précision, grâce ou bonnes manières';

  @override
  String get sbRingTraitEarth => 'Patience, tradition ou résilience';

  @override
  String get sbRingTraitFire => 'Inventivité, férocité ou vitesse';

  @override
  String get sbRingTraitVoid => 'Philosophie, abnégation ou intuition';

  @override
  String get sbRingTraitWater => 'Adaptabilité, souplesse ou vigilance';

  @override
  String sbSkillsQuestion(int count) {
    return 'Choisissez les $count compétences offertes par l’école';
  }

  @override
  String sbSkillsProgress(int selected, int count, int picks) {
    return '$selected sur $count sélectionnées — les joueurs en choisiront $picks à la création du personnage (table 2–7).';
  }

  @override
  String get sbAccessQuestion => 'Accès libre aux techniques';

  @override
  String get sbAccessHelp =>
      'La plupart des écoles ont Rituels plus deux parmi Katas, Kihōs, Invocations et Shūjis. Dépliez une catégorie pour n’accorder que certaines sous-catégories (accès limité).';

  @override
  String get sbWarnForbidden =>
      'Le ninjutsu et le mahō sont des arts interdits — le livre ne les accorde que dans des cas uniques.';

  @override
  String get sbWarnManyCategories =>
      'Les écoles typiques ouvrent Rituels plus deux autres catégories.';

  @override
  String get sbWarnShugenjaInvocations =>
      'Les écoles de shugenja ont normalement un accès libre aux Invocations.';

  @override
  String get sbStartingTechniques => 'Techniques de départ';

  @override
  String sbStartingTechniquesHelp(int count, String role) {
    return 'Une école $role accorde $count techniques de départ (table 2–8). Chaque ligne peut offrir un choix, comme « 1 de ces 2 katas ».';
  }

  @override
  String get sbShowAllTechniques =>
      'Afficher toutes les techniques (pas seulement rang 1 dans l’accès)';

  @override
  String get sbAddRow => 'Ajouter une ligne';

  @override
  String get sbWarnCommune =>
      'Les écoles de shugenja commencent avec Communion avec les esprits (table 2–8).';

  @override
  String sbWarnStartingTechRank(String name) {
    return '$name dépasse le rang 1 ou sort de l’accès libre de l’école — acceptable si c’est voulu (le livre le permet).';
  }

  @override
  String get sbSlotSkillGroup => 'Groupe de compétences';

  @override
  String get sbSlotSkill => 'Compétence';

  @override
  String get sbSlotTechniqueGroup => 'Groupe de techniques';

  @override
  String get sbSlotTechnique => 'Technique';

  @override
  String get sbChooseTechnique => 'Choisir une technique…';

  @override
  String sbCopyPrevRank(int rank) {
    return 'Copier depuis le rang $rank';
  }

  @override
  String get sbClearRank => 'Vider le rang';

  @override
  String get sbMaxTechRank => 'Rang de technique max :';

  @override
  String get sbMaxTechRankDefault => 'Jusqu’au rang d’école';

  @override
  String get sbSpecialAccessChip => 'Accès spécial';

  @override
  String get sbSpecialAccessWhy =>
      'Les élèves peuvent prendre ceci même au-dessus du rang du cursus ou hors de l’accès libre de l’école. Déterminé automatiquement.';

  @override
  String get sbWarnSkillInGroup =>
      'Cette compétence est déjà couverte par le groupe de ce rang — le livre suggère des compétences extérieures au groupe.';

  @override
  String get sbWarnRankShape =>
      'Ce rang s’écarte du schéma du livre (1 groupe de compétences, 3 compétences, 1 groupe de techniques, 2 techniques). Permis, mais avec parcimonie selon le livre.';

  @override
  String get sbMastery => 'Maîtrise';

  @override
  String get sbMasteryQuestion => 'Quelle est la capacité de maîtrise ?';

  @override
  String get sbMasteryHelp =>
      'Le rang 6 ne contient que la capacité de maîtrise — quelque chose de puissant et d’impressionnant. Utilisez un modèle (table 2–10) ou inventez ; les capacités purement narratives gagnent à être limitées à une fois par session.';

  @override
  String get sbMasteryTemplate => 'Partir d’un modèle (table 2–10)';

  @override
  String get sbMasteryName => 'Nom de la capacité de maîtrise';

  @override
  String get sbMasteryText => 'Texte des règles de la maîtrise';

  @override
  String get sbOutfitQuestion => 'Équipement de départ';

  @override
  String get sbOutfitHelp =>
      'La table 2–11 suggère un équipement pour le rôle principal ; il est prérempli ici et librement modifiable. Les lignes comme « One Weapon of Rarity 6 or Lower » deviennent des sélecteurs à la création du personnage.';

  @override
  String get sbWarnNoOutfit =>
      'Aucune ligne d’équipement — les personnages de cette école commenceront sans équipement.';

  @override
  String get sbNameQuestion => 'Nommez l’école';

  @override
  String get sbNameLabel => 'Nom de l’école';

  @override
  String get sbHonorLabel =>
      'Honneur de départ (suggéré pour le rôle ; le livre ne le précise pas)';

  @override
  String get sbRefBookLabel => 'Livre de référence';

  @override
  String get sbRefPageLabel => 'Page de référence';

  @override
  String get sbReviewTitle => 'Récapitulatif';

  @override
  String get sbReviewRoles => 'Rôles';

  @override
  String get sbReviewRings => 'Anneaux';

  @override
  String get sbReviewSkills => 'Compétences / choix';

  @override
  String get sbReviewAccess => 'Accès aux techniques';

  @override
  String get sbReviewCurriculum => 'Progressions du cursus';

  @override
  String sbChooseOf(int size) {
    return 'Choisir $size parmi :';
  }

  @override
  String get sbAddOption => 'Ajouter une option';

  @override
  String get sbRemoveRow => 'Supprimer la ligne';

  @override
  String get sbBuildNew => 'Créer une nouvelle école';

  @override
  String get sbBuildNewSubtitle =>
      'Un assistant en neuf étapes suivant Path of Waves pp. 76–84.';

  @override
  String get sbEmptyHint =>
      'Aucune école maison pour l’instant.\nCréez-en une, ou déposez un schools.json dans le dossier de contenu maison.';

  @override
  String sbSavedSnack(String name) {
    return '« $name » enregistrée dans homebrew/schools.json — elle apparaît maintenant dans l’assistant Nouveau personnage.';
  }

  @override
  String sbDeleteTitle(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String get sbDeleteBody =>
      'Les personnages existants gardent l’école par son nom mais perdent son cursus et ses capacités.';

  @override
  String get sbDeleteAlsoText =>
      'Supprimer aussi ses textes de règles (résumé, capacité d’école, capacité de maîtrise)';

  @override
  String get sbDeleteAll => 'Supprimer toutes les écoles maison';

  @override
  String get sbDeleteAllBody =>
      'Cela supprime toutes les écoles de homebrew/schools.json.';

  @override
  String get sbImportSchools => 'Importer des écoles…';

  @override
  String get sbExportSchools => 'Exporter les écoles…';

  @override
  String sbImportedSchools(int count) {
    return '$count écoles importées';
  }

  @override
  String sbExportedSchools(int count) {
    return '$count écoles exportées';
  }

  @override
  String get sbNoSchoolsToExport => 'Aucune école maison à exporter.';

  @override
  String get sbCouldNotReadSchoolsFile =>
      'Ce fichier n’a pas pu être lu comme un tableau JSON d’écoles.';

  @override
  String get gmSection => 'Maître du jeu';

  @override
  String get npcLibraryTitle => 'PNJ et blocs de stats';

  @override
  String get npcLibrarySubtitle =>
      'PNJ types, création rapide par gabarits et vos PNJ personnalisés';

  @override
  String get encountersTitle => 'Rencontres';

  @override
  String get encountersSubtitle =>
      'Composez des groupes de PNJ et jaugez leur difficulté';

  @override
  String get npcFilterAll => 'Tous';

  @override
  String get npcFilterMinions => 'Sous-fifres';

  @override
  String get npcFilterAdversaries => 'Adversaires';

  @override
  String get npcFilterCustom => 'Personnalisés';

  @override
  String get npcTypeMinion => 'Sous-fifre';

  @override
  String get npcTypeAdversary => 'Adversaire';

  @override
  String npcCombatIntrigue(int combat, int intrigue) {
    return 'Combat $combat · Intrigue $intrigue';
  }

  @override
  String get npcQuickBuild => 'Création rapide';

  @override
  String get npcImport => 'Importer des PNJ personnalisés…';

  @override
  String get npcExport => 'Exporter les PNJ personnalisés…';

  @override
  String get npcDeleteAll => 'Supprimer tous les PNJ personnalisés';

  @override
  String get npcDeleteAllBody =>
      'Supprime tous les PNJ personnalisés. Les PNJ types fournis ne sont pas affectés.';

  @override
  String npcImported(int count) {
    return '$count PNJ importés';
  }

  @override
  String npcExported(int count) {
    return '$count PNJ exportés';
  }

  @override
  String get npcCouldNotRead =>
      'Ce fichier n’a pas pu être lu comme un tableau JSON de PNJ.';

  @override
  String get npcNoneToExport => 'Aucun PNJ personnalisé à exporter.';

  @override
  String npcDeleteTitle(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String get npcDeleteBody =>
      'Supprime ce PNJ personnalisé. Les rencontres qui y font référence l’afficheront comme manquant.';

  @override
  String get npcEmptyHint => 'Aucun PNJ ne correspond.';

  @override
  String get npcPickTitle => 'Choisir un PNJ';

  @override
  String get npcDemeanorLabel => 'Attitude';

  @override
  String npcDemeanorTnMods(String mods) {
    return 'Modificateurs de ND des tests sociaux : $mods';
  }

  @override
  String npcUnmasking(String way) {
    return 'Perte de façade courante : $way';
  }

  @override
  String get npcAdvantagesLabel => 'Avantages';

  @override
  String get npcDisadvantagesLabel => 'Désavantages';

  @override
  String get npcWeaponsGear => 'Armes favorites et équipement';

  @override
  String get npcGearEquipped => 'Équipement (porté)';

  @override
  String get npcGearOther => 'Équipement (autre)';

  @override
  String get npcSkillGroupsLabel => 'Groupes de compétences';

  @override
  String get npcTechniquesLabel => 'Techniques';

  @override
  String get npcTechniqueImportHint =>
      'Le texte complet des techniques apparaît si vous importez les descriptions de règles (Outils → Textes de règles).';

  @override
  String get npcMinionRules =>
      'Sous-fifre : vaincu quand sa fatigue dépasse son endurance (tué si les dégâts qui le terrassent sont de 7 ou plus, sinon mis hors d’état sans le tuer). Un coup critique lui inflige à la place une fatigue égale à sa sévérité. Les sous-fifres ne dépensent en général l’Opportunité que sur leurs capacités listées.';

  @override
  String get npcUseAsBase => 'Utiliser comme base';

  @override
  String get npcEditAction => 'Modifier';

  @override
  String get npcDuplicateEdit => 'Dupliquer et modifier';

  @override
  String get npcAddToEncounter => 'Ajouter à une rencontre…';

  @override
  String get npcPrintSheet => 'Imprimer le bloc de stats…';

  @override
  String get npcConflictRank => 'Rang de conflit';

  @override
  String get npcQuickBuildTitle => 'Création rapide de PNJ';

  @override
  String get npcBaseLabel => 'Profil de base';

  @override
  String get npcChooseBase => 'Choisir un PNJ de base…';

  @override
  String get npcTemplatesLabel => 'Gabarits';

  @override
  String get npcSuggestedAdv => 'Avantages suggérés (ajouter 0–2)';

  @override
  String get npcSuggestedDisadv => 'Désavantages suggérés (ajouter 0–2)';

  @override
  String get npcAddTechnique => 'Ajouter une technique';

  @override
  String get npcResultLabel => 'Résultat';

  @override
  String get npcSaveAndPrint => 'Enregistrer et imprimer…';

  @override
  String npcSavedSnack(String name) {
    return 'Enregistré : $name';
  }

  @override
  String get npcEditTitle => 'Modifier le PNJ';

  @override
  String get npcNewTitle => 'Nouveau PNJ';

  @override
  String get npcBlurbLabel => 'Ligne de résumé';

  @override
  String get npcCombatRank => 'Combat';

  @override
  String get npcIntrigueRank => 'Intrigue';

  @override
  String get npcAutoDerived =>
      'Recalculer les attributs dérivés depuis les anneaux';

  @override
  String get npcAbilityTextLabel => 'Texte de règles';

  @override
  String get npcAddAbility => 'Ajouter une capacité';

  @override
  String get npcAddWeapon => 'Ajouter une arme';

  @override
  String get npcAddAdvantage => 'Ajouter un avantage';

  @override
  String get npcAddDisadvantage => 'Ajouter un désavantage';

  @override
  String get npcRingLabel => 'Anneau';

  @override
  String get npcGroupsLabel =>
      'Groupes de compétences (séparés par des virgules)';

  @override
  String get npcTypesLabel => 'Types (séparés par des virgules)';

  @override
  String get npcGearEquippedLabel => 'Équipement porté (un par ligne)';

  @override
  String get npcGearOtherLabel => 'Autre équipement (un par ligne)';

  @override
  String get encNew => 'Nouvelle rencontre';

  @override
  String get encAddNpc => 'Ajouter un PNJ…';

  @override
  String encCombatRank(int rank) {
    return 'Rang de rencontre en combat : $rank';
  }

  @override
  String encIntrigueRank(int rank) {
    return 'Rang de rencontre en intrigue : $rank';
  }

  @override
  String get encThresholdsTitle => 'Guide du rang de groupe (Core p. 310)';

  @override
  String get encGroupRankHint =>
      'Rang de groupe = somme des rangs d’école du groupe de joueurs.';

  @override
  String encEven(int rank) {
    return '≈ $rank : forces équilibrées';
  }

  @override
  String encEasy(int rank) {
    return '$rank ou plus : net avantage pour le groupe';
  }

  @override
  String encHard(int rank) {
    return '$rank ou moins : groupe nettement surclassé';
  }

  @override
  String encMissing(String name) {
    return '$name (manquant)';
  }

  @override
  String get encEmptyHint =>
      'Aucune rencontre pour l’instant. Une rencontre est un groupe de PNJ enregistré avec son calcul de difficulté.';

  @override
  String get encDeleteBody => 'Supprime la rencontre enregistrée.';

  @override
  String encNpcCountLabel(int count) {
    return '$count PNJ';
  }

  @override
  String get encPrint => 'Imprimer la rencontre…';

  @override
  String get encImport => 'Importer des rencontres…';

  @override
  String get encExport => 'Exporter les rencontres…';

  @override
  String encImported(int count) {
    return '$count rencontres importées';
  }

  @override
  String encExported(int count) {
    return '$count rencontres exportées';
  }

  @override
  String get encCouldNotRead =>
      'Ce fichier n’a pas pu être lu comme un tableau JSON de rencontres.';

  @override
  String get encNoneToExport => 'Aucune rencontre à exporter.';

  @override
  String get nameRequiredSnack => 'Saisissez d’abord un nom.';

  @override
  String get npcDemeanorNone => 'Sans attitude';

  @override
  String get legacyInsteadOfHeritage =>
      'Prendre un Legs au lieu de lancer sur la table d’héritage';

  @override
  String get legacyInsteadOfHeritageSubtitle =>
      'Legacies of War p. 5 : les résultats de la table ne s’appliquent pas. Vous choisissez tout de même l’ancêtre dont vous portez le nom.';

  @override
  String get legacyLabel => 'Legs';

  @override
  String get legacyInstructions =>
      'Un Legs est un nouveau type d’avantage qui relie ce personnage à un prédécesseur. Il peut dépasser la limite d’avantages à la création ; sa condition, sa charge et ses effets figurent dans le texte de règles de l’entrée.';

  @override
  String get wizErrLegacy =>
      'Choisissez un Legs ou revenez à la table d’héritage.';

  @override
  String wizErrLegacyAlly(String legacy, String ally, String support) {
    return '$legacy exige $ally ou $support parmi les avantages de création (question 9 ou 13).';
  }

  @override
  String get createCustomLegacy => 'Créer un Legs personnalisé…';

  @override
  String get customLegacyTitle => 'Legs personnalisé';

  @override
  String get customLegacyEditTitle => 'Modifier le Legs';

  @override
  String get customLegacyNameHint => 'Legs de …';

  @override
  String get customLegacyRing => 'Anneau';

  @override
  String get customLegacyTypes => 'Types';

  @override
  String get customLegacyTemplate => 'Partir d’un modèle';

  @override
  String get customLegacyTemplateNone => 'Vierge';

  @override
  String get customLegacyRequirement => 'Condition';

  @override
  String get customLegacyRequirementHint =>
      'Ce que le prédécesseur doit avoir accompli ou été.';

  @override
  String get customLegacyCharge => 'Charge';

  @override
  String get customLegacyChargeHint =>
      'Conditions de fin de scène qui retirent 3 conflits, ou ajoutent 3 conflits et 1 point de Vide.';

  @override
  String get customLegacyEffects => 'Effets';

  @override
  String get customLegacyEffectsHint =>
      'L’avantage narratif, et les tests où l’on peut relancer jusqu’à deux dés.';

  @override
  String customLegacySaved(String name) {
    return '« $name » enregistré dans homebrew/legacies.json.';
  }

  @override
  String get customLegacyNameTaken =>
      'Ce nom appartient déjà à un autre avantage.';

  @override
  String get customLegacies => 'Legs personnalisés';

  @override
  String get customLegaciesSubtitle =>
      'Créez des modèles de Legs pour les successeurs de personnages retirés (Legacies of War p. 12).';

  @override
  String get customLegacyEmptyHint =>
      'Aucun Legs personnalisé.\nCréez-en un ici ou depuis l’onglet des traits d’un personnage.';

  @override
  String get customLegacyDeleteBody =>
      'Les personnages qui le possèdent gardent le nom mais perdent son anneau, ses types et son texte de règles.';

  @override
  String get customLegacyDeleteAlsoText =>
      'Supprimer aussi son texte de règles';

  @override
  String get customLegacyDeleteAll => 'Supprimer tous les Legs personnalisés';

  @override
  String get customLegacyDeleteAllBody =>
      'Supprime toutes les entrées de homebrew/legacies.json.';

  @override
  String pricedTraitBody(int cost) {
    return 'Acheté en jeu pour $cost XP. Il n’appartient à aucun cursus : il compte pour moitié dans la progression choisie (cursus ou titre).';
  }

  @override
  String get shadowBrandSection => 'Marque d’ombre';

  @override
  String get moreActions => 'Plus';

  @override
  String get shadowBrandGainTitle => 'Recevoir une marque d’ombre ?';

  @override
  String shadowBrandGainBody(int xp) {
    return 'Vous apprenez gratuitement une inversion de rang 1 et pouvez en acheter d’autres avec des XP ($xp XP chacune, jusqu’à votre rang d’école). Tant que vous portez la marque, devenir Compromis déclenche au hasard une inversion que vous connaissez. Perdre la marque vous coûte toutes vos inversions et un coup critique.';
  }

  @override
  String get shadowBrandGainNoFree =>
      'Vous connaissez déjà toutes les inversions de rang 1 : il n’y en a aucune à apprendre gratuitement.';

  @override
  String get shadowBrandPreviousHint =>
      'Ce personnage a déjà porté une marque. Restaurez-la avec les inversions perdues, ou commencez une nouvelle marque avec une nouvelle inversion gratuite (les inversions perdues le restent et peuvent toujours être restaurées une à une).';

  @override
  String get chooseInversion => 'Choisir l’inversion';

  @override
  String get newBrand => 'Nouvelle marque';

  @override
  String get gainBrand => 'Recevoir la marque';

  @override
  String get restorePreviousBrand => 'Restaurer la marque précédente';

  @override
  String get freeInversionTitle => 'Inversion gratuite de rang 1';

  @override
  String shadowBrandGained(String name) {
    return 'Marque d’ombre reçue. Appris : $name.';
  }

  @override
  String get shadowBrandGainedNoInversion => 'Marque d’ombre reçue.';

  @override
  String brandCardRank(int rank, int xp) {
    return 'Les inversions jusqu’au rang $rank peuvent être achetées ($xp XP chacune).';
  }

  @override
  String get brandCardImprint =>
      'Si vous devenez Compromis, une inversion que vous connaissez, tirée au hasard, se produit avec une magnitude de 3.';

  @override
  String inversionsKnown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inversions connues',
      one: '1 inversion connue',
      zero: 'Aucune inversion connue',
    );
    return '$_temp0';
  }

  @override
  String get buyInversion => 'Acheter une inversion';

  @override
  String get loseBrandMenu => 'Perdre la marque…';

  @override
  String get loseBrandTitle => 'Perdre la marque d’ombre ?';

  @override
  String get brandLostInPlay => 'Perdue en jeu';

  @override
  String brandLostInPlayDetail(int count, int severity) {
    return 'Vous perdez toutes vos inversions ($count) et subissez un coup critique de gravité $severity. Les XP dépensés sont conservés ; chaque inversion pourra être restaurée plus tard.';
  }

  @override
  String get brandWaived => 'Le MJ lève la pénalité';

  @override
  String get brandWaivedDetail =>
      'Retire la marque et conserve vos inversions. Pas de coup critique.';

  @override
  String get brandMistake => 'Ajoutée par erreur';

  @override
  String get brandMistakeDetail =>
      'Retire la marque et son inversion gratuite. Les inversions achetées avec des XP restent dans la liste des améliorations.';

  @override
  String get removeBrand => 'Retirer la marque';

  @override
  String get brandRemovedKept =>
      'Marque d’ombre retirée. Inversions conservées.';

  @override
  String get brandRemoved => 'Marque d’ombre retirée.';

  @override
  String get brandLost => 'Marque d’ombre perdue.';

  @override
  String brandLostCritSkipped(int severity) {
    return 'Marque d’ombre perdue. Coup critique (gravité $severity) non appliqué.';
  }

  @override
  String get restoreLost => 'Restaurer';

  @override
  String lostRestored(Object name) {
    return 'Restauré : $name.';
  }

  @override
  String brandRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marque d’ombre restaurée avec $count inversions.',
      one: 'Marque d’ombre restaurée avec 1 inversion.',
      zero: 'Marque d’ombre restaurée.',
    );
    return '$_temp0 Les conditions ou cicatrices du coup critique ne sont pas retirées.';
  }

  @override
  String brandRestoredSkipped(String names) {
    return 'Déjà connues à nouveau, non restaurées : $names. Utilisez Restaurer sur la ligne pour remplacer l’achat ultérieur par l’original.';
  }

  @override
  String restoreRebuyTitle(String name) {
    return 'Restaurer $name ?';
  }

  @override
  String restoreRebuyBody(String name, int cost) {
    return '$name a été racheté pour $cost XP. Restaurer l’original retire cet achat ultérieur et rembourse ses XP.';
  }

  @override
  String get rebuyLostWarning =>
      'Vous avez perdu cette technique auparavant. La restaurer depuis la liste des améliorations plutôt que de la payer à nouveau ?';

  @override
  String get imprintTitle => 'Empreinte instable';

  @override
  String get imprintBanner =>
      'Empreinte instable : une inversion que vous connaissez, tirée au hasard, se produit avec une magnitude de 3.';

  @override
  String get imprintNone =>
      'Empreinte instable : vous ne connaissez aucune inversion, il ne se passe rien.';

  @override
  String imprintResult(String name) {
    return 'Empreinte instable : $name se produit avec une magnitude de 3.';
  }

  @override
  String imprintRolled(int roll, int count) {
    return 'résultat $roll sur $count';
  }

  @override
  String get imprintOwnDie =>
      'Vous lancez votre propre dé ? Touchez le résultat.';

  @override
  String get roll => 'Lancer';

  @override
  String get rollAgain => 'Relancer';

  @override
  String creditFull(int rank) {
    return 'Compte en totalité pour le rang d’école $rank.';
  }

  @override
  String creditHalf(int xp, int rank) {
    return 'Compte pour $xp XP dans le rang d’école $rank (hors de votre cursus).';
  }

  @override
  String creditTitleFull(String title) {
    return 'Compte en totalité pour $title.';
  }

  @override
  String creditTitleHalf(int xp, String title) {
    return 'Compte pour $xp XP dans $title (hors de sa liste).';
  }

  @override
  String get creditNoTitle =>
      'Aucun titre en cours : ces XP ne compteront ni pour un titre ni pour le rang d’école.';

  @override
  String progressRemoveTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String progressRefund(int xp) {
    return 'Rembourse $xp XP.';
  }

  @override
  String progressRankChange(int from, int to) {
    return 'Rang d’école $from → $to.';
  }

  @override
  String progressTitleReopens(String title, int xp, int total) {
    return '$title est rouvert ($xp XP sur $total) ; sa capacité est suspendue jusqu’à son achèvement.';
  }

  @override
  String get shadowBrandSummary =>
      'Les inversions peuvent être achetées avec des XP. En devenant Compromis, une inversion connue tirée au hasard se produit avec une magnitude de 3. Si la marque est perdue, toutes les inversions le sont aussi et vous subissez un coup critique de gravité 10 + le nombre d’inversions perdues.';

  @override
  String awardAmount(String attribute, String amount) {
    return '$attribute $amount';
  }

  @override
  String awardToMin(String award, int n) {
    return '$award, jusqu’à un minimum de $n';
  }

  @override
  String awardToMax(String award, int n) {
    return '$award, jusqu’à un maximum de $n';
  }

  @override
  String awardBetween(String award, int low, int high) {
    return '$award, entre $low et $high';
  }

  @override
  String awardSetTo(String attribute, int n) {
    return '$attribute fixé à $n';
  }

  @override
  String titleAwardLabel(String awards) {
    return 'Récompense : $awards';
  }

  @override
  String titleAddedName(String title) {
    return 'Titre ajouté : $title.';
  }

  @override
  String titleGainedTrait(String name) {
    return 'Reçu : $name.';
  }

  @override
  String titleLearnedFree(String names) {
    return 'Appris gratuitement : $names.';
  }

  @override
  String get titleAwardPrompt =>
      'Appliquer maintenant la récompense du titre ? Sinon, réglez les valeurs à la main dans l’onglet Personnage.';

  @override
  String awardChange(String attribute, int from, int to) {
    return '$attribute $from → $to';
  }

  @override
  String get applyAward => 'Appliquer';

  @override
  String get notNow => 'Pas maintenant';

  @override
  String awardApplied(String changes) {
    return 'Récompense appliquée : $changes.';
  }

  @override
  String get shadowBrandAlready =>
      'Marque d’ombre déjà portée : pas de nouvelle inversion gratuite.';

  @override
  String titleNotAdded(String title) {
    return '$title non ajouté : la marque d’ombre n’a pas été acceptée.';
  }

  @override
  String get wizBrandAccept =>
      'Accepter la marque d’ombre (−3 honneur, −3 gloire)';

  @override
  String get freeInversionLabel => 'Inversion gratuite';

  @override
  String get wizErrBrandInversion =>
      'Choisissez l’inversion gratuite de votre marque d’ombre (question 18).';

  @override
  String get wizErrHeritageSkill =>
      'Choisissez la compétence accordée par votre héritage (question 18).';

  @override
  String get wizErrHeritageUnheldSkill =>
      'La compétence de votre héritage doit être une compétence dans laquelle vous n’avez aucun rang (question 18).';

  @override
  String get wizQ1Ningyo =>
      '1. Sur les terres de quel clan votre personnage a-t-il grandi ?';

  @override
  String ningyoClanLine(String ring, String skill) {
    return '+1 $ring · +1 $skill · Statut au choix, de 20 à 24 (Core p. 306)';
  }

  @override
  String get wizQ2Ningyo => '2. Quelle est votre famille ?';

  @override
  String get ningyoFamilyLine =>
      'Famille paysanne : +1 à un anneau, +1 à deux Compétences Commerciales · Gloire 25 · 10 zeni';

  @override
  String ningyoTradeSkillN(int n) {
    return 'Compétence Commerciale $n';
  }

  @override
  String get wizQ7Skipped =>
      '7. Question ignorée pour ce personnage (Core p. 306).';

  @override
  String get wizQ18Ningyo =>
      '18. D’après qui votre personnage a-t-il été nommé ? (un objet hérité de rareté 5 ou moins)';

  @override
  String get inheritedItemLabel => 'Objet hérité';

  @override
  String get wizErrNingyoRing =>
      'Choisissez l’anneau augmenté par votre famille (question 2).';

  @override
  String get wizErrNingyoTradeSkills =>
      'Choisissez deux Compétences Commerciales différentes (question 2).';

  @override
  String get wizErrNingyoHeirloom =>
      'Choisissez l’objet dont vous avez hérité (question 18).';

  @override
  String get mistsongsSection => 'Chants de brume';

  @override
  String mistsongsChosen(int chosen, int allowed) {
    return '$chosen sur $allowed appris (une invocation de l’Eau gratuite par rang d’école)';
  }

  @override
  String get chooseMistsong => 'Choisir un chant';

  @override
  String get mistsongLimitReached =>
      'Tous les chants de brume de ce rang d’école sont choisis';

  @override
  String get noMistsongsYet => 'Aucun chant de brume choisi.';

  @override
  String get mistsongTag => 'Chant de brume';

  @override
  String get mistsongUsesPerformance =>
      'Une fois par scène, un chant de brume peut être activé avec Représentation (Eau) au lieu de Théologie.';

  @override
  String get shadowBrandAdd => 'Ajouter…';

  @override
  String get shadowBrandNone =>
      'Aucune marque d’ombre. Elle est conférée par un maître kagenari ou par le Néant (Hand of Secrets p. 107).';

  @override
  String get removeConfirmBody => 'Vous pourrez annuler juste après.';

  @override
  String get edit => 'Modifier';

  @override
  String get done => 'Terminé';

  @override
  String get change => 'Changer';

  @override
  String get editItemTitle => 'Modifier l’objet';

  @override
  String get itemNotesLabel => 'Notes';

  @override
  String get itemNotesHint =>
      'Une règle spéciale, une décision du MJ, sa provenance…';

  @override
  String get noQualities => 'Aucune qualité';

  @override
  String get otherQualities => 'Autres qualités';

  @override
  String get noneOption => '(aucune)';

  @override
  String get sameAsWeapon => 'Comme l’arme';

  @override
  String bookItemHint(String name) {
    return 'Objet du livre, affiché « $name ». Vous pouvez lui donner un nom ; il reste lié à son entrée du livre.';
  }

  @override
  String get resetToBook => 'Rétablir les valeurs du livre';

  @override
  String gripAlso(String qualities) {
    return 'Cette prise aussi : $qualities';
  }

  @override
  String withPatterns(String value) {
    return 'Avec schémas : $value';
  }

  @override
  String get patternsButton => 'Schémas…';

  @override
  String get patternsSection => 'Schémas';

  @override
  String patternsTitle(String name) {
    return 'Schémas : $name';
  }

  @override
  String get noPatternsOnItem =>
      'Aucun schéma. Un objet fabriqué selon un schéma peut être forgé, acheté ou trouvé.';

  @override
  String get addPattern => 'Ajouter un schéma…';

  @override
  String get choosePattern => 'Choisir un schéma';

  @override
  String get patternKnown => 'Connu';

  @override
  String get patternAutoAdjust =>
      'Ajuster automatiquement les valeurs de l’objet';

  @override
  String get patternLabelOnly =>
      'Étiquette seule : il ne modifie pas les valeurs de cet objet';

  @override
  String get patternBuiltIn => 'Fait partie de cet objet';

  @override
  String get patternNoChange => 'Aucun changement de valeurs';

  @override
  String patternSituational(String reference) {
    return 'A aussi des effets en jeu : voir $reference';
  }

  @override
  String patternSecondNote(String ability) {
    return 'Deux schémas sur un même objet demandent $ability.';
  }

  @override
  String patternMadeFor(String kind) {
    return 'Conçu pour $kind';
  }

  @override
  String patternAddTitle(String pattern) {
    return 'Ajouter $pattern ?';
  }

  @override
  String get patternAddAsLabel => 'Ajouter comme étiquette seule';

  @override
  String warnNotMadeFor(String kind) {
    return 'Il est conçu pour $kind, pas pour cet objet.';
  }

  @override
  String get warnNotMadeForPlain => 'Il n’est pas conçu pour ce type d’objet.';

  @override
  String get warnMoreThanTwo =>
      'Les règles s’arrêtent à deux schémas par objet.';

  @override
  String get warnPartlyNotShown =>
      'Une partie de ses effets n’a pas de place sur ce type d’objet ; appliquez-la vous-même.';

  @override
  String get warnPartlyUnsupported =>
      'Cette version de l’application ne peut pas appliquer une partie de ce schéma.';

  @override
  String get madeForBladed => 'les armes à lame';

  @override
  String get madeForBlunt => 'les armes contondantes';

  @override
  String get madeForPolearm => 'les armes d’hast';

  @override
  String get madeForBow => 'les arcs';

  @override
  String get madeForWeapon => 'les armes';

  @override
  String get madeForArmor => 'les armures';

  @override
  String get madeForWeaponOrArmor => 'les armes et armures';

  @override
  String get madeForBlastingPowder => 'la poudre explosive';

  @override
  String get madeForParchment => 'les parchemins et rouleaux';

  @override
  String get madeForAnyItem => 'tout objet';

  @override
  String changeGains(String quality) {
    return 'gagne $quality';
  }

  @override
  String changeLoses(String quality) {
    return 'perd $quality';
  }

  @override
  String changeCancelled(String quality, String by) {
    return '$quality annulé par $by';
  }

  @override
  String changeNotShown(String change) {
    return '$change (non affiché sur cet objet)';
  }

  @override
  String removedBy(String pattern) {
    return 'Retiré par $pattern';
  }

  @override
  String addedBy(String quality, String pattern) {
    return '$quality (par $pattern)';
  }

  @override
  String get outOfDateTitle =>
      'Ces valeurs ne sont plus celles que donnent les schémas';

  @override
  String get outOfDateBody =>
      'Les règles des schémas ont changé, ou un schéma n’est plus dans vos données de jeu. Rien n’a été modifié.';

  @override
  String get outOfDateUpdate => 'Mettre à jour les valeurs';

  @override
  String outOfDateUpdateRemoves(String patterns) {
    return 'La mise à jour retire $patterns et ce qu’il modifiait.';
  }

  @override
  String get outOfDateKeep => 'Garder ces valeurs';

  @override
  String get outOfDateKeepNote =>
      'Les garder transforme les schémas en étiquettes.';

  @override
  String itemChanged(String name) {
    return '$name modifié';
  }

  @override
  String itemAdded(String name) {
    return '$name ajouté';
  }

  @override
  String itemsReset(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objets rétablis aux valeurs du livre',
      one: '1 objet rétabli aux valeurs du livre',
    );
    return '$_temp0';
  }

  @override
  String get bookCheckButton => 'Comparer les objets au livre';

  @override
  String get bookCheckTitle => 'Objets différents du livre';

  @override
  String get bookCheckBody =>
      'Cochez les objets à rétablir aux valeurs du livre. Ce que vous avez modifié exprès peut rester tel quel.';

  @override
  String get bookCheckNone => 'Chaque objet du livre correspond à son entrée.';

  @override
  String get bookCheckReset => 'Rétablir les objets cochés';

  @override
  String bookCheckBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objets diffèrent du livre',
      one: '1 objet diffère du livre',
    );
    return '$_temp0';
  }

  @override
  String get patternApplyHint =>
      'Appliquez-le à un objet depuis l’onglet Équipement.';

  @override
  String get editingBaseStats =>
      'Des schémas ajustent cet objet automatiquement. Vous modifiez ses valeurs de base ; « Maintenant » indique ce que chacune devient.';

  @override
  String get discardItemChanges =>
      'Quitter sans conserver vos modifications de cet objet ?';

  @override
  String get close => 'Fermer';

  @override
  String nowValue(String value) {
    return 'Maintenant $value';
  }

  @override
  String get separateWithCommas => 'Séparez par des virgules';

  @override
  String patternLabelSuffix(String pattern) {
    return '$pattern (étiquette seule)';
  }

  @override
  String patternWouldApply(String changes) {
    return 'Activé, il applique : $changes';
  }

  @override
  String outOfDateKeepLost(String patterns) {
    return '$patterns n’est plus dans vos données de jeu et reste sur l’objet comme simple qualité.';
  }

  @override
  String bookItemRenamedHint(String name) {
    return 'Objet du livre : $name, sous son propre nom.';
  }
}

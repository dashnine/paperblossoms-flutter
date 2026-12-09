import 'package:flutter/material.dart';

import '../advance.dart';
import '../character.dart';
import '../data_l10n.dart';
import '../derived_stats.dart';
import '../game_data.dart';
import '../game_data_models.dart';
import '../helpers.dart';
import '../l10n/l10n.dart';
import '../layout.dart';
import '../rules_constants.dart';
import '../shadow_brand.dart';
import '../theme.dart';
import 'add_advance_page.dart';
import 'add_title_page.dart';
import 'shadow_brand_flows.dart';

/// Tab 7: rank/title status, the school curriculum, title tracks, and the
/// advance stack (Advancement page of the original app).
class AdvancementTab extends StatelessWidget {
  const AdvancementTab({super.key});

  Future<void> _addAdvance(BuildContext context,
          {String? initialType,
          String? initialOption,
          String? initialGroup,
          String? initialTrack,
          String? initialReason}) =>
      _pushAddAdvance(
          Navigator.of(context), ScaffoldMessenger.of(context), context.l10n,
          initialType: initialType,
          initialOption: initialOption,
          initialGroup: initialGroup,
          initialTrack: initialTrack,
          initialReason: initialReason);

  /// The purchase flow proper. It holds the navigator, messenger and strings
  /// rather than a BuildContext: its snackbar outlives this tab (the editor
  /// disposes off-screen tabs), and the snackbar's "Choose mistsong" action
  /// must still work after the user has moved to another tab.
  Future<void> _pushAddAdvance(NavigatorState navigator,
      ScaffoldMessengerState messenger, AppLocalizations l10n,
      {String? initialType,
      String? initialOption,
      String? initialGroup,
      String? initialTrack,
      String? initialReason}) async {
    final rankBefore = recalcRank(character).rank;
    final advance = await navigator.push<Advance>(
      MaterialPageRoute(
          builder: (context) => AddAdvancePage(
              initialType: initialType,
              initialOption: initialOption,
              initialGroup: initialGroup,
              initialTrack: initialTrack,
              initialReason: initialReason)),
    );
    if (advance == null) return;
    character.advanceStack.add(advance);
    character.touch();
    if (!messenger.mounted) return;
    final rankAfter = recalcRank(character).rank;
    // A Mistsinger gains a free mistsong with each school rank: offer it
    // where the rank-up is announced (the Mistsongs section offers it too).
    final mistsongDue = rankAfter > rankBefore &&
        mistsongs(character).length < mistsongAllowance(character);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(rankAfter > rankBefore
            ? l10n.addedAdvanceRankUp(trData(advance.name), rankAfter)
            : l10n.addedAdvance(
                trData(advance.name), advance.cost, trData(advance.track))),
        action: mistsongDue
            ? SnackBarAction(
                label: l10n.chooseMistsong,
                onPressed: () {
                  if (!navigator.mounted) return;
                  _pushAddAdvance(navigator, messenger, l10n,
                      initialType: advanceTypeTechnique,
                      initialGroup: mistsongGroup,
                      initialReason: trackMistsong);
                },
              )
            : null,
      ));
  }

  /// Opens the purchase page preset to a free Water invocation recorded on
  /// the Mistsong track.
  void _chooseMistsong(BuildContext context) => _addAdvance(context,
      initialType: advanceTypeTechnique,
      initialGroup: mistsongGroup,
      initialReason: trackMistsong);

  /// Tapping a curriculum entry preselects it in the advance page (the
  /// original app's table double-click shortcut).
  void _buyCurriculumEntry(BuildContext context, CurriculumEntry entry) {
    switch (entry.type) {
      case entryTypeSkill:
        _addAdvance(context,
            initialType: advanceTypeSkill, initialOption: entry.advance);
      case entryTypeSkillGroup:
        _addAdvance(context,
            initialType: advanceTypeSkill, initialGroup: entry.advance);
      case entryTypeTechnique:
        _addAdvance(context,
            initialType: advanceTypeTechnique, initialOption: entry.advance);
      case entryTypeTechniqueGroup:
        _addAdvance(context,
            initialType: advanceTypeTechnique, initialGroup: entry.advance);
    }
  }

  /// Tapping an advancement row of the in-progress title buys it on the
  /// Title track, mirroring the curriculum shortcut.
  void _buyTitleEntry(BuildContext context, TitleAdvancement entry) {
    switch (entry.type) {
      case entryTypeSkill:
        _addAdvance(context,
            initialType: advanceTypeSkill,
            initialOption: entry.name,
            initialTrack: trackTitle);
      case entryTypeSkillGroup:
        _addAdvance(context,
            initialType: advanceTypeSkill,
            initialGroup: entry.name,
            initialTrack: trackTitle);
      case entryTypeTechnique:
        _addAdvance(context,
            initialType: advanceTypeTechnique,
            initialOption: entry.name,
            initialTrack: trackTitle);
      case entryTypeTechniqueGroup:
        _addAdvance(context,
            initialType: advanceTypeTechnique,
            initialGroup: entry.name,
            initialTrack: trackTitle);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rank = recalcRank(character);
    final title = recalcTitle(character);
    final status = _buildStatus(context, rank, title);
    final curriculum = _buildCurriculum(context, rank.rank);
    final bonus = hasSchoolOfWaves(character)
        ? _buildBonusSkills(context, rank.rank)
        : null;
    final songs =
        hasMistsongs(character) ? _buildMistsongs(context, rank.rank) : null;
    final titles = _buildTitles(context, title.currentTitle);
    // A shadow brand is not a title (a title is only one way to get one),
    // so it has a section of its own, shown whether or not the character
    // is branded: that is where one is added.
    final brand = _buildShadowBrand(context, title.currentTitle);
    final stack = _buildAdvanceStack(context);

    if (context.isExpanded) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            status,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      curriculum,
                      if (bonus != null) bonus,
                      if (songs != null) songs,
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [titles, brand, stack],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        status,
        curriculum,
        if (bonus != null) bonus,
        if (songs != null) songs,
        titles,
        brand,
        stack,
      ],
    );
  }

  Widget _buildStatus(
      BuildContext context, RankResult rank, TitleResult title) {
    final theme = Theme.of(context);
    // Progress to the next school rank per the core-book thresholds; null
    // once past the charted ranks.
    final threshold = rank.rank <= rankXpThresholds.length
        ? rankXpThresholds[rank.rank - 1]
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 24,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatTile(label: context.l10n.schoolRank, value: '${rank.rank}'),
            StatTile(
                label: context.l10n.xpInRank,
                value: threshold == null
                    ? '${rank.curriculumXP}'
                    : '${rank.curriculumXP} / $threshold'),
            StatTile(
                label: context.l10n.xpSpentLabel,
                value: '${xpSpent(character)}'),
          ],
        ),
        if (threshold != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                  minHeight: 6,
                  value: (rank.curriculumXP / threshold).clamp(0.0, 1.0)),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            title.currentTitle.isEmpty
                ? context.l10n.noTitleInProgress
                : context.l10n.currentTitleLine(
                    trData(title.currentTitle),
                    title.titleXP,
                    gameData.titleByName(title.currentTitle)?.xpToCompletion ??
                        0),
            style: theme.textTheme.titleSmall?.copyWith(
              color: title.currentTitle.isEmpty
                  ? theme.colorScheme.outline
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCurriculum(BuildContext context, int currentRank) {
    final school = gameData.schoolByName(character.school);
    final skillRanks = effectiveSkillRanks(character);
    final theme = Theme.of(context);
    final byRank = <int, List<CurriculumEntry>>{};
    for (final entry in school?.curriculum ?? const <CurriculumEntry>[]) {
      byRank.putIfAbsent(entry.rank, () => []).add(entry);
    }
    final ranks = byRank.keys.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          context.l10n.curriculumSection(
              school == null ? context.l10n.noSchoolFallback : trData(school.name)),
          trailing: IconButton(
            tooltip: context.l10n.addAdvance,
            icon: const Icon(Icons.add),
            onPressed: () => _addAdvance(context),
          ),
        ),
        if (school == null)
          EmptyHint(context.l10n.noSchoolNoCurriculum)
        else
          // One collapsible section per rank so the common case — buying
          // within the current rank — doesn't require scrolling past the
          // whole chart.
          for (final rank in ranks)
            ExpansionTile(
              // Keyed on the current rank too: ranking up (or down) remints
              // the keys, so expansion resets to just-the-current-rank open.
              key: PageStorageKey('curriculum-rank-$rank@$currentRank'),
              dense: true,
              initiallyExpanded: rank == currentRank,
              leading: CircleAvatar(
                radius: 12,
                backgroundColor: rank == currentRank
                    ? theme.colorScheme.primary
                    : theme.colorScheme.surfaceContainerHighest,
                child: Text('$rank',
                    style: TextStyle(
                      fontSize: 12,
                      color: rank == currentRank
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSurface,
                    )),
              ),
              title: Text(context.l10n.rankN(rank)),
              subtitle: rank == currentRank
                  ? Text(context.l10n.currentLabel)
                  : null,
              children: [
                for (final entry in byRank[rank]!)
                  _curriculumTile(context, entry, skillRanks, currentRank),
              ],
            ),
      ],
    );
  }

  Widget _curriculumTile(BuildContext context, CurriculumEntry entry,
      Map<String, int> skillRanks, int currentRank) {
    final theme = Theme.of(context);
    final skillRank =
        entry.type == entryTypeSkill ? (skillRanks[entry.advance] ?? 0) : 0;
    // A skill's cap is 6 when it's a School of Waves bonus skill and mastery
    // is active, otherwise 5.
    final skillCap = entry.type == entryTypeSkill
        ? skillRankCap(character, currentRank, entry.advance)
        : 5;
    // "Done" entries: a learned technique, or a skill at its rank cap.
    // Group entries are open-ended and never marked.
    final done = switch (entry.type) {
      entryTypeTechnique => alreadyLearned(character, entry.advance),
      entryTypeSkill => skillRank >= skillCap,
      _ => false,
    };
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      enabled: !done,
      title: Text(trData(entry.advance)),
      subtitle: Text([
        trData(entry.type.replaceAll('_', ' ')),
        if (skillRank > 0) context.l10n.skillRankLabel(skillRank),
        if (entry.specialAccess) context.l10n.specialAccess,
        if (entry.minAllowableRank > 0 || entry.maxAllowableRank > 0)
          context.l10n
              .ranksRange(entry.minAllowableRank, entry.maxAllowableRank),
      ].join(' · ')),
      trailing: done
          ? Tooltip(
              message: entry.type == entryTypeSkill
                  ? (skillCap >= 6
                      ? context.l10n.atRank6
                      : context.l10n.atRank5)
                  : context.l10n.alreadyLearnedLabel,
              child:
                  Icon(Icons.check_circle, color: theme.colorScheme.outline),
            )
          : Tooltip(
              message: context.l10n.buyThisAdvance,
              child: Icon(Icons.add_circle_outline,
                  color: theme.colorScheme.primary),
            ),
      onTap: done ? null : () => _buyCurriculumEntry(context, entry),
    );
  }

  /// School of Waves bonus curriculum skills (Worldly Rōnin Path, core p.87):
  /// the player designates up to [schoolRank] skills that count in-curriculum
  /// at all ranks. Only shown for characters with that school ability.
  Widget _buildBonusSkills(BuildContext context, int schoolRank) {
    final theme = Theme.of(context);
    final skillRanks = effectiveSkillRanks(character);
    final picks = character.bonusCurriculumSkills;
    final allowed = schoolRank;
    final full = picks.length >= allowed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          context.l10n.bonusCurriculumSection,
          trailing: IconButton(
            tooltip: full
                ? context.l10n.bonusSkillLimitReached
                : context.l10n.addBonusCurriculumSkill,
            icon: const Icon(Icons.add),
            onPressed: full ? null : () => _addBonusSkill(context),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            context.l10n.bonusSkillsChosen(picks.length, allowed),
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.outline),
          ),
        ),
        if (picks.isEmpty)
          EmptyHint(context.l10n.noBonusSkillsYet)
        else
          for (var i = 0; i < picks.length; i++)
            _bonusSkillTile(context, picks[i], i, schoolRank, skillRanks),
      ],
    );
  }

  Widget _bonusSkillTile(BuildContext context, String skill, int index,
      int schoolRank, Map<String, int> skillRanks) {
    final theme = Theme.of(context);
    final skillRank = skillRanks[skill] ?? 0;
    final cap = skillRankCap(character, schoolRank, skill);
    final done = skillRank >= cap;
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      title: Text(trData(skill)),
      subtitle: skillRank > 0
          ? Text(context.l10n.skillRankLabel(skillRank))
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (done)
            Tooltip(
              message: cap >= 6 ? context.l10n.atRank6 : context.l10n.atRank5,
              child:
                  Icon(Icons.check_circle, color: theme.colorScheme.outline),
            )
          else
            Tooltip(
              message: context.l10n.buyThisAdvance,
              child: Icon(Icons.add_circle_outline,
                  color: theme.colorScheme.primary),
            ),
          IconButton(
            tooltip: context.l10n.remove,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _removeBonusSkill(context, index),
          ),
        ],
      ),
      onTap: done
          ? null
          : () => _addAdvance(context,
              initialType: advanceTypeSkill, initialOption: skill),
    );
  }

  /// Song of the Mistsinger (Hand of Secrets p. 91): one free Water
  /// invocation on choosing the school and one more per school rank. Shown
  /// only for that school ability; the count is what keeps a missed
  /// rank-up pick from being forgotten.
  Widget _buildMistsongs(BuildContext context, int schoolRank) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final songs = mistsongs(character);
    final full = songs.length >= schoolRank;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          l10n.mistsongsSection,
          trailing: IconButton(
            tooltip: full ? l10n.mistsongLimitReached : l10n.chooseMistsong,
            icon: const Icon(Icons.add),
            onPressed: full ? null : () => _chooseMistsong(context),
          ),
        ),
        Text(
          l10n.mistsongsChosen(songs.length, schoolRank),
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.outline),
        ),
        Text(
          l10n.mistsongUsesPerformance,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.outline),
        ),
        if (songs.isEmpty)
          EmptyHint(l10n.noMistsongsYet)
        else
          for (final song in songs)
            ListTile(
              dense: true,
              visualDensity: VisualDensity.compact,
              title: Text(trData(song)),
            ),
      ],
    );
  }

  Future<void> _addBonusSkill(BuildContext context) async {
    final options = [
      for (final skill in gameData.allSkills())
        if (!character.bonusCurriculumSkills.contains(skill)) skill
    ];
    final chosen = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(context.l10n.addBonusCurriculumSkill),
        children: [
          for (final skill in options)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, skill),
              child: Text(trData(skill)),
            ),
        ],
      ),
    );
    if (chosen == null) return;
    character.bonusCurriculumSkills.add(chosen);
    character.touch();
  }

  Future<void> _removeBonusSkill(BuildContext context, int index) async {
    if (index >= character.bonusCurriculumSkills.length) return;
    final name = character.bonusCurriculumSkills[index];
    if (!await confirmRemoveOnCompact(context, trData(name))) return;
    if (!context.mounted) return;
    if (index >= character.bonusCurriculumSkills.length ||
        character.bonusCurriculumSkills[index] != name) {
      return;
    }
    final skill = character.bonusCurriculumSkills.removeAt(index);
    character.touch();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(context.l10n.removedName(trData(skill))),
        action: SnackBarAction(
          label: context.l10n.undo,
          onPressed: () {
            character.bonusCurriculumSkills.insert(
                index.clamp(0, character.bonusCurriculumSkills.length), skill);
            character.touch();
          },
        ),
      ));
  }

  Widget _buildTitles(BuildContext context, String currentTitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          context.l10n.titlesSection,
          trailing: IconButton(
            tooltip: currentTitle.isEmpty
                ? context.l10n.addTitle
                : context.l10n.finishCurrentTitleFirst,
            icon: const Icon(Icons.add),
            // Like the original, adding is blocked while a title is open.
            onPressed:
                currentTitle.isEmpty ? () => addTitleFlow(context) : null,
          ),
        ),
        if (character.titles.isEmpty) EmptyHint(context.l10n.noTitlesYet),
        for (final title in character.titles)
          ExpansionTile(
            dense: true,
            title: Text(trData(title)),
            subtitle: Text([
              title == currentTitle
                  ? context.l10n.inProgressLabel
                  : context.l10n.completedWithAbility(trData(
                      gameData.titleByName(title)?.titleAbility ?? '')),
              // The award the title carries (applied by the player, when the
              // title is added or by hand).
              if (_titleAward(context, title).isNotEmpty)
                context.l10n.titleAwardLabel(_titleAward(context, title)),
            ].join('\n')),
            children: [
              for (final advancement
                  in gameData.titleByName(title)?.advancements ??
                      const <TitleAdvancement>[])
                _titleAdvancementTile(
                    context, advancement, title == currentTitle),
            ],
          ),
      ],
    );
  }

  /// The honor/glory/status award of a stock title, as printed; '' for a
  /// campaign title or one without an award.
  String _titleAward(BuildContext context, String title) {
    final data = gameData.titleByName(title);
    if (data == null || gameData.hor.titles.any((t) => t.name == title)) {
      return '';
    }
    return titleAwardsLabel(context.l10n, data);
  }

  /// A row of a title's advancement track. Rows of the in-progress title
  /// buy on tap; completed titles and learned techniques stay inert.
  Widget _titleAdvancementTile(
      BuildContext context, TitleAdvancement entry, bool inProgress) {
    final theme = Theme.of(context);
    final learned = entry.type == entryTypeTechnique &&
        alreadyLearned(character, entry.name);
    final buyable = inProgress && !learned;
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      enabled: !learned,
      title: Text(trData(entry.name)),
      subtitle: Text([
        trData(entry.type.replaceAll('_', ' ')),
        if (entry.specialAccess) context.l10n.specialAccess,
        if (entry.rank > 0) context.l10n.maxRankLabel(entry.rank),
      ].join(' · ')),
      trailing: learned
          ? Tooltip(
              message: context.l10n.alreadyLearnedLabel,
              child:
                  Icon(Icons.check_circle, color: theme.colorScheme.outline),
            )
          : buyable
              ? Tooltip(
                  message: context.l10n.buyThisAdvance,
                  child: Icon(Icons.add_circle_outline,
                      color: theme.colorScheme.primary),
                )
              : null,
      onTap: buyable ? () => _buyTitleEntry(context, entry) : null,
    );
  }

  /// The shadow brand (Hand of Secrets p. 106). Unbranded: one line and the
  /// way to add a brand (a brand can come from play as well as from the
  /// Shadow Branded title, and this works while another title is in
  /// progress). Branded: what it lets the character buy right now, how many
  /// inversions they know, and the way out.
  Widget _buildShadowBrand(BuildContext context, String currentTitle) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    if (!character.shadowBrand) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            l10n.shadowBrandSection,
            trailing: TextButton(
              onPressed: () => gainShadowBrandFlow(context),
              child: Text(l10n.shadowBrandAdd),
            ),
          ),
          EmptyHint(l10n.shadowBrandNone),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          l10n.shadowBrandSection,
          trailing: PopupMenuButton<bool>(
            tooltip: l10n.moreActions,
            onSelected: (_) => loseShadowBrandFlow(context),
            itemBuilder: (context) => [
              PopupMenuItem<bool>(
                value: true,
                child: Text(context.l10n.loseBrandMenu),
              ),
            ],
          ),
        ),
        Text(l10n.brandCardRank(inversionRankCap(character), inversionXp)),
        const SizedBox(height: 4),
        Text(
          l10n.brandCardImprint,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.outline),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l10n.inversionsKnown(knownInversions(character).length),
                style: theme.textTheme.titleSmall),
            FilledButton.tonal(
              // Preselect the Title track only while the Shadow Branded
              // title is in progress — its list is where inversions count
              // in full; otherwise the purchase page says where XP goes.
              onPressed: () => _addAdvance(context,
                  initialType: advanceTypeTechnique,
                  initialGroup: categoryInversions,
                  initialTrack:
                      currentTitle == titleShadowBranded ? trackTitle : null),
              child: Text(l10n.buyInversion),
            ),
          ],
        ),
      ],
    );
  }

  /// Deletes an advance (refunding its XP). Removing a row takes its credit
  /// out where it sat in the purchase order, which can lower the school
  /// rank or reopen a completed title — so when it would, say so first.
  Future<void> _removeAdvance(BuildContext context, Advance advance) async {
    final warning = progressChangeLines(context, [advance]);
    if (warning.isNotEmpty) {
      final confirmed = await confirmDialog(
        context,
        title: context.l10n.progressRemoveTitle(trData(advance.name)),
        body: warning.join('\n'),
        confirmLabel: context.l10n.remove,
      );
      if (!confirmed || !context.mounted) return;
    } else {
      // No progress warning to confirm: the phone guard asks instead (never
      // both).
      if (!await confirmRemoveOnCompact(context, trData(advance.name))) {
        return;
      }
      if (!context.mounted) return;
    }
    final index =
        character.advanceStack.indexWhere((a) => identical(a, advance));
    if (index < 0) return;
    character.advanceStack.removeAt(index);
    character.touch();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(context.l10n.removedName(trData(advance.name))),
        action: SnackBarAction(
          label: context.l10n.undo,
          onPressed: () {
            character.advanceStack
                .insert(index.clamp(0, character.advanceStack.length), advance);
            character.touch();
          },
        ),
      ));
  }

  Widget _buildAdvanceStack(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(context.l10n.advancesTakenSection),
        if (character.advanceStack.isEmpty)
          EmptyHint(context.l10n.noAdvancesYet),
        for (final advance in character.advanceStack.reversed)
          ListTile(
            dense: true,
            visualDensity: VisualDensity.compact,
            title: Text(trData(advance.name)),
            subtitle: Text(context.l10n.advanceSubtitle(
                trData(advance.type), trData(advance.track), advance.cost)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // A lost technique can be given back (GM's call) — with or
                // without a brand.
                if (advance.isLostTechnique)
                  IconButton(
                    tooltip: context.l10n.restoreLost,
                    icon: const Icon(Icons.restore),
                    onPressed: () =>
                        restoreLostTechniqueFlow(context, advance),
                  ),
                IconButton(
                  tooltip: context.l10n.remove,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _removeAdvance(context, advance),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

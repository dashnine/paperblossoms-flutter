import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';

import '../advance.dart';
import '../character.dart';
import '../data_l10n.dart';
import '../derived_stats.dart';
import '../game_data.dart';
import '../game_data_models.dart';
import '../helpers.dart';
import '../l10n/l10n.dart';
import '../rules_constants.dart';
import '../shadow_brand.dart';
import '../widgets/critical_strike_dialog.dart';
import '../widgets/picker_page.dart';

// Shadow brand screens (Hand of Secrets pp. 106-109). The rules live in
// lib/shadow_brand.dart; everything here is a dialog around one of them.
// Every action that changes the character ends in a snackbar with Undo.

String _fingerprint() => jsonEncode(character.toJson());

/// A snackbar with an Undo that puts [snapshot] back — the state from just
/// before the action [message] reports.
///
/// The snapshot replaces whole lists (titles, traits, advances...), so it is
/// only safe to restore while the character is still exactly as the action
/// left it. Any later change — an edit on another tab, another character
/// being opened — closes the snackbar, and the Undo itself checks again.
void showUndoSnackBar(
    BuildContext context, String message, BrandSnapshot snapshot) {
  final messenger = ScaffoldMessenger.of(context);
  final after = _fingerprint();
  messenger.hideCurrentSnackBar();
  final controller = messenger.showSnackBar(SnackBar(
    content: Text(message),
    action: SnackBarAction(
      label: context.l10n.undo,
      onPressed: () {
        if (_fingerprint() == after) snapshot.restore(character);
      },
    ),
  ));
  void retire() {
    if (_fingerprint() != after) controller.close();
  }

  character.addListener(retire);
  controller.closed.whenComplete(() => character.removeListener(retire));
}

/// The free rank 1 inversion a new brand teaches; null if dismissed.
Future<String?> chooseFreeInversion(BuildContext context) async {
  final choice = await pick<Technique>(
    context,
    title: context.l10n.freeInversionTitle,
    items: freeInversionChoices(character),
    labelOf: (tech) => tech.name,
    subtitleOf: (tech) => context.l10n
        .techSubtitle(trData(tech.subcategory), tech.rank, tech.xp),
    descriptionOf: (tech) => gameData.shortDescFor(tech.name),
  );
  return choice?.name;
}

enum _GainChoice { fresh, restore }

/// What the player decided in the "Gain a shadow brand?" step, before
/// anything is committed: a new brand with [freeInversion] (null when no
/// rank 1 inversion is left to learn), or the previous brand restored.
class BrandGainPlan {
  final bool restorePrevious;
  final String? freeInversion;

  const BrandGainPlan.fresh(this.freeInversion) : restorePrevious = false;
  const BrandGainPlan.restore()
      : restorePrevious = true,
        freeInversion = null;

  /// Applies the plan. Returns the snackbar line describing what happened.
  String commit(BuildContext context) {
    if (restorePrevious) {
      final result = restoreShadowBrand(character);
      final l10n = context.l10n;
      return [
        l10n.brandRestored(result.restored),
        if (result.skipped.isNotEmpty)
          l10n.brandRestoredSkipped(result.skipped.map(trData).join(', ')),
      ].join(' ');
    }
    gainShadowBrand(character, freeInversion: freeInversion);
    return freeInversion == null
        ? context.l10n.shadowBrandGainedNoInversion
        : context.l10n.shadowBrandGained(trData(freeInversion!));
  }
}

/// Walks the two steps of gaining a brand — what it gives and risks, then
/// the free inversion — WITHOUT changing the character, so a caller can
/// commit the brand together with something else (the Shadow Branded
/// title). Null when the player backs out at either step.
Future<BrandGainPlan?> planShadowBrand(BuildContext context) async {
  final previous = hasPreviousBrand(character);
  final choices = freeInversionChoices(character);
  final choice = await showDialog<_GainChoice>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.shadowBrandGainTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.shadowBrandGainBody(inversionXp)),
            if (choices.isEmpty) ...[
              const SizedBox(height: 12),
              Text(context.l10n.shadowBrandGainNoFree),
            ],
            if (previous) ...[
              const SizedBox(height: 12),
              Text(context.l10n.shadowBrandPreviousHint),
            ],
          ],
        ),
      ),
      actionsOverflowButtonSpacing: 4,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        if (previous)
          OutlinedButton(
            onPressed: () => Navigator.pop(context, _GainChoice.restore),
            child: Text(context.l10n.restorePreviousBrand),
          ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _GainChoice.fresh),
          child: Text(choices.isEmpty
              ? context.l10n.gainBrand
              : previous
                  ? context.l10n.newBrand
                  : context.l10n.chooseInversion),
        ),
      ],
    ),
  );
  if (choice == null) return null;
  if (choice == _GainChoice.restore) return const BrandGainPlan.restore();
  if (choices.isEmpty) return const BrandGainPlan.fresh(null);
  if (!context.mounted) return null;
  final inversion = await chooseFreeInversion(context);
  if (inversion == null) return null; // backing out leaves no brand
  return BrandGainPlan.fresh(inversion);
}

/// Gains a brand from the Advancement tab's menu. Returns whether the
/// character was branded; cancelling at any step changes nothing.
Future<bool> gainShadowBrandFlow(BuildContext context) async {
  if (character.shadowBrand) return false;
  final plan = await planShadowBrand(context);
  if (plan == null || !context.mounted) return false;
  final snapshot = BrandSnapshot.of(character);
  final message = plan.commit(context);
  showUndoSnackBar(context, message, snapshot);
  return true;
}

/// "Lose brand…": asks why, then removes the brand that way. Lost in play
/// follows the book (every inversion lost, critical strike of severity
/// 10 + inversions lost); the other two are the GM's ruling and a mistake.
Future<void> loseShadowBrandFlow(BuildContext context) async {
  if (!character.shadowBrand) return;
  final count = knownInversions(character).length;
  final severity = brandLossSeverity(character);
  final reason = await showDialog<BrandLossReason>(
    context: context,
    builder: (context) => _LoseBrandDialog(count: count, severity: severity),
  );
  if (reason == null || !context.mounted) return;

  final snapshot = BrandSnapshot.of(character);
  loseShadowBrand(character, reason);
  switch (reason) {
    case BrandLossReason.waived:
      showUndoSnackBar(context, context.l10n.brandRemovedKept, snapshot);
    case BrandLossReason.mistake:
      showUndoSnackBar(context, context.l10n.brandRemoved, snapshot);
    case BrandLossReason.lostInPlay:
      // The loss stands whether or not the strike is recorded here: a table
      // may already have resolved it with real dice. One snackbar reports
      // both, and its Undo reverts the loss and the strike together.
      final lostLine = context.l10n.brandLost;
      final applied = await criticalStrikeFlow(
        context,
        initialSeverity: severity,
        onResult: (result) {
          if (context.mounted) {
            showUndoSnackBar(context, '$lostLine $result', snapshot);
          }
        },
      );
      if (!applied && context.mounted) {
        showUndoSnackBar(
            context, context.l10n.brandLostCritSkipped(severity), snapshot);
      }
  }
}

class _LoseBrandDialog extends StatefulWidget {
  final int count;
  final int severity;

  const _LoseBrandDialog({required this.count, required this.severity});

  @override
  State<_LoseBrandDialog> createState() => _LoseBrandDialogState();
}

class _LoseBrandDialogState extends State<_LoseBrandDialog> {
  BrandLossReason _reason = BrandLossReason.lostInPlay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.loseBrandTitle),
      contentPadding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (value, label, detail) in [
                (
                  BrandLossReason.lostInPlay,
                  l10n.brandLostInPlay,
                  l10n.brandLostInPlayDetail(widget.count, widget.severity)
                ),
                (
                  BrandLossReason.waived,
                  l10n.brandWaived,
                  l10n.brandWaivedDetail
                ),
                (
                  BrandLossReason.mistake,
                  l10n.brandMistake,
                  l10n.brandMistakeDetail
                ),
              ])
                RadioListTile<BrandLossReason>(
                  value: value,
                  groupValue: _reason,
                  title: Text(label),
                  subtitle: Text(detail),
                  onChanged: (v) => setState(() => _reason = v ?? _reason),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(context, _reason),
          child: Text(l10n.removeBrand),
        ),
      ],
    );
  }
}

/// The lines of a "this changes your progress" warning: XP refunded, a
/// school rank change, a title that reopens. Empty when nothing changes.
List<String> progressChangeLines(
    BuildContext context, Iterable<Advance> removed) {
  final change = progressChange(character, removed);
  if (change == null) return const [];
  final l10n = context.l10n;
  final refund = removed.fold(0, (sum, a) => sum + a.cost);
  final title = change.titleAfter.currentTitle;
  return [
    if (refund > 0) l10n.progressRefund(refund),
    if (change.rankAfter.rank != change.rankBefore.rank)
      l10n.progressRankChange(change.rankBefore.rank, change.rankAfter.rank),
    if (title.isNotEmpty && title != change.titleBefore.currentTitle)
      l10n.progressTitleReopens(trData(title), change.titleAfter.titleXP,
          gameData.titleByName(title)?.xpToCompletion ?? 0),
  ];
}

/// Restore on a lost-technique row: the GM lets the character keep or
/// regain it. If it was bought again since, offers to swap that later
/// purchase for the original (refunding it), with the progress it costs.
Future<void> restoreLostTechniqueFlow(
    BuildContext context, Advance lost) async {
  final snapshot = BrandSnapshot.of(character);
  final rebuy = rebuyOf(character, lost);
  if (alreadyLearned(character, lost.name)) {
    if (rebuy == null) return; // known from creation: nothing to swap
    final confirmed = await confirmDialog(
      context,
      title: context.l10n.restoreRebuyTitle(trData(lost.name)),
      body: [
        context.l10n.restoreRebuyBody(trData(lost.name), rebuy.cost),
        ...progressChangeLines(context, [rebuy]),
      ].join('\n'),
      confirmLabel: context.l10n.restoreLost,
      destructive: false,
    );
    if (!confirmed || !context.mounted) return;
  }
  if (!restoreLostTechnique(character, lost, replaceRebuy: true)) return;
  showUndoSnackBar(
      context, context.l10n.lostRestored(trData(lost.name)), snapshot);
}

/// Unstable Imprint (p. 107): rolls which known inversion occurs, or lets a
/// player who rolled a real die tap the result. Returns the inversion that
/// occurs, or null if the dialog was dismissed without one.
Future<String?> unstableImprintFlow(BuildContext context, {Random? rng}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _ImprintDialog(
        inversions: knownInversions(character), rng: rng ?? Random()),
  );
}

class _ImprintDialog extends StatefulWidget {
  final List<String> inversions;
  final Random rng;

  const _ImprintDialog({required this.inversions, required this.rng});

  @override
  State<_ImprintDialog> createState() => _ImprintDialogState();
}

class _ImprintDialogState extends State<_ImprintDialog> {
  late int _index = rollImprint(widget.inversions.length, widget.rng);
  bool _rolled = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final count = widget.inversions.length;
    return AlertDialog(
      title: Text(l10n.imprintTitle),
      contentPadding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < count; i++)
                ListTile(
                  dense: true,
                  selected: i == _index,
                  leading: CircleAvatar(radius: 12, child: Text('${i + 1}')),
                  title: Text(trData(widget.inversions[i])),
                  subtitle: i == _index && _rolled
                      ? Text(l10n.imprintRolled(i + 1, count))
                      : null,
                  onTap: () => setState(() {
                    _index = i;
                    _rolled = false;
                  }),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Text(
                    l10n.imprintResult(trData(widget.inversions[_index])),
                    style: theme.textTheme.titleSmall),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Text(l10n.imprintOwnDie,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.outline)),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => setState(() {
            _index = rollImprint(count, widget.rng);
            _rolled = true;
          }),
          child: Text(l10n.rollAgain),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, widget.inversions[_index]),
          child: Text(l10n.ok),
        ),
      ],
    );
  }
}

/// Shown under the condition chips while a branded character is
/// Compromised: names the inversion the Unstable Imprint sets off, with a
/// Roll when there is more than one to choose between. The rolled result
/// stays on the banner until the character is no longer Compromised (the
/// banner is then removed, and its state with it); nothing is saved.
class UnstableImprintBanner extends StatefulWidget {
  /// Injectable for tests.
  final Random? rng;

  const UnstableImprintBanner({super.key, this.rng});

  @override
  State<UnstableImprintBanner> createState() => _UnstableImprintBannerState();
}

class _UnstableImprintBannerState extends State<UnstableImprintBanner> {
  String? _result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final inversions = knownInversions(character);
    // A result for an inversion no longer known is stale.
    final result = inversions.contains(_result) ? _result : null;
    final String text;
    if (inversions.isEmpty) {
      text = l10n.imprintNone;
    } else if (inversions.length == 1) {
      text = l10n.imprintResult(trData(inversions.single));
    } else if (result != null) {
      text = l10n.imprintResult(trData(result));
    } else {
      text = l10n.imprintBanner;
    }
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber, color: colors.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(color: colors.onErrorContainer)),
          ),
          if (inversions.length > 1)
            TextButton(
              onPressed: () async {
                final rolled =
                    await unstableImprintFlow(context, rng: widget.rng);
                if (rolled != null && mounted) {
                  setState(() => _result = rolled);
                }
              },
              child: Text(result == null ? l10n.roll : l10n.rollAgain),
            ),
        ],
      ),
    );
  }
}

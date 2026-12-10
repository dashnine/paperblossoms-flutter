import 'package:flutter/material.dart';

import '../data_l10n.dart';
import '../helpers.dart';
import '../item.dart';
import '../item_group.dart';
import '../l10n/l10n.dart';
import 'item_editor_state.dart';
import 'item_editor_widgets.dart';

/// The patterns on one owned item, on a page of their own: the same
/// [PatternsSection] and the same [ItemEditorState] as the item editor,
/// without the rest of the form. Pops with the changed `List<Item>`, or
/// null when nothing changed.
class ItemPatternsPage extends StatefulWidget {
  final ItemGroup group;

  const ItemPatternsPage({super.key, required this.group});

  @override
  State<ItemPatternsPage> createState() => _ItemPatternsPageState();
}

class _ItemPatternsPageState extends State<ItemPatternsPage> {
  late final _state = ItemEditorState.editing(widget.group);

  void _changed({BuildContext? anchor}) => setState(() {});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: !_state.isDirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await confirmDialog(
          context,
          title: l10n.unsavedChanges,
          body: l10n.discardItemChanges,
          confirmLabel: l10n.discard,
          cancelLabel: l10n.keepEditing,
        );
        if (discard && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar:
            AppBar(title: Text(l10n.patternsTitle(trData(widget.group.name)))),
        bottomNavigationBar: PinnedAction(
          label: l10n.done,
          onPressed: () => Navigator.pop<List<Item>>(
              context, _state.isDirty ? _state.result : null),
        ),
        body: ItemPageBody(
          children: [
            if (_state.needsChoice)
              OutOfDateNotice(state: _state, onChanged: _changed)
            else
              PatternsSection(state: _state, onChanged: _changed),
          ],
        ),
      ),
    );
  }
}

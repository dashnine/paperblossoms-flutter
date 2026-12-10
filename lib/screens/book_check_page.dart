import 'package:flutter/material.dart';

import '../data_l10n.dart';
import '../item_group.dart';
import '../item_pattern_text.dart';
import '../l10n/l10n.dart';
import 'item_editor_widgets.dart';

/// Lists the owned book items a reset would change, each with what would
/// change, and pops with the ones the player ticked. Nothing is ticked to
/// begin with: an item changed on purpose looks the same as one saved by an
/// older build, and only the player knows which is which.
class BookCheckPage extends StatefulWidget {
  final List<ItemGroup> differing;

  const BookCheckPage({super.key, required this.differing});

  @override
  State<BookCheckPage> createState() => _BookCheckPageState();
}

class _BookCheckPageState extends State<BookCheckPage> {
  final _ticked = <ItemGroup>{};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final differing = widget.differing;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.bookCheckTitle)),
      bottomNavigationBar: differing.isEmpty
          ? null
          : PinnedAction(
              label: l10n.bookCheckReset,
              onPressed: _ticked.isEmpty
                  ? null
                  : () => Navigator.pop(context, [
                        for (final group in differing)
                          if (_ticked.contains(group)) group
                      ]),
            ),
      body: ItemPageBody(
        children: [
          Text(differing.isEmpty ? l10n.bookCheckNone : l10n.bookCheckBody),
          for (final group in differing)
            CheckboxListTile(
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              value: _ticked.contains(group),
              onChanged: (ticked) => setState(() => ticked == true
                  ? _ticked.add(group)
                  : _ticked.remove(group)),
              title: Text(trData(group.name)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The book entry the differences are measured against.
                  if (group.isRenamed) Text(trData(group.bookName)),
                  for (final line in _differences(l10n, group)) Text(line),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// What a reset would change, a line per grip that changes.
  List<String> _differences(AppLocalizations l10n, ItemGroup group) {
    final differences = group.bookDifferences;
    final book = group.bookRows!;
    return [
      for (var i = 0; i < differences.length; i++)
        if (differences[i].isNotEmpty)
          [
            if (book.length > 1) '${trData(book[i].grip)}: ',
            describeChanges(l10n, differences[i]),
          ].join(),
    ];
  }
}

// ui/move/move_destination_sheet.dart
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/move_destination_controller.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/selection/selection.dart';
import 'package:provider/provider.dart';

/// Pops with the chosen [ScannedDocumentGroupModel]. Needs a
/// [MoveDestinationController] above it, because a modal route sits outside
/// the screen's provider subtree.
class MoveDestinationSheet extends StatelessWidget {
  const MoveDestinationSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select<MoveDestinationController, ItemsStatus>(
      (c) => c.status,
    );
    final count = context.select<MoveDestinationController, int>(
      (c) => c.documentCount,
    );
    final destinations = context
        .select<MoveDestinationController, List<dynamic>>(
          (c) => c.destinations,
        );
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppPadding.all),
              child: Text(
                t.docs.move.sheet.title(n: count),
                style: textTheme.titleMedium,
              ),
            ),
            Flexible(
              child: switch (status) {
                ItemsStatus.loading => Center(
                  child: CircularProgressIndicator.adaptive(
                    semanticsLabel: t.common.status.loading,
                  ),
                ),
                ItemsStatus.failed => Center(
                  child: Text(t.common.status.failed),
                ),
                ItemsStatus.ready when destinations.isEmpty => Center(
                  child: Text(t.docs.move.sheet.empty),
                ),
                ItemsStatus.ready => ListView.builder(
                  shrinkWrap: true,
                  itemCount: destinations.length,
                  itemBuilder: (context, index) {
                    final group = destinations[index];

                    return ListTile(
                      title: Text(
                        group.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        t.docs.main.status.documentCount(
                          n: group.documentCount,
                        ),
                      ),
                      onTap: () => Navigator.of(context).pop(group),
                    );
                  },
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

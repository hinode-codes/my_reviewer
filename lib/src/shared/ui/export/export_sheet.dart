import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/export/export_action.dart';
import 'package:my_reviewer/src/shared/ui/export/share_action_chip.dart';

/// Bottom sheet offering [actions]. Pops with the chosen [ExportAction], or
/// null when dismissed. It does not run anything itself; see `presentExport`.
class ExportSheet extends StatelessWidget {
  const ExportSheet({super.key, required this.title, required this.actions});

  final String title;
  final List<ExportAction> actions;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final action in actions)
                  ShareActionChip(
                    icon: _iconFor(action),
                    label: _labelFor(action),
                    onTap: () => Navigator.pop(context, action),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(ExportAction action) => switch (action) {
    ExportAction.download => Icons.download_outlined,
    ExportAction.saveToGallery => Icons.image_outlined,
    ExportAction.copy => Icons.copy_outlined,
    ExportAction.share => Icons.share_outlined,
  };

  String _labelFor(ExportAction action) => switch (action) {
    ExportAction.download => t.common.export.actions.download,
    ExportAction.saveToGallery => t.common.export.actions.saveToGallery,
    ExportAction.copy => t.common.export.actions.copy,
    ExportAction.share => t.common.export.actions.share,
  };
}

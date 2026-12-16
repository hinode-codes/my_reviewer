import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class ReadonlyPromptTile extends StatelessWidget {
  const ReadonlyPromptTile({
    super.key,
    required this.label,
    required this.prompt,
  });

  final String label;
  final String prompt;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: prompt));
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(t.settings.main.prompt.copiedSnack)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final promptStrings = t.settings.main.prompt;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppPadding.all,
        AppSpacing.xs,
        AppPadding.all,
        AppPadding.all,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              IconButton(
                tooltip: promptStrings.copy,
                icon: const Icon(Icons.copy_rounded, size: 18),
                onPressed: () => unawaited(_copy(context)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          TextFormField(
            key: ValueKey(prompt),
            initialValue: prompt,
            readOnly: true,
            minLines: 6,
            maxLines: 12,
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              height: 1.4,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: colorScheme.surfaceContainerLowest,
              border: const OutlineInputBorder(),
              helperText: promptStrings.readonlyHint,
            ),
          ),
        ],
      ),
    );
  }
}

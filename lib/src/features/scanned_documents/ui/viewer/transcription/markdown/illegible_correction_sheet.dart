import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/illegible_text.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/dialogs/confirmation.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/confirmation_dialog.dart';

typedef IllegibleSuggestionLoader = Future<List<String>> Function();

class IllegibleCorrectionSheet extends StatefulWidget {
  const IllegibleCorrectionSheet({
    super.key,
    required this.before,
    required this.after,
    this.loadSuggestions,
  });

  final String before;
  final String after;

  /// Null = manual entry only.
  final IllegibleSuggestionLoader? loadSuggestions;

  /// Resolves to the chosen replacement, or null when the user keeps it.
  static Future<String?> show(
    BuildContext context, {
    required String before,
    required String after,
    IllegibleSuggestionLoader? loadSuggestions,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => IllegibleCorrectionSheet(
        before: before,
        after: after,
        loadSuggestions: loadSuggestions,
      ),
    );
  }

  @override
  State<IllegibleCorrectionSheet> createState() =>
      _IllegibleCorrectionSheetState();
}

class _IllegibleCorrectionSheetState extends State<IllegibleCorrectionSheet> {
  final _controller = TextEditingController();
  late final Future<List<String>>? _suggestions = widget.loadSuggestions
      ?.call();
  bool _isConfirming = false;
  bool _showEmptyError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    if (_controller.text.trim().isEmpty) {
      if (!_showEmptyError) {
        setState(() => _showEmptyError = true);
      }
      return;
    }

    unawaited(_confirmAndApply(_controller.text));
  }

  Future<void> _confirmAndApply(String rawValue) async {
    if (_isConfirming) {
      return;
    }

    final value = rawValue.trim();
    if (value.isEmpty) {
      if (!_showEmptyError) {
        setState(() => _showEmptyError = true);
      }
      return;
    }

    if (_showEmptyError) {
      setState(() => _showEmptyError = false);
    }

    _isConfirming = true;
    try {
      final tr = t.docs.transcription.illegible.confirm;
      final choice = await ConfirmationDialog.show(
        context,
        title: tr.title,
        message: tr.message(replacement: value),
        confirmLabel: tr.actions.confirm,
        cancelLabel: tr.actions.cancel,
      );

      if (!mounted || choice != ConfirmChoice.confirm) {
        return;
      }

      Navigator.of(context).pop(value);
    } finally {
      _isConfirming = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = t.docs.transcription.illegible;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final suggestions = _suggestions;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr.title, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text.rich(
            TextSpan(
              style: theme.textTheme.bodyLarge,
              children: [
                TextSpan(text: widget.before),
                TextSpan(
                  text: IllegibleText.token,
                  style: TextStyle(
                    backgroundColor: scheme.errorContainer,
                    color: scheme.onErrorContainer,
                  ),
                ),
                TextSpan(text: widget.after),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (suggestions != null)
            _SuggestionChips(
              future: suggestions,
              onPick: (value) => unawaited(_confirmAndApply(value)),
            ),
          TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onChanged: (value) {
              if (_showEmptyError && value.trim().isNotEmpty) {
                setState(() => _showEmptyError = false);
              }
            },
            onSubmitted: (_) => _apply(),
            decoration: InputDecoration(
              hintText: tr.inputHint,
              errorText: _showEmptyError ? tr.emptyError : null,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(tr.keep),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton(onPressed: _apply, child: Text(tr.apply)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SuggestionChips extends StatelessWidget {
  const _SuggestionChips({required this.future, required this.onPick});

  final Future<List<String>> future;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final tr = t.docs.transcription.illegible;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: FutureBuilder<List<String>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return Text(tr.suggestionsLoading);
          }

          final options = snapshot.data ?? const <String>[];

          if (snapshot.hasError || options.isEmpty) {
            return Text(tr.suggestionsNone);
          }

          return Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final option in options)
                ActionChip(
                  label: Text(option),
                  onPressed: () => onPick(option),
                ),
            ],
          );
        },
      ),
    );
  }
}

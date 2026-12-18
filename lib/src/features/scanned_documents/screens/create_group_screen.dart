import 'package:flutter/services.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/use_cases/create_empty_group_use_case.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/ui/text_field/name_text_field.dart';

/// Full-page form for creating an empty document group with a chosen name.
class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key, required this.onCreated});

  final ValueChanged<String> onCreated;

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  String _groupName = '';
  String? _errorText;
  bool _isSubmitting = false;

  void _onNameChanged(String value) {
    _groupName = value;

    if (_errorText != null) {
      setState(() {
        _errorText = null;
      });
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) {
      return;
    }

    final trimmed = _groupName.trim();
    if (trimmed.isEmpty) {
      HapticFeedback.warningNotification();
      setState(() {
        _errorText =
            t.docs.scan.preview.bottomSheet.fields.groupName.errors.empty;
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    try {
      final groupId = await getIt<CreateEmptyGroupUseCase>()((
        groupName: trimmed,
        folderId: null,
      ));

      if (!mounted) {
        return;
      }

      widget.onCreated(groupId);
    } catch (err) {
      logger.error('Failed to create empty group: $err');

      if (!mounted) {
        return;
      }

      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.docs.add.create.errors.failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final createStrings = t.docs.add.create;
    final fieldStrings = t.docs.scan.preview.bottomSheet.fields.groupName;

    return Scaffold(
      appBar: AppBar(title: Text(createStrings.title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppPadding.all),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                createStrings.subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              IgnorePointer(
                ignoring: _isSubmitting,
                child: NameTextField(
                  initialValue: '',
                  labelText: fieldStrings.label,
                  hintText: fieldStrings.placeholder,
                  errorText: _errorText,
                  onChanged: _onNameChanged,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator.adaptive(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.add),
                label: Text(createStrings.actions.create),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

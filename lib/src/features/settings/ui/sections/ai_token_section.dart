import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/settings/controllers/settings_controller.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';
import 'package:settings_ui/settings_ui.dart';

class AiTokenSection extends AbstractSettingsSection {
  const AiTokenSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: Text(t.settings.main.aiCredentials.section),
      tiles: const [CustomSettingsTile(child: _AiTokenEditor())],
    );
  }
}

class _AiTokenEditor extends StatefulWidget {
  const _AiTokenEditor();

  @override
  State<_AiTokenEditor> createState() => _AiTokenEditorState();
}

class _AiTokenEditorState extends State<_AiTokenEditor> {
  late final TextEditingController _controller;
  String _savedToken = '';
  bool _obscure = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _savedToken = context.read<SettingsController>().effectiveAiToken;
    _controller = TextEditingController(text: _savedToken);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _hasChanges => _controller.text.trim() != _savedToken.trim();

  void _undo() {
    final settings = context.read<SettingsController>();

    if (_hasChanges) {
      setState(() {
        _controller.text = _savedToken;
        _controller.selection = TextSelection.collapsed(
          offset: _controller.text.length,
        );
      });
      return;
    }

    final previous = settings.consumePreviousAiToken();
    if (previous != null) {
      setState(() {
        _controller.text = previous;
        _controller.selection = TextSelection.collapsed(
          offset: _controller.text.length,
        );
      });
    }
  }

  Future<void> _save() async {
    if (!_hasChanges || _isSaving) return;
    setState(() => _isSaving = true);

    final settings = context.read<SettingsController>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await settings.setAiToken(_controller.text);
      if (!mounted) return;
      setState(() {
        _savedToken = settings.effectiveAiToken;
        _controller.text = _savedToken;
      });
      messenger.showSnackBar(
        SnackBar(content: Text(t.settings.main.aiCredentials.savedSnack)),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final persistedToken = context.select<SettingsController, String>(
      (c) => c.effectiveAiToken,
    );
    final hasPreviousInMemory = context.select<SettingsController, bool>(
      (c) => c.previousAiToken != null,
    );
    final hasCustomToken = context.select<SettingsController, bool>(
      (c) => c.hasCustomAiToken,
    );

    if (!_hasChanges && persistedToken != _savedToken) {
      _savedToken = persistedToken;
      _controller.text = persistedToken;
    }

    final canUndo = !_isSaving && (_hasChanges || hasPreviousInMemory);
    final canSave = !_isSaving && _hasChanges;
    final strings = t.settings.main.aiCredentials;

    return Padding(
      padding: const EdgeInsets.all(AppPadding.all),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _controller,
            obscureText: _obscure,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: strings.inputLabel,
              helperText: hasCustomToken
                  ? strings.customHelper
                  : strings.envDefaultHelper,
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: _obscure ? strings.showToken : strings.hideToken,
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: canUndo ? _undo : null,
                icon: const Icon(Icons.undo_rounded, size: 16),
                label: Text(strings.undo),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton.icon(
                onPressed: canSave ? _save : null,
                icon: const Icon(Icons.save_outlined, size: 16),
                label: Text(strings.save),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/constants/ai_model.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';

class ModelDropdownTile extends StatelessWidget {
  const ModelDropdownTile({
    super.key,
    required this.label,
    required this.selectedModel,
    required this.onChanged,
  });

  final String label;
  final String selectedModel;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppPadding.all,
        vertical: AppSpacing.sm,
      ),
      child: DropdownButtonFormField<String>(
        key: ValueKey(selectedModel),
        initialValue: selectedModel,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.memory_rounded),
        ),
        items: [
          for (final model in availableGeminiModels)
            DropdownMenuItem<String>(
              value: model,
              child: Text(model, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: onChanged,
      ),
    );
  }
}

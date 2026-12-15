import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

/// Picks a whole number between [min] and [max] with a slider. Returns null
/// when cancelled.
abstract final class IntSettingDialog {
  static Future<int?> show(
    BuildContext context, {
    required String title,
    required int value,
    required int min,
    required int max,
    int step = 1,
  }) {
    return showDialog<int>(
      context: context,
      builder: (_) => _IntSettingDialog(
        title: title,
        initialValue: value,
        min: min,
        max: max,
        step: step,
      ),
    );
  }
}

class _IntSettingDialog extends StatefulWidget {
  const _IntSettingDialog({
    required this.title,
    required this.initialValue,
    required this.min,
    required this.max,
    required this.step,
  });

  final String title;
  final int initialValue;
  final int min;
  final int max;
  final int step;

  @override
  State<_IntSettingDialog> createState() => _IntSettingDialogState();
}

class _IntSettingDialogState extends State<_IntSettingDialog> {
  late int _value = widget.initialValue.clamp(widget.min, widget.max);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$_value', style: Theme.of(context).textTheme.headlineMedium),
          Slider(
            value: _value.toDouble(),
            min: widget.min.toDouble(),
            max: widget.max.toDouble(),
            divisions: (widget.max - widget.min) ~/ widget.step,
            label: '$_value',
            onChanged: (value) => setState(() => _value = value.round()),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.common.actions.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _value),
          child: Text(t.common.actions.confirm),
        ),
      ],
    );
  }
}
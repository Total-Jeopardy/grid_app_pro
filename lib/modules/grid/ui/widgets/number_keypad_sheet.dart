import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void> showNumberKeypadSheet({
  required BuildContext context,
  Key? sheetKey,
  int? initialValue,
  required ValueChanged<int?> onValueChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isDismissible: true,
    enableDrag: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: NumberKeypadSheet(
        key: sheetKey,
        initialValue: initialValue,
        onValueChanged: onValueChanged,
      ),
    ),
  );
}

class NumberKeypadSheet extends StatefulWidget {
  const NumberKeypadSheet({
    super.key,
    this.initialValue,
    required this.onValueChanged,
  });

  final int? initialValue;
  final ValueChanged<int?> onValueChanged;

  @override
  State<NumberKeypadSheet> createState() => _NumberKeypadSheetState();
}

class _NumberKeypadSheetState extends State<NumberKeypadSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue?.toString() ?? '');
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant NumberKeypadSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      _controller.text = widget.initialValue?.toString() ?? '';
    }
  }

  void _onTextChanged() {
    final raw = _controller.text.trim();
    if (raw.isEmpty) {
      widget.onValueChanged(null);
      return;
    }
    final parsed = int.tryParse(raw);
    if (parsed == null || parsed < 0 || parsed > 99) {
      return;
    }
    widget.onValueChanged(parsed);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.clear();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter a number (0-99)',
                counterText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Changes are saved as you type.',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

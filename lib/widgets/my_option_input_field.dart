import 'package:flutter/material.dart';
import '../core/constants/ui_values.dart';

class MyOptionInputField extends StatelessWidget {
  final String label;
  final List<String> values;
  final Function(int index, String value) onChanged;
  final VoidCallback onAdd;
  final Function(int index) onRemove;

  const MyOptionInputField({
    super.key,
    required this.label,
    required this.values,
    required this.onChanged,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.montStyle.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        ...values.asMap().entries.map((entry) {
          final index = entry.key;
          final value = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: "Giá trị ${index + 1}",
                      border: const OutlineInputBorder(),
                    ),
                    controller: TextEditingController(text: value),
                    onChanged: (text) => onChanged(index, text),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => onRemove(index),
                ),
              ],
            ),
          );
        }),
        TextButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add_circle_outline),
          label: const Text("Thêm giá trị"),
        ),
      ],
    );
  }
}

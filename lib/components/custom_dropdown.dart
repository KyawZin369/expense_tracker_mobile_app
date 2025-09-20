import 'package:flutter/material.dart';

// Custom Dropdown Select Component
class CustomDropdown<T> extends StatelessWidget {
  final String? labelText;
  final String? hintText;
  final String? helperText;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final void Function(T?)? onChanged;
  final String? Function(T?)? validator;
  final bool enabled;
  final bool required;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool isExpanded;
  final int? maxLines;
  final String? disabledHint;

  const CustomDropdown({
    super.key,
    this.labelText,
    this.hintText,
    this.helperText,
    this.value,
    required this.items,
    this.onChanged,
    this.validator,
    this.enabled = true,
    this.required = false,
    this.prefixIcon,
    this.suffixIcon,
    this.isExpanded = true,
    this.maxLines,
    this.disabledHint,
  });

  String? _defaultValidator(T? value) {
    if (required && value == null) {
      return 'Please select an option';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null && required) ...[
          RichText(
            text: TextSpan(
              text: labelText!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
              children: const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: Colors.red),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        DropdownButtonFormField<T>(
          value: value,
          items: items,
          onChanged: enabled ? onChanged : null,
          validator: validator ?? _defaultValidator,
          decoration: InputDecoration(
            labelText: labelText,
            hintText: hintText,
            helperText: helperText,
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            filled: !enabled,
            fillColor: !enabled
                ? Theme.of(context).disabledColor.withOpacity(0.1)
                : null,
          ),
          isExpanded: isExpanded,
          disabledHint: disabledHint != null ? Text(disabledHint!) : null,
          style: Theme.of(context).textTheme.bodyLarge,
          dropdownColor: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    );
  }
}

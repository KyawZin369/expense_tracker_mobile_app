import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/constants/app_constants.dart';
import 'custom_dropdown.dart';

enum FormInputType { text, email, password, number, phone, multiline, currency }

class FormInput extends StatefulWidget {
  final String? labelText;
  final String? hintText;
  final String? helperText;
  final String? prefixText;
  final String? suffixText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final FormInputType inputType;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function(String?)? onChanged;
  final void Function(String?)? onSaved;
  final void Function()? onTap;
  final bool enabled;
  final bool readOnly;
  final bool required;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final double? maxAmount;
  final String? initialValue;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final void Function(String)? onFieldSubmitted;
  final bool autofocus;
  final bool obscureText;
  final String currencySymbol;

  const FormInput({
    super.key,
    this.labelText,
    this.hintText,
    this.helperText,
    this.prefixText,
    this.suffixText,
    this.prefixIcon,
    this.suffixIcon,
    this.inputType = FormInputType.text,
    this.controller,
    this.validator,
    this.onChanged,
    this.onSaved,
    this.onTap,
    this.enabled = true,
    this.readOnly = false,
    this.required = false,
    this.maxLines,
    this.minLines,
    this.maxLength,
    this.maxAmount,
    this.initialValue,
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
    this.autofocus = false,
    this.obscureText = false,
    this.currencySymbol = '\$',
  });

  @override
  State<FormInput> createState() => _FormInputState();
}

class _FormInputState extends State<FormInput> {
  late bool _isObscured;
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.inputType == FormInputType.password;
    _controller =
        widget.controller ?? TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  TextInputType get _keyboardType {
    switch (widget.inputType) {
      case FormInputType.email:
        return TextInputType.emailAddress;
      case FormInputType.number:
      case FormInputType.currency:
        return const TextInputType.numberWithOptions(decimal: true);
      case FormInputType.phone:
        return TextInputType.phone;
      case FormInputType.multiline:
        return TextInputType.multiline;
      case FormInputType.text:
      case FormInputType.password:
      default:
        return TextInputType.text;
    }
  }

  List<TextInputFormatter> get _inputFormatters {
    switch (widget.inputType) {
      case FormInputType.number:
      case FormInputType.currency:
        return [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))];
      case FormInputType.phone:
        return [FilteringTextInputFormatter.digitsOnly];
      default:
        return [];
    }
  }

  String? _defaultValidator(String? value) {
    if (widget.required && (value == null || value.trim().isEmpty)) {
      return 'This field is required';
    }

    switch (widget.inputType) {
      case FormInputType.email:
        if (value != null && value.isNotEmpty) {
          final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
          if (!emailRegex.hasMatch(value)) {
            return 'Please enter a valid email address';
          }
        }
        break;
      case FormInputType.number:
      case FormInputType.currency:
        if (value != null && value.isNotEmpty) {
          final number = double.tryParse(value);
          if (number == null) {
            return 'Please enter a valid number';
          }
          if (number <= 0) {
            return 'Please enter a positive number';
          }
          if (widget.maxAmount != null && number > widget.maxAmount!) {
            return 'Amount cannot exceed ${widget.currencySymbol}${widget.maxAmount!.toStringAsFixed(2)}';
          }
        }
        break;
      case FormInputType.password:
        if (value != null && value.isNotEmpty && value.length < 6) {
          return 'Password must be at least 6 characters';
        }
        break;
      default:
        break;
    }

    return null;
  }

  Widget? get _buildSuffixIcon {
    if (widget.inputType == FormInputType.password) {
      return IconButton(
        icon: Icon(_isObscured ? Icons.visibility : Icons.visibility_off),
        onPressed: () {
          setState(() {
            _isObscured = !_isObscured;
          });
        },
      );
    }
    return widget.suffixIcon;
  }

  String? get _effectivePrefixText {
    if (widget.inputType == FormInputType.currency) {
      return '${widget.currencySymbol} ';
    }
    return widget.prefixText;
  }

  Widget? get _effectivePrefixIcon {
    if (widget.prefixIcon != null) return widget.prefixIcon;

    switch (widget.inputType) {
      case FormInputType.email:
        return const Icon(Icons.email_outlined);
      case FormInputType.password:
        return const Icon(Icons.lock_outline);
      case FormInputType.phone:
        return const Icon(Icons.phone_outlined);
      case FormInputType.currency:
        return const Icon(Icons.attach_money);
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.labelText != null && widget.required) ...[
          RichText(
            text: TextSpan(
              text: widget.labelText!,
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
        TextFormField(
          controller: _controller,
          focusNode: widget.focusNode,
          decoration: InputDecoration(
            labelText: widget.labelText,
            hintText: widget.hintText,
            helperText: widget.helperText,
            prefixText: _effectivePrefixText,
            suffixText: widget.suffixText,
            prefixIcon: _effectivePrefixIcon,
            suffixIcon: _buildSuffixIcon,
            counterText: widget.maxLength != null ? null : '',
            filled: !widget.enabled,
            fillColor: !widget.enabled
                ? Theme.of(context).disabledColor.withOpacity(0.1)
                : null,
          ),
          keyboardType: _keyboardType,
          inputFormatters: _inputFormatters,
          validator: widget.validator ?? _defaultValidator,
          onChanged: widget.onChanged,
          onSaved: widget.onSaved,
          onTap: widget.onTap,
          onFieldSubmitted: widget.onFieldSubmitted,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          maxLines: widget.inputType == FormInputType.multiline
              ? (widget.maxLines ?? 3)
              : (widget.maxLines ?? 1),
          minLines: widget.minLines,
          maxLength: widget.maxLength,
          textInputAction: widget.textInputAction,
          autofocus: widget.autofocus,
          obscureText: widget.inputType == FormInputType.password
              ? _isObscured
              : widget.obscureText,
        ),
      ],
    );
  }
}

// Specialized form input components for common use cases

class CurrencyInput extends StatelessWidget {
  final String? labelText;
  final String? hintText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function(String?)? onChanged;
  final bool required;
  final double? maxAmount;
  final String currencySymbol;
  final bool enabled;

  const CurrencyInput({
    super.key,
    this.labelText,
    this.hintText,
    this.controller,
    this.validator,
    this.onChanged,
    this.required = false,
    this.maxAmount,
    this.currencySymbol = '\$',
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return FormInput(
      labelText: labelText,
      hintText: hintText,
      controller: controller,
      validator: validator,
      onChanged: onChanged,
      required: required,
      maxAmount: maxAmount,
      currencySymbol: currencySymbol,
      enabled: enabled,
      inputType: FormInputType.currency,
      textInputAction: TextInputAction.done,
    );
  }
}

class EmailInput extends StatelessWidget {
  final String? labelText;
  final String? hintText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function(String?)? onChanged;
  final bool required;
  final bool enabled;

  const EmailInput({
    super.key,
    this.labelText = 'Email',
    this.hintText = 'Enter your email address',
    this.controller,
    this.validator,
    this.onChanged,
    this.required = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return FormInput(
      labelText: labelText,
      hintText: hintText,
      controller: controller,
      validator: validator,
      onChanged: onChanged,
      required: required,
      enabled: enabled,
      inputType: FormInputType.email,
      textInputAction: TextInputAction.next,
    );
  }
}

class PasswordInput extends StatelessWidget {
  final String? labelText;
  final String? hintText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function(String?)? onChanged;
  final bool required;
  final bool enabled;

  const PasswordInput({
    super.key,
    this.labelText = 'Password',
    this.hintText = 'Enter your password',
    this.controller,
    this.validator,
    this.onChanged,
    this.required = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return FormInput(
      labelText: labelText,
      hintText: hintText,
      controller: controller,
      validator: validator,
      onChanged: onChanged,
      required: required,
      enabled: enabled,
      inputType: FormInputType.password,
      textInputAction: TextInputAction.done,
    );
  }
}

class MultilineInput extends StatelessWidget {
  final String? labelText;
  final String? hintText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function(String?)? onChanged;
  final bool required;
  final int maxLines;
  final int? maxLength;
  final bool enabled;

  const MultilineInput({
    super.key,
    this.labelText,
    this.hintText,
    this.controller,
    this.validator,
    this.onChanged,
    this.required = false,
    this.maxLines = 3,
    this.maxLength,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return FormInput(
      labelText: labelText,
      hintText: hintText,
      controller: controller,
      validator: validator,
      onChanged: onChanged,
      required: required,
      maxLines: maxLines,
      maxLength: maxLength,
      enabled: enabled,
      inputType: FormInputType.multiline,
      textInputAction: TextInputAction.newline,
    );
  }
}

// Input field with button beside it
class InputWithButton extends StatelessWidget {
  final String? labelText;
  final String? hintText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function(String?)? onChanged;
  final VoidCallback? onButtonPressed;
  final String buttonText;
  final IconData? buttonIcon;
  final bool required;
  final bool enabled;
  final FormInputType inputType;
  final String? initialValue;

  const InputWithButton({
    super.key,
    this.labelText,
    this.hintText,
    this.controller,
    this.validator,
    this.onChanged,
    this.onButtonPressed,
    this.buttonText = 'Add',
    this.buttonIcon,
    this.required = false,
    this.enabled = true,
    this.inputType = FormInputType.text,
    this.initialValue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null) ...[
          RichText(
            text: TextSpan(
              text: labelText!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
              children: required
                  ? const [
                      TextSpan(
                        text: ' *',
                        style: TextStyle(color: Colors.red),
                      ),
                    ]
                  : [],
            ),
          ),
          const SizedBox(height: 8),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: FormInput(
                hintText: hintText,
                controller: controller,
                validator: validator,
                onChanged: onChanged,
                required: required,
                enabled: enabled,
                inputType: inputType,
                initialValue: initialValue,
              ),
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(top: 0),
              child: ElevatedButton.icon(
                onPressed: enabled ? onButtonPressed : null,
                icon: Icon(buttonIcon ?? Icons.add, size: 20),
                label: Text(buttonText),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  minimumSize: const Size(0, 48),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// Specialized dropdown components for common use cases

class ThemeDropdown extends StatelessWidget {
  final ThemeMode? value;
  final void Function(ThemeMode?)? onChanged;
  final bool required;
  final bool enabled;

  const ThemeDropdown({
    super.key,
    this.value,
    this.onChanged,
    this.required = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return CustomDropdown<ThemeMode>(
      labelText: 'Theme',
      hintText: 'Select theme',
      value: value,
      required: required,
      enabled: enabled,
      prefixIcon: const Icon(Icons.palette_outlined),
      items: ThemeMode.values.map((mode) {
        return DropdownMenuItem<ThemeMode>(
          value: mode,
          child: Row(
            children: [
              Icon(
                _getThemeIcon(mode),
                size: 20,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
              const SizedBox(width: 12),
              Text(_getThemeDisplayName(mode)),
            ],
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  IconData _getThemeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return Icons.light_mode;
      case ThemeMode.dark:
        return Icons.dark_mode;
      case ThemeMode.system:
        return Icons.settings_brightness;
    }
  }

  String _getThemeDisplayName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }
}

class LanguageDropdown extends StatelessWidget {
  final Locale? value;
  final void Function(Locale?)? onChanged;
  final bool required;
  final bool enabled;
  final List<Locale> supportedLocales;

  const LanguageDropdown({
    super.key,
    this.value,
    this.onChanged,
    this.required = false,
    this.enabled = true,
    this.supportedLocales = const [Locale('en'), Locale('my')],
  });

  @override
  Widget build(BuildContext context) {
    return CustomDropdown<Locale>(
      labelText: 'Language',
      hintText: 'Select language',
      value: value,
      required: required,
      enabled: enabled,
      prefixIcon: const Icon(Icons.language_outlined),
      items: supportedLocales.map((locale) {
        return DropdownMenuItem<Locale>(
          value: locale,
          child: Row(
            children: [
              Text(
                _getLanguageFlag(locale.languageCode),
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(width: 12),
              Text(_getLanguageDisplayName(locale.languageCode)),
            ],
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  String _getLanguageFlag(String languageCode) {
    switch (languageCode) {
      case 'en':
        return '🇺🇸';
      case 'my':
        return '🇲🇲';
      default:
        return '🌐';
    }
  }

  String _getLanguageDisplayName(String languageCode) {
    switch (languageCode) {
      case 'en':
        return 'English';
      case 'my':
        return 'Myanmar (မြန်မာ)';
      default:
        return languageCode.toUpperCase();
    }
  }
}

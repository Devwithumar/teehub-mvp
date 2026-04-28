import 'package:flutter/material.dart';

import '../../../core/constants/text_styles.dart';

class CountryPhoneOption {
  final String name;
  final String dialCode;
  final String flagEmoji;

  const CountryPhoneOption({
    required this.name,
    required this.dialCode,
    required this.flagEmoji,
  });
}

const List<CountryPhoneOption> kCountryPhoneOptions = [
  CountryPhoneOption(
    name: 'Nigeria',
    dialCode: '+234',
    flagEmoji: '\u{1F1F3}\u{1F1EC}',
  ),
  CountryPhoneOption(
    name: 'Ghana',
    dialCode: '+233',
    flagEmoji: '\u{1F1EC}\u{1F1ED}',
  ),
  CountryPhoneOption(
    name: 'Kenya',
    dialCode: '+254',
    flagEmoji: '\u{1F1F0}\u{1F1EA}',
  ),
  CountryPhoneOption(
    name: 'South Africa',
    dialCode: '+27',
    flagEmoji: '\u{1F1FF}\u{1F1E6}',
  ),
  CountryPhoneOption(
    name: 'United Kingdom',
    dialCode: '+44',
    flagEmoji: '\u{1F1EC}\u{1F1E7}',
  ),
  CountryPhoneOption(
    name: 'United States',
    dialCode: '+1',
    flagEmoji: '\u{1F1FA}\u{1F1F8}',
  ),
];

class ParsedPhone {
  final CountryPhoneOption option;
  final String localNumber;

  const ParsedPhone({
    required this.option,
    required this.localNumber,
  });
}

ParsedPhone parsePhone(String raw) {
  final trimmed = raw.trim().replaceAll(' ', '');
  for (final option in kCountryPhoneOptions) {
    if (trimmed.startsWith(option.dialCode)) {
      return ParsedPhone(
        option: option,
        localNumber: trimmed.substring(option.dialCode.length),
      );
    }
  }
  return ParsedPhone(
    option: kCountryPhoneOptions.first,
    localNumber: trimmed,
  );
}

class CountryPhoneField extends StatefulWidget {
  final String label;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final bool required;
  final String? helperText;

  const CountryPhoneField({
    super.key,
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.required = true,
    this.helperText,
  });

  @override
  State<CountryPhoneField> createState() => _CountryPhoneFieldState();
}

class _CountryPhoneFieldState extends State<CountryPhoneField> {
  late CountryPhoneOption _selectedOption;
  late TextEditingController _localController;

  @override
  void initState() {
    super.initState();
    final parsed = parsePhone(widget.initialValue);
    _selectedOption = parsed.option;
    _localController = TextEditingController(text: parsed.localNumber);
    WidgetsBinding.instance.addPostFrameCallback((_) => _emit());
  }

  @override
  void dispose() {
    _localController.dispose();
    super.dispose();
  }

  void _emit() {
    final local = _localController.text.replaceAll(RegExp(r'\s+'), '');
    widget.onChanged('${_selectedOption.dialCode}$local');
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _localController,
      keyboardType: TextInputType.phone,
      validator: (value) {
        final local = (value ?? '').trim();
        if (widget.required && local.isEmpty) {
          return 'Required';
        }
        if (local.isNotEmpty && local.length < 7) {
          return 'Enter a valid phone number';
        }
        return null;
      },
      onChanged: (_) => _emit(),
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helperText,
        hintText: '8012345678',
        prefixIconConstraints: const BoxConstraints(minWidth: 168),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<CountryPhoneOption>(
              value: _selectedOption,
              borderRadius: BorderRadius.circular(12),
              style: AppTextStyles.caption,
              onChanged: (option) {
                if (option == null) return;
                setState(() => _selectedOption = option);
                _emit();
              },
              items: kCountryPhoneOptions
                  .map(
                    (option) => DropdownMenuItem(
                      value: option,
                      child: Text(
                        '${option.flagEmoji} ${option.name} ${option.dialCode}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ),
    );
  }
}

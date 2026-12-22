import 'package:flutter/material.dart';

import 'tr.dart';

const _languages = [
  (code: 'tr', flag: '🇹🇷', name: 'Türkçe'),
  (code: 'en', flag: '🇬🇧', name: 'English'),
];

/// Shows the selected language with its flag and opens the picker on tap.
class LanguageSwitchButton extends StatelessWidget {
  final ButtonStyle? style;

  const LanguageSwitchButton({super.key, this.style});

  @override
  Widget build(BuildContext context) {
    // It listens itself because a const widget is not rebuilt by its parent.
    return ValueListenableBuilder(
      valueListenable: appLanguage,
      builder: (context, _, __) {
        final selected = _languages[isTurkish() ? 0 : 1];
        return TextButton(
          onPressed: () => _showLanguagePicker(context, selected.code),
          style: style,
          child: Text('${selected.flag}  ${selected.name}'),
        );
      },
    );
  }
}

void _showLanguagePicker(BuildContext context, String selectedCode) {
  showModalBottomSheet<void>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final language in _languages)
            ListTile(
              leading:
                  Text(language.flag, style: const TextStyle(fontSize: 24)),
              title: Text(language.name),
              trailing: language.code == selectedCode
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                Navigator.pop(context);
                setAppLanguage(language.code);
              },
            ),
        ],
      ),
    ),
  );
}

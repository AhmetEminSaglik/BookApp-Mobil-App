import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const String developerEmail = "ahmeteminsaglik@gmail.com";
const String _appLabel = "BookApp Mobil";

/// Address that opens the phone's mail app with the message filled in.
Uri contactMailUri(String subject, String message) {
  final title = subject.isEmpty ? _appLabel : "$_appLabel - $subject";
  // Uri(queryParameters:) writes spaces as "+", which mail apps show as is.
  return Uri.parse("mailto:$developerEmail"
      "?subject=${Uri.encodeComponent(title)}"
      "&body=${Uri.encodeComponent(message)}");
}

Future<void> showContactDialog(BuildContext context) {
  return showDialog(
      context: context, builder: (context) => const _ContactDialog());
}

class _ContactDialog extends StatefulWidget {
  const _ContactDialog();

  @override
  State<_ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends State<_ContactDialog> {
  final _subject = TextEditingController();
  final _message = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _openMailApp() async {
    final message = _message.text.trim();
    if (message.isEmpty) {
      setState(() => _error = "Write a message first.");
      return;
    }
    bool opened;
    try {
      opened = await launchUrl(contactMailUri(_subject.text.trim(), message));
    } catch (e) {
      opened = false;
    }
    if (!mounted) return;
    if (opened) {
      Navigator.pop(context);
    } else {
      setState(() => _error =
          "No mail app was found. You can write to $developerEmail.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Contact the developer"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: _subject,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: "Subject")),
            TextField(
                controller: _message,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: "Message")),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 15),
                child: SelectableText(_error!,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.error)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel")),
        TextButton(
            onPressed: _openMailApp, child: const Text("Open mail app")),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_book_app/core/i18n/tr.dart';

/// Shown in place of a page's content when it could not be loaded.
class LoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const LoadError({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(tr(message),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17)),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: onRetry, child: Text(tr("Try again"))),
          ],
        ),
      ),
    );
  }
}

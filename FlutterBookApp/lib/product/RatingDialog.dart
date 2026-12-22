import 'package:flutter/material.dart';
import 'package:flutter_book_app/core/i18n/tr.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import '../util/ProductColor.dart';

/// Returns the chosen rating from 1 to 5, or null when the user cancels.
Future<int?> showRatingDialog(BuildContext context) {
  return showDialog<int>(
      context: context, builder: (context) => const _RatingDialog());
}

class _RatingDialog extends StatefulWidget {
  const _RatingDialog();

  @override
  State<_RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<_RatingDialog> {
  int _rating = 0;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(tr("Rate this book"), textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RatingBar.builder(
            itemSize: 42,
            itemBuilder: (context, _) =>
                const Icon(Icons.star, color: ProductColor.ratingColor),
            unratedColor: ProductColor.unRatingColor,
            onRatingUpdate: (value) => setState(() => _rating = value.round()),
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr("Cancel"))),
        TextButton(
            onPressed:
                _rating == 0 ? null : () => Navigator.pop(context, _rating),
            child: Text(tr("Add Book"))),
      ],
    );
  }
}

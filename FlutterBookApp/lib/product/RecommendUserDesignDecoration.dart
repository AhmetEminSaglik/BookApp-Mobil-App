import 'package:flutter/material.dart';
import 'package:flutter_book_app/core/i18n/tr.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../util/ProductColor.dart';

class RecommendUserDesignDecoration extends StatelessWidget {
  final Widget child;

  RecommendUserDesignDecoration({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          border: Border.all(width: 5, color: ProductColor.white),
          borderRadius: const BorderRadius.all(Radius.circular(100)),
          color: ProductColor.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.7),
              spreadRadius: 3,
              blurRadius: 5,
              offset: const Offset(0, 1),
            ),
          ]),
      child: child,
    );
  }
}

Widget getBookRatingShape(double rating) {
  double currentRating = rating;
  return RatingBar.builder(
      initialRating: rating,
      tapOnlyMode: false,
      allowHalfRating: true,
      itemBuilder: (context, _) => const Icon(
            Icons.star,
            color: ProductColor.ratingColor,
          ),
      unratedColor: ProductColor.unRatingColor,
      itemSize: 25,
      onRatingUpdate: (rating) {
        rating = currentRating;
      });
}

Text getReviewText(int totalReviews) {
  return Text(tr("{0} Reviews", [totalReviews]),
      style: const TextStyle(
          fontSize: 15, fontWeight: FontWeight.bold, color: ProductColor.grey));
}

Text getAveragePointText(double point) {
  return Text("$point",
      style: const TextStyle(
          fontSize: 15, fontWeight: FontWeight.bold, color: ProductColor.grey));
}

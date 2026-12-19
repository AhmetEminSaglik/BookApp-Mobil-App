import 'package:flutter/material.dart';

import '../util/ProductColor.dart';

/// Image from the internet. Shows [icon] when the image cannot be loaded.
class NetworkPicture extends StatelessWidget {
  final String url;
  final double width;
  final double height;
  final BoxFit fit;
  final IconData icon;

  const NetworkPicture(
      {super.key,
      required this.url,
      required this.width,
      required this.height,
      required this.icon,
      this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _fallback();
    return Image.network(url,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _fallback());
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      color: ProductColor.darkWhite,
      child: Icon(icon, size: width / 2, color: ProductColor.grey),
    );
  }
}

import 'package:flutter/material.dart';

class BirdPhotoPlaceholder extends StatelessWidget {
  final double? height;
  final double iconSize;
  final Color background;
  final Color iconColor;
  final bool centered;

  const BirdPhotoPlaceholder({
    super.key,
    this.height,
    required this.iconSize,
    required this.background,
    required this.iconColor,
    this.centered = false,
  });

  @override
  Widget build(BuildContext context) {
    final icon = Icon(Icons.flutter_dash, size: iconSize, color: iconColor);
    return Container(
      height: height,
      color: background,
      child: centered ? Center(child: icon) : icon,
    );
  }
}

import 'package:flutter/material.dart';

class ThreeImageRow extends StatelessWidget {
  final String img1;
  final String img2;
  final String img3;
  final double imageSize;
  final double spacing;

  const ThreeImageRow({
    super.key,
    required this.img1,
    required this.img2,
    required this.img3,
    this.imageSize = 100,
    this.spacing = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildImage(img1),
        SizedBox(width: spacing),
        _buildImage(img2),
        SizedBox(width: spacing),
        _buildImage(img3),
      ],
    );
  }

  Widget _buildImage(String path) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.asset(
        path,
        width: imageSize,
        height: imageSize,
        fit: BoxFit.cover,
      ),
    );
  }
}

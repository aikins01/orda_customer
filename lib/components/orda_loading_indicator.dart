import 'package:flutter/material.dart';

class OrdaLoadingIndicator extends StatelessWidget {
  final double? size;
  final Color? color;
  final double strokeWidth;

  const OrdaLoadingIndicator({
    super.key,
    this.size,
    this.color,
    this.strokeWidth = 3,
  });

  @override
  Widget build(BuildContext context) {
    final indicator = CircularProgressIndicator.adaptive(
      strokeWidth: strokeWidth,
      valueColor: color != null 
          ? AlwaysStoppedAnimation<Color>(color!) 
          : null,
    );

    if (size != null) {
      return SizedBox(
        width: size,
        height: size,
        child: indicator,
      );
    }

    return indicator;
  }
}
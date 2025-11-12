import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../screen/Auth/color_codee.dart';

class GopalLoader {
  static Widget newtonLoader({
    double size = 50,
    Color? color,
  }) {
    return Center(
      child: LoadingAnimationWidget.fallingDot(
        color: color ?? GopalCode.accentColor,
        size: size,
      ),
    );
  }

  // Optional: Create a full-screen loader overlay
  static Widget fullScreenLoader({Color? backgroundColor}) {
    return Container(
      color: backgroundColor ?? Colors.black.withOpacity(0.4),
      child: Center(
        child: newtonLoader(),
      ),
    );
  }
}


// GopalLoader.newtonLoader(),
// if (isLoading) GopalLoader.fullScreenLoader(),
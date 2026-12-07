import 'package:flutter/widgets.dart';

class AppResponsive {
  const AppResponsive._();

  static const designWidth = 360.0;

  static double scale(BuildContext context, double value) {
    final width = MediaQuery.sizeOf(context).width;
    return value * (width / designWidth).clamp(0.85, 1.15);
  }

  static EdgeInsets pagePadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = (width * 0.05).clamp(16.0, 24.0);
    return EdgeInsets.symmetric(horizontal: horizontal);
  }
}

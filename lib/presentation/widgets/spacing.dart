import 'package:flutter/widgets.dart';

class Spacing extends SizedBox {
  Spacing.height(double h) : super(height: h);
  Spacing.width(double w) : super(width: w);

  // Design-system spacing tokens
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;

  Spacing.xsBox() : super(height: xs);
  Spacing.smBox() : super(height: sm);
  Spacing.mdBox() : super(height: md);
  Spacing.lgBox() : super(height: lg);
  Spacing.xlBox() : super(height: xl);
}

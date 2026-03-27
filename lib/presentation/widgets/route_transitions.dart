import 'package:flutter/material.dart';

Route<T> fadeRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation.drive(Tween(begin: 0.0, end: 1.0).chain(CurveTween(curve: Curves.easeInOut))), child: child);
    },
  );
}

Route<T> slideRoute<T>(Widget page, {Offset begin = const Offset(1.0, 0.0)}) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final offset = animation.drive(Tween(begin: begin, end: Offset.zero).chain(CurveTween(curve: Curves.easeInOut)));
      final fade = animation.drive(Tween(begin: 0.0, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)));
      return SlideTransition(position: offset, child: FadeTransition(opacity: fade, child: child));
    },
  );
}

import 'package:flutter/material.dart';

enum ButtonVariant { primary, secondary }

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final EdgeInsetsGeometry? padding;

  const CustomButton({Key? key, required this.label, this.onPressed, this.variant = ButtonVariant.primary, this.padding}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final EdgeInsetsGeometry pad = padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    final Color bg = variant == ButtonVariant.primary ? theme.colorScheme.primary : theme.colorScheme.secondary;
    final ButtonStyle style = ElevatedButton.styleFrom(padding: pad, backgroundColor: bg, textStyle: theme.textTheme.labelLarge);

    return ElevatedButton(onPressed: onPressed, style: style, child: Text(label));
  }
}

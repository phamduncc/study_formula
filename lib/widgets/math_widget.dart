import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class MathWidget extends StatelessWidget {
  final String latex;
  final double? fontSize;
  final Color? color;
  final bool displayMode;

  const MathWidget({
    super.key,
    required this.latex,
    this.fontSize,
    this.color,
    this.displayMode = true,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = color ?? Theme.of(context).colorScheme.onSurface;
    final provider = context.watch<AppProvider>();
    final size = fontSize ?? provider.formulaFontSize;
    return Math.tex(
      latex,
      mathStyle: displayMode ? MathStyle.display : MathStyle.text,
      textStyle: TextStyle(fontSize: size, color: textColor),
      onErrorFallback: (err) => SelectableText(
        latex,
        style: TextStyle(
          fontSize: size,
          color: textColor,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}

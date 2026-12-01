import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class SmartIcon extends StatelessWidget {
  final dynamic icon;
  final Color? color;
  final double size;

  const SmartIcon(this.icon, {super.key, this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    if (icon is FaIconData) {
      return FaIcon(icon, color: color, size: size);
    }
    if (icon is IconData) {
      return Icon(icon, color: color, size: size);
    }
    return Icon(Icons.help_outline, color: color, size: size);
  }
}

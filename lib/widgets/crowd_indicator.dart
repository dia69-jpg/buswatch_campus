import 'package:material_ui/material_ui.dart';

/// Shows the crowd level (1 to 3) as three person icons + a label.
class CrowdIndicator extends StatelessWidget {
  final int level;

  const CrowdIndicator({super.key, required this.level});

  static String labelFor(int level) {
    switch (level) {
      case 1:
        return 'Faible';
      case 2:
        return 'Moyenne';
      case 3:
        return 'Élevée';
      default:
        return 'Inconnue';
    }
  }

  static Color colorFor(int level) {
    switch (level) {
      case 1:
        return const Color(0xFF2E7D32);
      case 2:
        return const Color(0xFFEF6C00);
      case 3:
        return const Color(0xFFC62828);
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = colorFor(level);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 3; i++)
          Icon(
            Icons.person,
            size: 15,
            color: i <= level ? color : const Color(0xFFD6D6D6),
          ),
        const SizedBox(width: 4),
        Text(
          labelFor(level),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
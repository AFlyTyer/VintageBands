import 'package:material_ui/material_ui.dart';
import '../theme/alpine_theme.dart';

class DisplayPanel extends StatelessWidget {
  final String text;

  const DisplayPanel({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AlpineTheme.panelRaised, AlpineTheme.panel],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AlpineTheme.border),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 38,
            decoration: BoxDecoration(
              color: AlpineTheme.blue,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  '13-CHANNEL AUDIO MONITORING',
                  style: TextStyle(
                    color: AlpineTheme.muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.tune_rounded,
            color: AlpineTheme.blue,
            size: 22,
          ),
        ],
      ),
    );
  }
}

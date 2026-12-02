import 'package:material_ui/material_ui.dart';
import '../theme/alpine_theme.dart';

class VuMeter extends StatelessWidget {
  final double level;
  final String label;

  const VuMeter({
    super.key,
    required this.level,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 24,
          child: Text(
            label,
            style: const TextStyle(
              color: AlpineTheme.green,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ),
        Expanded(
          child: SizedBox(
            height: 11,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final segmentCount =
                    (constraints.maxWidth / 9).floor().clamp(1, 48).toInt();
                final activeSegments =
                    (level.clamp(0.0, 1.0) * segmentCount).round();

                return Row(
                  children: List.generate(segmentCount, (index) {
                    final active = index < activeSegments;
                    final color = !active
                        ? AlpineTheme.greenDim
                        : index >= segmentCount - 3
                            ? AlpineTheme.amber
                            : AlpineTheme.green;
                    return Expanded(
                      child: Container(
                        height: 8,
                        margin: const EdgeInsets.only(right: 3),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

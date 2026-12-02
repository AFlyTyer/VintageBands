import 'package:material_ui/material_ui.dart';
import '../theme/alpine_theme.dart';

class AnalyzerBand extends StatelessWidget {
  final double level;

  const AnalyzerBand({
    super.key,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final segmentCount =
            (constraints.maxHeight / 7).floor().clamp(1, 24).toInt();
        final litSegments = (level.clamp(0.0, 1.0) * segmentCount).round();

        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: List.generate(segmentCount, (index) {
            final active = (segmentCount - index) <= litSegments;
            final color = active
                ? (index < 3 ? AlpineTheme.amber : AlpineTheme.green)
                : AlpineTheme.greenDim;

            return Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(vertical: 1),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.22),
                            blurRadius: 4,
                          ),
                        ]
                      : null,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

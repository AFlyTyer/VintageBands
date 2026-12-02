import 'package:material_ui/material_ui.dart';

import '../theme/alpine_theme.dart';

class RgbSpectrumDisplay extends StatelessWidget {
  final List<double> levels;
  final List<String> frequencies;

  const RgbSpectrumDisplay({
    super.key,
    required this.levels,
    required this.frequencies,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: AlpineTheme.panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AlpineTheme.border),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(
                Icons.auto_awesome,
                color: AlpineTheme.blue,
                size: 15,
              ),
              SizedBox(width: 7),
              Text(
                'RGB AUDIO SPECTRUM',
                style: TextStyle(
                  color: AlpineTheme.silver,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              Spacer(),
              Text(
                'COLOR',
                style: TextStyle(
                  color: AlpineTheme.muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List.generate(levels.length, (index) {
                final hue = 300 * index / (levels.length - 1);
                final color = HSLColor.fromAHSL(1, hue, 0.9, 0.56).toColor();
                final level = levels[index].clamp(0.0, 1.0).toDouble();

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1.5),
                    child: Column(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Container(
                              width: double.infinity,
                              color: color.withValues(alpha: 0.12),
                              alignment: Alignment.bottomCenter,
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: level),
                                duration: const Duration(milliseconds: 90),
                                builder: (context, animatedLevel, child) {
                                  return Align(
                                    alignment: Alignment.bottomCenter,
                                    child: FractionallySizedBox(
                                      widthFactor: 1,
                                      heightFactor: animatedLevel,
                                      child: child,
                                    ),
                                  );
                                },
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: [
                                        color.withValues(alpha: 0.45),
                                        color,
                                        Color.lerp(color, Colors.white, 0.55)!,
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: color.withValues(alpha: 0.45),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            frequencies[index],
                            style: const TextStyle(
                              color: AlpineTheme.silver,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

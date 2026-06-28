import 'package:flutter/material.dart';

class DetectionBoundingBox extends StatelessWidget {
  const DetectionBoundingBox({
    super.key,
    required this.value,
    required this.confidence,
    required this.onTap,
    required this.onLongPress,
  });

  final String value;
  final double confidence;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final showConfidence = confidence > 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final tallEnough = constraints.maxHeight >= 36;

        return GestureDetector(
          onTap: onTap,
          onLongPress: onLongPress,
          behavior: HitTestBehavior.opaque,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: colorScheme.secondary,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(4),
                    color: colorScheme.secondary.withValues(alpha: 0.08),
                  ),
                ),
              ),
              Positioned(
                top: -11,
                left: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.secondary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        value,
                        style: TextStyle(
                          color: colorScheme.onSecondary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      if (showConfidence && tallEnough) ...[
                        const SizedBox(width: 4),
                        Text(
                          '${(confidence * 100).round()}%',
                          style: TextStyle(
                            color: colorScheme.onSecondary.withValues(
                              alpha: 0.8,
                            ),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

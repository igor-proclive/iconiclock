import 'package:flutter/material.dart';
import 'package:hello_world/utils/constants.dart';

class ClockDisplay extends StatelessWidget {
  final String timeString;
  final Color clockColor;
  final bool hasActiveAlarm;
  final Color inverseBrightnessColor;
  final double brightness;
  final Function(DragUpdateDetails) onHorizontalDragUpdate;
  final double fontSize;
  final bool showBrightnessControls;

  const ClockDisplay({
    super.key,
    required this.timeString,
    required this.clockColor,
    required this.hasActiveAlarm,
    required this.inverseBrightnessColor,
    required this.brightness,
    required this.onHorizontalDragUpdate,
    this.fontSize = kLandscapeClockFontSize,
    this.showBrightnessControls = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate: onHorizontalDragUpdate,
      onPanUpdate: onHorizontalDragUpdate,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              timeString,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: clockColor,
              ),
            ),
            if (hasActiveAlarm)
              Icon(Icons.alarm_on, color: inverseBrightnessColor.withOpacity(0.7), size: 40),
            if (showBrightnessControls) ...[
              const SizedBox(height: 20),
              Text(
                'Swipe or drag horizontally to adjust brightness',
                style: TextStyle(color: inverseBrightnessColor.withOpacity(0.54)),
              ),
              Text('Brightness: $brightness',
                  style: TextStyle(color: inverseBrightnessColor)),
            ]
          ],
        ),
      ),
    );
  }
}

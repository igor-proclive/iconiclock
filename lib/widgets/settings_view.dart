import 'package:flutter/material.dart';
import 'package:hello_world/models/alarm.dart';

class SettingsView extends StatelessWidget {
  final List<Alarm> alarms;
  final bool use24h;
  final Color clockColor;
  final double brightness;
  final Color inverseBrightnessColor;
  final Function(bool) onTimeFormatChanged;
  final Function(BuildContext, [Alarm?]) onPickTime;
  final Function(Alarm, bool) onAlarmEnabledChanged;
  final VoidCallback onPickColor;

  const SettingsView({
    super.key,
    required this.alarms,
    required this.use24h,
    required this.clockColor,
    required this.brightness,
    required this.inverseBrightnessColor,
    required this.onTimeFormatChanged,
    required this.onPickTime,
    required this.onAlarmEnabledChanged,
    required this.onPickColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ...alarms.map((alarm) {
          return SwitchListTile(
            title: Text(
              () {
                final parts = alarm.time.split(':');
                final hour = int.parse(parts[0]);
                final minute = int.parse(parts[1]);
                final time = DateTime(2000, 1, 1, hour, minute);
                if (use24h) {
                  return "Alarm ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
                } else {
                  final displayHour = time.hour % 12 == 0 ? 12 : time.hour % 12;
                  final ampm = time.hour >= 12 ? 'PM' : 'AM';
                  return "Alarm ${displayHour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} $ampm";
                }
              }(),
              style: TextStyle(color: inverseBrightnessColor),
            ),
            value: alarm.isEnabled,
            onChanged: (val) => onAlarmEnabledChanged(alarm, val),
            secondary: IconButton(
              icon: Icon(Icons.edit, color: inverseBrightnessColor),
              onPressed: () => onPickTime(context, alarm),
            ),
          );
        }),
        const Divider(),
        ListTile(
          title: Text('Clock color', style: TextStyle(color: inverseBrightnessColor)),
          trailing: CircleAvatar(backgroundColor: clockColor),
          onTap: onPickColor,
        ),
        SwitchListTile(
          title: Text('Use 24-hour format', style: TextStyle(color: inverseBrightnessColor)),
          value: use24h,
          onChanged: onTimeFormatChanged,
        ),
        Text('Brightness: $brightness',
            style: TextStyle(color: inverseBrightnessColor)),
      ],
    );
  }
}

import 'package:audioplayers/audioplayers.dart';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:hello_world/models/alarm.dart';
import 'package:hello_world/services/settings_service.dart';
import 'package:hello_world/utils/constants.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'widgets/clock_display.dart';
import 'widgets/settings_view.dart';

void main() => runApp(const ClockApp());

class ClockApp extends StatelessWidget {
  const ClockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ClockScreen(),
    );
  }
}

class ClockScreen extends StatefulWidget {
  const ClockScreen({super.key});

  @override
  State<ClockScreen> createState() => _ClockScreenState();
}

class _ClockScreenState extends State<ClockScreen> {
  late Timer _timer;
  late String _timeString;

  bool _use24h = true;
  Color _clockColor = Colors.cyanAccent;
  double _brightness = 1.0;
  List<Alarm> _alarms = [];

  // manual orientation override
  bool _manualOverride = false;
  bool _isPortrait = true;

  final SettingsService _settingsService = SettingsService();

  Color get _inverseBrightnessColor =>
      Color.lerp(Colors.white, Colors.black, (_brightness - 0.3) / (1.0 - 0.3))!;

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isAlarmPlaying = false;

  @override
  void initState() {
    super.initState();
    _loadAlarms();
    _loadSettings();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
  }

  @override
  void dispose() {
    _timer.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    await _settingsService.saveSettings(
      brightness: _brightness,
      use24h: _use24h,
      clockColor: _clockColor,
    );
  }

  Future<void> _loadSettings() async {
    final settings = await _settingsService.loadSettings();
    setState(() {
      _brightness = settings['brightness'];
      _use24h = settings['use24h'];
      _clockColor = settings['clockColor'];
    });
  }

  Future<void> _saveAlarms() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final alarmsJson = jsonEncode(_alarms.map((a) => a.toJson()).toList());
      await prefs.setString(kAlarmsPrefKey, alarmsJson);
    } catch (e) {
      print("Error saving alarms: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: Could not save alarms.')),
      );
    }
  }

  Future<void> _loadAlarms() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final alarmsJson = prefs.getString(kAlarmsPrefKey);
      if (alarmsJson != null) {
        setState(() {
          _alarms = (jsonDecode(alarmsJson) as List)
              .map((e) => Alarm.fromJson(e as Map<String, dynamic>))
              .toList();
        });
      }
    } catch (e) {
      print("Error loading alarms: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: Could not load alarms.')),
      );
    }
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      if (_use24h) {
        _timeString =
            "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";
      } else {
        final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
        final ampm = now.hour >= 12 ? 'PM' : 'AM';
        _timeString =
            "${hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')} $ampm";
      }
    });

    _checkAlarms(now);
  }

  void _checkAlarms(DateTime now) async {
    if (_isAlarmPlaying) return;

    final currentHourMinute =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    for (var alarm in _alarms) {
      if (alarm.isEnabled == true && alarm.time == currentHourMinute) {
        setState(() {
          _isAlarmPlaying = true;
        });
        try {
          await _audioPlayer.play(AssetSource(kAlarmAssetPath));
        } catch (e) {
          print("Error playing alarm sound: $e");
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error: Could not play alarm sound.')),
          );
        }
        break;
      }
    }
  }

  void _stopAlarm() async {
    await _audioPlayer.stop();
    setState(() {
      _isAlarmPlaying = false;
    });
  }

  void _playTestAlarm() async {
    setState(() {
      _isAlarmPlaying = true;
    });
    try {
      await _audioPlayer.play(AssetSource(kAlarmAssetPath));
    } catch (e) {
      print("Error playing alarm sound: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: Could not play alarm sound.')),
      );
    }
  }

  void _pickColor() {
    showDialog(
      context: context,
      builder: (context) {
        Color temp = _clockColor;
        return AlertDialog(
          title: const Text('Pick clock color'),
          content: BlockPicker(
            pickerColor: _clockColor,
            onColorChanged: (color) => temp = color,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() => _clockColor = temp);
                _saveSettings();
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _handleBrightnessChange(double delta) async {
    if (Platform.isLinux) {
      setState(() {
        _brightness = (_brightness - delta / 1000).clamp(0.0, 1.0);
      });
    } else {
      final currentBrightness = await ScreenBrightness().current;
      final newBrightness = (currentBrightness - delta / 1000).clamp(0.0, 1.0);
      await ScreenBrightness().setScreenBrightness(newBrightness);
      setState(() {
        _brightness = newBrightness;
      });
    }
    _saveSettings();
  }

  @override
  Widget build(BuildContext context) {
    final actualOrientation = MediaQuery.of(context).orientation;
    final isPortrait =
        _manualOverride ? _isPortrait : actualOrientation == Orientation.portrait;

    return Listener(
      onPointerSignal: (pointerSignal) async {
        if (pointerSignal is PointerScrollEvent) {
          _handleBrightnessChange(pointerSignal.scrollDelta.dy);
        }
      },
      child: Scaffold(
        backgroundColor: Color.lerp(
            Colors.black, Colors.white, (_brightness - 0.3) / (1.0 - 0.3)),
        appBar: AppBar(
          title: Text(
            isPortrait ? 'Alarm Settings' : 'Clock Display',
          ),
          actions: [
            IconButton(
              icon: Icon(
                _manualOverride
                    ? (_isPortrait
                        ? Icons.screen_lock_landscape
                        : Icons.screen_lock_portrait)
                    : Icons.screen_rotation,
              ),
              tooltip: _manualOverride
                  ? 'Switch to ${_isPortrait ? "Landscape" : "Portrait"}'
                  : 'Auto Mode',
              onPressed: () {
                setState(() {
                  if (_manualOverride) {
                    _isPortrait = !_isPortrait;
                  } else {
                    _manualOverride = true;
                  }
                });
              },
            ),
            if (_manualOverride)
              IconButton(
                icon: const Icon(Icons.autorenew),
                tooltip: 'Return to Auto Mode',
                onPressed: () => setState(() => _manualOverride = false),
              ),
          ],
        ),
        body: isPortrait
            ? Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ClockDisplay(
                      timeString: _timeString,
                      clockColor: _clockColor,
                      hasActiveAlarm: _alarms.any((a) => a.isEnabled),
                      inverseBrightnessColor: _inverseBrightnessColor,
                      brightness: _brightness,
                      onHorizontalDragUpdate: (details) {
                        _handleBrightnessChange(details.delta.dy);
                      },
                      fontSize: kPortraitClockFontSize,
                      showBrightnessControls: false,
                    ),
                  ),
                  Expanded(
                    child: SettingsView(
                      alarms: _alarms,
                      use24h: _use24h,
                      clockColor: _clockColor,
                      brightness: _brightness,
                      inverseBrightnessColor: _inverseBrightnessColor,
                      onTimeFormatChanged: (v) {
                        setState(() => _use24h = v);
                        _saveSettings();
                      },
                      onPickTime: _pickTime,
                      onAlarmEnabledChanged: (alarm, val) {
                        setState(() => alarm.isEnabled = val);
                        _saveAlarms();
                      },
                      onPickColor: _pickColor,
                    ),
                  ),
                ],
              )
            : ClockDisplay(
                timeString: _timeString,
                clockColor: _clockColor,
                hasActiveAlarm: _alarms.any((a) => a.isEnabled),
                inverseBrightnessColor: _inverseBrightnessColor,
                brightness: _brightness,
                onHorizontalDragUpdate: (details) {
                  _handleBrightnessChange(details.delta.dy);
                },
                fontSize: kLandscapeClockFontSize,
              ),
        floatingActionButton: isPortrait
            ? (_isAlarmPlaying
                ? FloatingActionButton(
                    onPressed: _stopAlarm,
                    backgroundColor: Colors.red,
                    child: const Icon(Icons.alarm_off),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      FloatingActionButton(
                        onPressed: _playTestAlarm,
                        heroTag: 'testAlarmBtn',
                        child: const Icon(Icons.volume_up),
                      ),
                      const SizedBox(width: 16),
                      FloatingActionButton(
                        onPressed: () => _pickTime(context),
                        heroTag: 'addAlarmBtn',
                        child: const Icon(Icons.add),
                      ),
                    ],
                  ))
            : null,
      ),
    );
  }

  Future<void> _pickTime(BuildContext context,
      [Alarm? alarm]) async {
    final initialTime = TimeOfDay.now();
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      initialEntryMode: TimePickerEntryMode.dial,
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: _use24h,
          ),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      final newTime =
          '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';
      setState(() {
        if (alarm != null) {
          alarm.time = newTime;
        } else {
          _alarms.add(Alarm(time: newTime, isEnabled: true));
        }
      });
      _saveAlarms();
    }
  }
}

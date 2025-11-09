import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';

class NagpurLocationReminderScreen extends StatefulWidget {
  const NagpurLocationReminderScreen({super.key});

  @override
  State<NagpurLocationReminderScreen> createState() => _NagpurLocationReminderScreenState();
}

class _NagpurLocationReminderScreenState extends State<NagpurLocationReminderScreen> {
  Position? _currentPosition;
  final double hostelLat = 21.1458;
  final double hostelLng = 79.0882;

  double _distanceMeters = 0;
  int _notificationFrequencyMinutes = 5;
  Timer? _reminderTimer;

  @override
  void initState() {
    super.initState();
    _requestLocation();
  }

  Future<void> _requestLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.whileInUse && permission != LocationPermission.always) {
        return;
      }
    }
    Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    setState(() {
      _currentPosition = pos;
      _distanceMeters = Geolocator.distanceBetween(
        pos.latitude,
        pos.longitude,
        hostelLat,
        hostelLng,
      );
    });
  }

  Duration getEstimatedTime() {
    const walkingSpeedMps = 1.39;
    final seconds = _distanceMeters / walkingSpeedMps;
    return Duration(seconds: seconds.round());
  }

  void _startReminders() {
    final now = DateTime.now();
    final estimatedDuration = getEstimatedTime();

    final latestLeaveTime = DateTime(now.year, now.month, now.day, 20, 30); // 8:30pm
    final inTime = DateTime(now.year, now.month, now.day, 21, 0); // 9:00pm

    if (now.isBefore(latestLeaveTime)) {
      // If they are far, schedule first reminder at 8:20pm
      final leaveAlertTime = DateTime(now.year, now.month, now.day, 20, 20);
      if (estimatedDuration > Duration(minutes: 30) && now.isBefore(leaveAlertTime)) {
        _scheduleSingleReminder(leaveAlertTime, "You should start now to reach by in-time (9pm)!");
      }
    }

    // Schedule periodic reminders after 8:30pm, with user-chosen frequency
    var firstAlarmTime = latestLeaveTime;
    if (now.isAfter(firstAlarmTime)) firstAlarmTime = now.add(Duration(minutes: _notificationFrequencyMinutes));

    _reminderTimer?.cancel();
    _reminderTimer = Timer.periodic(Duration(minutes: _notificationFrequencyMinutes), (timer) {
      if (DateTime.now().isAfter(inTime)) {
        timer.cancel();
      } else {
        _showAlert("Reminder: Please start towards hostel, in-time is 9pm!");
      }
    });
  }

  void _scheduleSingleReminder(DateTime when, String message) {
    final delay = when.difference(DateTime.now());
    if (!delay.isNegative) {
      Timer(delay, () => _showAlert(message));
    }
  }

  void _showAlert(String message) {
    // Show a simple in-app alert; you can integrate flutter_local_notifications for real notifications
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _reminderTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final distanceKm = (_distanceMeters / 1000).toStringAsFixed(2);
    final durationMinutes = getEstimatedTime().inMinutes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nagpur Hostel Reminder'),
        backgroundColor: Colors.purple[200],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              _currentPosition != null
                ? "Current Location: ${_currentPosition!.latitude}, ${_currentPosition!.longitude}"
                : "Getting location...",
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Text("Distance to Hostel: $distanceKm km", style: TextStyle(fontSize: 22)),
            Text("Estimated walking time: $durationMinutes minutes", style: TextStyle(fontSize: 22)),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Alarm frequency (min): "),
                DropdownButton<int>(
                  value: _notificationFrequencyMinutes,
                  items: [5,10,15,30].map((v) => DropdownMenuItem(value: v, child: Text("$v"))).toList(),
                  onChanged: (val) {
                    setState(() {
                      _notificationFrequencyMinutes = val!;
                    });
                  }
                ),
              ],
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _startReminders,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purple[300]),
              child: const Text("Start Hostel Reminders"),
            )
          ],
        ),
      ),
    );
  }
}

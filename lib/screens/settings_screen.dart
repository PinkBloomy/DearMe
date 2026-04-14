import 'package:flutter/material.dart';
import 'package:dear_me/services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const pink = Color(0xFFC0445A);
  final NotificationService _notif = NotificationService();

  bool _notificationsEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 21, minute: 0);
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('notifications_enabled') ?? false;
    final hour = prefs.getInt('reminder_hour') ?? _reminderTime.hour;
    final minute = prefs.getInt('reminder_minute') ?? _reminderTime.minute;
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = enabled;
      _reminderTime = TimeOfDay(hour: hour, minute: minute);
      _loading = false;
    });
  }

  Future<void> _syncSettings() async {
    if (_notificationsEnabled) {
      await _notif.scheduleReminder(
        id: 0,
        title: 'DearMe Reminder',
        body: 'Time to reflect on your day ✍️',
        timeOfDay: _reminderTime,
      );
    } else {
      await _notif.cancelReminder(0);
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);

    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );

    if (picked != null && picked != _reminderTime) {
      setState(() => _reminderTime = picked);
      await _syncSettings();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            "Reminder set for ${picked.hour.toString().padLeft(2, "0")}:${picked.minute.toString().padLeft(2, "0")} daily 🔔",
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDE8ED),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: pink),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(color: pink, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  SwitchListTile.adaptive(
                    title: const Text('Daily reminder'),
                    subtitle: const Text('Receive a daily reflection reminder'),
                    value: _notificationsEnabled,
                    activeColor: pink,
                    onChanged: (v) async {
                      setState(() => _notificationsEnabled = v);
                      await _syncSettings();
                    },
                  ),
                  ListTile(
                    title: const Text('Reminder time'),
                    subtitle: Text(_reminderTime.format(context)),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit, color: pink),
                      onPressed: () => _selectTime(context),
                    ),
                    onTap: () => _selectTime(context),
                  ),
                ],
              ),
            ),
    );
  }
}

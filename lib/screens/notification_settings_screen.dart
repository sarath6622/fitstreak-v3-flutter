import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/notification_service.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  final NotificationService _notificationService = NotificationService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  bool _isLoading = true;
  
  // Settings
  bool _workoutRemindersEnabled = false;
  TimeOfDay _workoutTime = const TimeOfDay(hour: 8, minute: 0);
  
  bool _mealNotificationsEnabled = false;
  TimeOfDay _breakfastTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _lunchTime = const TimeOfDay(hour: 13, minute: 0);
  TimeOfDay _dinnerTime = const TimeOfDay(hour: 19, minute: 0);
  
  bool _waterRemindersEnabled = false;
  int _waterInterval = 2; // hours
  
  bool _restDayRemindersEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('settings')
          .doc('notifications')
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          _workoutRemindersEnabled = data['workoutRemindersEnabled'] ?? false;
          _workoutTime = _parseTime(data['workoutReminderTime']);
          
          _mealNotificationsEnabled = data['mealNotificationsEnabled'] ?? false;
          _breakfastTime = _parseTime(data['breakfastTime']);
          _lunchTime = _parseTime(data['lunchTime']);
          _dinnerTime = _parseTime(data['dinnerTime']);
          
          _waterRemindersEnabled = data['waterRemindersEnabled'] ?? false;
          _waterInterval = data['waterReminderInterval'] ?? 2;
          
          _restDayRemindersEnabled = data['restDayRemindersEnabled'] ?? false;
        });
      }
    } catch (e) {
      print('Error loading notification settings: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  TimeOfDay _parseTime(String? timeStr) {
    if (timeStr == null) return const TimeOfDay(hour: 8, minute: 0);
    final parts = timeStr.split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _saveSettings() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('settings')
          .doc('notifications')
          .set({
        'workoutRemindersEnabled': _workoutRemindersEnabled,
        'workoutReminderTime': _formatTime(_workoutTime),
        'mealNotificationsEnabled': _mealNotificationsEnabled,
        'breakfastTime': _formatTime(_breakfastTime),
        'lunchTime': _formatTime(_lunchTime),
        'dinnerTime': _formatTime(_dinnerTime),
        'waterRemindersEnabled': _waterRemindersEnabled,
        'waterReminderInterval': _waterInterval,
        'restDayRemindersEnabled': _restDayRemindersEnabled,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Schedule notifications based on settings
      await _notificationService.cancelAllNotifications();
      
      if (_workoutRemindersEnabled) {
        await _notificationService.scheduleWorkoutReminder(_workoutTime);
      }
      
      if (_mealNotificationsEnabled) {
        await _notificationService.scheduleMealNotifications(
          breakfast: _breakfastTime,
          lunch: _lunchTime,
          dinner: _dinnerTime,
        );
      }
      
      if (_waterRemindersEnabled) {
        await _notificationService.scheduleWaterReminders(_waterInterval);
      }
      
      if (_restDayRemindersEnabled) {
        await _notificationService.scheduleRestDayReminder();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification settings saved!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving settings: $e')),
        );
      }
    }
  }

  Future<void> _selectTime(BuildContext context, TimeOfDay initialTime, Function(TimeOfDay) onSelected) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (picked != null) {
      setState(() => onSelected(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Notifications')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveSettings,
            tooltip: 'Save Settings',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Workout Reminders
          _buildSectionCard(
            isDark: isDark,
            title: '💪 Workout Reminders',
            subtitle: 'Daily reminders to hit the gym',
            enabled: _workoutRemindersEnabled,
            onToggle: (value) => setState(() => _workoutRemindersEnabled = value),
            children: [
              ListTile(
                title: const Text('Reminder Time'),
                subtitle: Text(_workoutTime.format(context)),
                trailing: const Icon(Icons.access_time),
                onTap: () => _selectTime(context, _workoutTime, (time) => _workoutTime = time),
                enabled: _workoutRemindersEnabled,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Meal Notifications
          _buildSectionCard(
            isDark: isDark,
            title: '🍽️ Meal Reminders',
            subtitle: 'Track your nutrition throughout the day',
            enabled: _mealNotificationsEnabled,
            onToggle: (value) => setState(() => _mealNotificationsEnabled = value),
            children: [
              ListTile(
                title: const Text('Breakfast'),
                subtitle: Text(_breakfastTime.format(context)),
                trailing: const Icon(Icons.access_time),
                onTap: () => _selectTime(context, _breakfastTime, (time) => _breakfastTime = time),
                enabled: _mealNotificationsEnabled,
              ),
              ListTile(
                title: const Text('Lunch'),
                subtitle: Text(_lunchTime.format(context)),
                trailing: const Icon(Icons.access_time),
                onTap: () => _selectTime(context, _lunchTime, (time) => _lunchTime = time),
                enabled: _mealNotificationsEnabled,
              ),
              ListTile(
                title: const Text('Dinner'),
                subtitle: Text(_dinnerTime.format(context)),
                trailing: const Icon(Icons.access_time),
                onTap: () => _selectTime(context, _dinnerTime, (time) => _dinnerTime = time),
                enabled: _mealNotificationsEnabled,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Water Reminders
          _buildSectionCard(
            isDark: isDark,
            title: '💧 Water Reminders',
            subtitle: 'Stay hydrated throughout the day',
            enabled: _waterRemindersEnabled,
            onToggle: (value) => setState(() => _waterRemindersEnabled = value),
            children: [
              ListTile(
                title: const Text('Reminder Interval'),
                subtitle: Text('Every $_waterInterval hours (9 AM - 9 PM)'),
                trailing: DropdownButton<int>(
                  value: _waterInterval,
                  items: [1, 2, 3, 4].map((hours) {
                    return DropdownMenuItem(
                      value: hours,
                      child: Text('$hours hour${hours > 1 ? 's' : ''}'),
                    );
                  }).toList(),
                  onChanged: _waterRemindersEnabled
                      ? (value) => setState(() => _waterInterval = value!)
                      : null,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Rest Day Reminders
          _buildSectionCard(
            isDark: isDark,
            title: '😴 Rest Day Reminders',
            subtitle: 'Recovery is important too',
            enabled: _restDayRemindersEnabled,
            onToggle: (value) => setState(() => _restDayRemindersEnabled = value),
            children: const [
              ListTile(
                title: Text('Reminder Time'),
                subtitle: Text('10:00 AM on rest days'),
                enabled: false,
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Test Notification Button
          OutlinedButton.icon(
            onPressed: () async {
              await _notificationService.sendTestNotification();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Test notification sent! Check if it appears.'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            icon: const Icon(Icons.bug_report),
            label: const Text('Send Test Notification'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(16),
              side: const BorderSide(color: Color(0xFF7C3AED)),
              foregroundColor: const Color(0xFF7C3AED),
            ),
          ),

          const SizedBox(height: 16),

          // Save Button
          FilledButton.icon(
            onPressed: _saveSettings,
            icon: const Icon(Icons.save),
            label: const Text('Save Notification Settings'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.all(16),
              backgroundColor: const Color(0xFF7C3AED),
            ),
          ),

          const SizedBox(height: 16),

          // Info Card
          Card(
            color: isDark ? const Color(0xFF2C2C2C) : Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue.shade700),
                      const SizedBox(width: 8),
                      Text(
                        'About Notifications',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Notifications help you stay consistent with your fitness goals. '
                    'You can customize the times and enable/disable specific reminders.',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.grey[400] : Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required bool isDark,
    required String title,
    required String subtitle,
    required bool enabled,
    required Function(bool) onToggle,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      child: Column(
        children: [
          SwitchListTile(
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(subtitle),
            value: enabled,
            onChanged: onToggle,
            activeColor: const Color(0xFF7C3AED),
          ),
          if (enabled) ...children,
        ],
      ),
    );
  }
}

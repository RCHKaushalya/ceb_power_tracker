import 'package:flutter/material.dart';
import '../models/schedule_model.dart';

class ScheduleCard extends StatelessWidget {
  final PowerCut cut;

  const ScheduleCard({super.key, required this.cut});

  @override
  Widget build(BuildContext context) {
    Color cardColor;
    IconData icon;

    if (cut.isActive) {
      cardColor = Colors.red.shade50;
      icon = Icons.bolt;
    } else if (cut.isUpcoming) {
      cardColor = Colors.orange.shade50;
      icon = Icons.schedule;
    } else {
      cardColor = Colors.grey.shade100;
      icon = Icons.check_circle;
    }

    return Card(
      color: cardColor,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(
          icon,
          color: cut.isActive
              ? Colors.red
              : cut.isUpcoming
              ? Colors.orange
              : Colors.grey,
        ),
        title: Text(
          '${_formatTime(cut.startTime)} – ${_formatTime(cut.endTime)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Duration: ${cut.durationMinutes} minutes'),
        trailing: Chip(
          label: Text('Group ${cut.group}'),
          backgroundColor: Colors.blue.shade50,
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

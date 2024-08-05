import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';

class DetailEventScreen extends StatelessWidget {
  final String eventName;
  final DateTime eventDateTime;
  final String eventContent;

  const DetailEventScreen({
    super.key,
    required this.eventName,
    required this.eventDateTime,
    required this.eventContent,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết sự kiện'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tên sự kiện: $eventName',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Thời gian: ${DateFormat('dd/MM/yyyy hh:mm a').format(eventDateTime)}',
              style: const TextStyle(
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Nội dung: $eventContent',
              style: const TextStyle(
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
      backgroundColor: const Color.fromARGB(255, 230, 244, 230),
    );
  }
}

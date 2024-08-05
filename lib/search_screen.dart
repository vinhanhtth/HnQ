import 'detail_event_screen.dart';
import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Event> _searchResults = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tìm kiếm',
          style: TextStyle(
            color: Colors.purple,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: <Widget>[
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Nhập tên hoặc nội dung lịch làm việc',
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                _searchEvents();
              },
              child: const Text('Tìm kiếm'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  Event event = _searchResults[index];
                  return ListTile(
                    title: Text(event.eventName),
                    subtitle: Text(
                      'Thời gian: ${DateFormat('dd/MM/yyyy hh:mm a').format(DateTime(event.eventDate.year, event.eventDate.month, event.eventDate.day, event.eventTime.hour, event.eventTime.minute))}',
                    ),
                    contentPadding: const EdgeInsets.all(8),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailEventScreen(
                            eventName: event.eventName,
                            eventDateTime: event.eventDate,
                            eventContent: event.eventContent,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _searchEvents() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      List<String>? eventList = prefs.getStringList('events');

      if (eventList != null) {
        List<Event> allEvents = eventList.map((eventJson) {
          Map<String, dynamic> eventMap = jsonDecode(eventJson);
          return Event(
            eventName: eventMap['eventName'],
            eventContent: eventMap['eventContent'],
            eventDate: DateTime.parse(eventMap['eventDate']),
            eventTime: TimeOfDay(
              hour: int.parse(eventMap['eventTime']
                  .split(':')[0]
                  .trim()
                  .replaceAll(RegExp('[^0-9]'), '')),
              minute: int.parse(eventMap['eventTime']
                  .split(':')[1]
                  .trim()
                  .replaceAll(RegExp('[^0-9]'), '')),
            ),
          );
        }).toList();

        String query = _searchController.text.toLowerCase();
        _searchResults = allEvents
            .where((event) =>
                event.eventName.toLowerCase().contains(query) ||
                event.eventContent.toLowerCase().contains(query))
            .toList();

        setState(() {});
      }
    } catch (e) {
      print('Lỗi khi tìm kiếm sự kiện: $e');
    }
  }
}

class Event {
  final String eventName;
  final String eventContent;
  final DateTime eventDate;
  final TimeOfDay eventTime;

  Event({
    required this.eventName,
    required this.eventContent,
    required this.eventDate,
    required this.eventTime,
  });
}

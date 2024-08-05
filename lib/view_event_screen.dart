import 'dart:convert';
import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'detail_event_screen.dart';

class ViewEventScreen extends StatefulWidget {
  const ViewEventScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _ViewEventScreenState createState() => _ViewEventScreenState();
}

class _ViewEventScreenState extends State<ViewEventScreen> {
  final CalendarController _calendarController = CalendarController();

  late List<Event> _events;
  // Hàm navigateToDetailEventScreen truyền dữ liệu sang DetailEventScreen
  void navigateToDetailEventScreen(Appointment tappedAppointment) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailEventScreen(
          eventName: tappedAppointment.subject,
          eventDateTime: tappedAppointment.startTime,
          eventContent: tappedAppointment.notes ?? '',
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _events = []; // Khởi tạo _events trước khi sử dụng
    _loadEvents();
  }

//Load sự kiện từ SharedPrefeences
  Future<void> _loadEvents() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      List<String>? eventList = prefs.getStringList('events');

      if (eventList != null) {
        _events = eventList.map((eventJson) {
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

        if (_events.isNotEmpty) {
          _calendarController.selectedDate = _events[0].eventDate;
        }

        setState(() {});
      }
    } catch (e) {
      print('Lỗi khi tải sự kiện: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Lịch làm việc',
          style: TextStyle(
            color: Colors.purple,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () {
              _calendarController.view = CalendarView.week;
            },
            tooltip: 'Xem lịch theo tuần',
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () {
              _calendarController.view = CalendarView.month;
            },
            tooltip: 'Xem lịch theo tháng',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 223, 233, 240),
              Color.fromARGB(255, 185, 234, 187),
            ],
          ),
          borderRadius: BorderRadius.circular(0.0),
        ),
        // ignore: unnecessary_null_comparison
        child: _events != null
            ? SfCalendar(
                view: CalendarView.month,
                showNavigationArrow: true,
                controller: _calendarController,
                dataSource: _getCalendarDataSource(),
                //Chế độ hiển thị tiêu đề sự kiện trong giao diện lịch tháng
                monthViewSettings: const MonthViewSettings(
                  numberOfWeeksInView: 5,
                  showAgenda: true,
                  agendaStyle: AgendaStyle(
                    backgroundColor: Color(0xff066cccc),
                    appointmentTextStyle: TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: Color(0xff0ffcc00)),
                    dateTextStyle: TextStyle(
                        fontStyle: FontStyle.italic,
                        fontSize: 12,
                        fontWeight: FontWeight.w300,
                        color: Colors.black),
                    dayTextStyle: TextStyle(
                        fontStyle: FontStyle.normal,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.black),
                  ),
                  appointmentDisplayMode:
                      MonthAppointmentDisplayMode.appointment,
                ),
                // ignore: avoid_types_as_parameter_names, non_constant_identifier_names
                onTap: (AgendaStyle) {
                  if (AgendaStyle.appointments != null &&
                      AgendaStyle.appointments!.isNotEmpty) {
                    navigateToDetailEventScreen(AgendaStyle.appointments![0]);
                  }
                },
              )
            : const Center(
                child: CircularProgressIndicator(),
              ),
      ),
    );
  }

  _DataSource _getCalendarDataSource() {
    List<Appointment> appointments = [];

    for (var event in _events) {
      appointments.add(Appointment(
        startTime: DateTime(
          event.eventDate.year,
          event.eventDate.month,
          event.eventDate.day,
          event.eventTime.hour,
          event.eventTime.minute,
        ),
        endTime: DateTime(
          event.eventDate.year,
          event.eventDate.month,
          event.eventDate.day,
          event.eventTime.hour,
          event.eventTime.minute,
        ).add(const Duration(hours: 1)),
        subject: event.eventName,
        color: const Color.fromARGB(255, 38, 71, 239),
        notes: event.eventContent,
      ));
    }
    print(_events.toString());
    return _DataSource(appointments);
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

class _DataSource extends CalendarDataSource {
  _DataSource(List<Appointment> appointments) {
    this.appointments = appointments;
  }
}

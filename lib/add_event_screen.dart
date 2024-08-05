import 'dart:convert';
import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart'; // Thêm thư viện để sử dụng DateFormat
import 'package:shared_preferences/shared_preferences.dart';

class AddEventScreen extends StatefulWidget {
  const AddEventScreen({super.key});

  @override
  _AddEventScreenState createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final TextEditingController _eventNameController = TextEditingController();
  final TextEditingController _eventContentController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _saveEvent() async {
    // ignore: unnecessary_null_comparison
    if (_selectedDate == null || _selectedTime == null) {
      return;
    }

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      List<String>? eventList = prefs.getStringList('events') ?? [];

      Map<String, dynamic> newEvent = {
        'eventName': _eventNameController.text,
        'eventContent': _eventContentController.text,
        'eventDate': _selectedDate.toIso8601String(),
        'eventTime': _selectedTime.format(context),
      };

      String newEventJson = jsonEncode(newEvent);
      eventList.add(newEventJson);

      await prefs.setStringList('events', eventList);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lưu sự kiện thành công!'),
          duration: Duration(seconds: 2),
        ),
      );
      //Giá trị mặc định khi người dùng chưa nhập thông tin
      _eventNameController.text = '';
      _eventContentController.text = '';
      _selectedDate = DateTime.now();
      _selectedTime = TimeOfDay.now();

      setState(() {});
    } catch (e) {
      print('Lỗi khi lưu sự kiện: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Thêm sự kiện',
          style: TextStyle(
            color: Colors.purple,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _eventNameController,
                decoration: const InputDecoration(labelText: 'Tên Sự Kiện'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: () => _selectDate(context),
                    child: const Text('Chọn Ngày'),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Ngày: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: () => _selectTime(context),
                    child: const Text('Chọn Giờ'),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Giờ: ${_selectedTime.format(context)}',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _eventContentController,
                maxLines: 5,
                decoration: const InputDecoration(labelText: 'Nội Dung:'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  _saveEvent();
                  setState(() {});
                },
                child: const Text('Lưu'),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: const Color.fromARGB(255, 230, 244, 230),
    );
  }
}

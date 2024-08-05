import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
//import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'add_event_screen.dart';
import 'search_screen.dart';
import 'view_event_screen.dart';

//void main() => runApp(MyApp());
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedPreferences.getInstance();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  _MyHomePageState createState() => _MyHomePageState();
}

//Khởi tạo home
class _MyHomePageState extends State<MyHomePage> {
  int _selectedIndex = 1; //Đặt giao diện mặc định là Widget 1 trong list
  static final List<Widget> _widgetOptions = <Widget>[
    const AddEventScreen(),
    const ViewEventScreen(),
    const SearchScreen(),
  ];

//Bắt sự kiện tap để chuyển Widget
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

// Màn hình home
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Tuỳ chỉnh thanh tiêu đề
        centerTitle: true,
        backgroundColor: Colors.blue,
        //Tuỳ chỉnh tiêu đề
        title: const Text(
          'HnQ Calendar',
          style: TextStyle(
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: _widgetOptions[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.add),
            label: 'Thêm Sự Kiện',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.event),
            label: 'Xem Lịch',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Tìm Kiếm',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'book_appointment_page.dart';
import 'my_appointments_page.dart';
import 'profile_page.dart';

class UserHomePage extends StatefulWidget {
  @override
  _UserHomePageState createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    HomeScreen(),
    BookAppointmentPage(),
    MyAppointmentsPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: AppBar(
        title: Text("User Dashboard"),
        backgroundColor: Colors.blue, // ✅ สีพื้นหลัง AppBar
        foregroundColor: Colors.black, // ✅ สีข้อความและไอคอน
        elevation: 0, // ✅ ไม่ให้มีเงา
      ),

      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: Colors.grey, // ✅ สีของ tab ที่ถูกเลือก
        unselectedItemColor: Colors.grey, // ✅ สีของ tab ที่ไม่ได้เลือก
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: "Book",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: "Appointments",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////////////
// ✅ เพิ่ม HomeScreen ไว้ในไฟล์นี้เลย
class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Welcome, User!",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}

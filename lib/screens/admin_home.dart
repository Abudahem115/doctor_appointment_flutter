import 'package:flutter/material.dart';
import 'admin_dashboard.dart';
import 'manage_users.dart';
import 'manage_appointments.dart';
import 'manage_doctors.dart';
import 'admin_profile.dart';
import '../widgets/custom_bottom_nav.dart';
import 'package:doctor_appointment/login_register_page.dart';  // Import Login Page

class AdminHomePage extends StatefulWidget {
  @override
  _AdminHomePageState createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int _selectedIndex = 0;

  // List of pages for bottom navigation
  final List<Widget> _pages = [
    AdminDashboard(), // Dashboard
    ManageUsersPage(), // Manage Users
    ManageAppointmentsPage(), // Manage Appointments
    ManageDoctorsPage(), // Manage Doctors
    AdminProfilePage(), // Admin Profile
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // ✅ Navigate to Login page when back is pressed
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LoginRegisterPage()),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor:  Colors.blue.shade100,
        appBar: AppBar(
          title: Text("Admin Panel"),
          backgroundColor: Colors.blue,
          leading: IconButton(
            icon: Icon(Icons.close), // ✅ Changed Back Arrow to 'X' Icon
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginRegisterPage()), // ✅ Navigate to Login
              );
            },
          ),
        ),
        body: _pages[_selectedIndex],
        bottomNavigationBar: CustomBottomNav(
          selectedIndex: _selectedIndex,
          onItemTapped: _onItemTapped,
        ),
      ),
    );
  }
}

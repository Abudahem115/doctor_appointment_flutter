import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MyAppointmentsPage extends StatefulWidget {
  @override
  _MyAppointmentsPageState createState() => _MyAppointmentsPageState();
}

class _MyAppointmentsPageState extends State<MyAppointmentsPage> {
  List<dynamic> appointments = [];
  bool isLoading = true;

  Future<void> fetchAppointments() async {
    final url = Uri.parse('http://localhost/php-doctor-appointment/get_appointments.php');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(() {
          appointments = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        throw Exception("Failed to load");
      }
    } catch (e) {
      print("Error fetching appointments: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchAppointments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
            appBar: AppBar(
        title: Text("My Appointments"),
        backgroundColor: Colors.blue.shade50, // ✅ สีพื้นหลัง AppBar
        foregroundColor: Colors.black, // ✅ สีข้อความและไอคอน
        elevation: 0, // ✅ ไม่ให้มีเงา
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : appointments.isEmpty
              ? Center(child: Text("No appointments yet"))
              : ListView.builder(
                  itemCount: appointments.length,
                  itemBuilder: (context, index) {
                    final item = appointments[index];
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        title: Text("Dr. ${item['doctor_name']}"),
                        subtitle: Text("Date: ${item['appointment_date']} at ${item['appointment_time']}"),
                        leading: Icon(Icons.calendar_today),
                      ),
                    );
                  },
                ),
    );
  }
}

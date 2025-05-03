import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/doctor.dart';
import 'user_home.dart';

class SelectDatePage extends StatefulWidget {
  final Doctor doctor;

  SelectDatePage({required this.doctor});

  @override
  _SelectDatePageState createState() => _SelectDatePageState();
}

class _SelectDatePageState extends State<SelectDatePage> {
  DateTime? _selectedDate;
  String? _selectedTime;
  final List<String> _timeSlots = [
    '09:00 AM',
    '10:00 AM',
    '11:00 AM',
    '01:00 PM',
    '02:00 PM',
    '03:00 PM',
    '04:00 PM',
  ];

  // 🔄 เปลี่ยนตรงนี้ให้เป็น IP จริงหรือ localhost ตาม Emulator ที่ใช้
  final String apiUrl = "http://localhost/php-doctor-appointment/insert_booking.php";

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 1),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _submitBooking() async {
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "doctor_id": widget.doctor.id,
          "doctor_name": widget.doctor.name,
          "appointment_date": _selectedDate!.toIso8601String().split("T")[0],
          "appointment_time": _selectedTime,
          "user_id": 1 // สมมุติว่าเป็น user id = 1 (แก้ตามระบบ login จริง)
        }),
      );

      final result = jsonDecode(response.body);

      if (result["status"] == "success") {
        _showConfirmationDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Booking failed: ${result["message"]}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  void _confirmBooking() {
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please select both date and time")),
      );
      return;
    }

    _submitBooking();
  }

  void _showConfirmationDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Booking Confirmed"),
        content: Text(
          "You booked an appointment with ${widget.doctor.name} on "
          "${_selectedDate!.toLocal().toString().split(' ')[0]} at $_selectedTime.",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => UserHomePage()),
                (route) => false,
              );
            },
            child: Text("OK"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Select Date & Time"),
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Booking with: ${widget.doctor.name}",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),

            Text("Select Date", style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _pickDate,
              icon: Icon(Icons.calendar_today),
              label: Text(
                _selectedDate == null
                    ? "Choose Date"
                    : _selectedDate!.toLocal().toString().split(' ')[0],
              ),
            ),

            SizedBox(height: 20),

            Text("Select Time", style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            DropdownButton<String>(
              isExpanded: true,
              hint: Text("Choose Time"),
              value: _selectedTime,
              items: _timeSlots.map((time) {
                return DropdownMenuItem(
                  value: time,
                  child: Text(time),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedTime = value;
                });
              },
            ),

            Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _confirmBooking,
                child: Text("Confirm Booking"),
              ),
            )
          ],
        ),
      ),
    );
  }
}

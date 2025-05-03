import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddDoctorScreen extends StatefulWidget {
  final int? doctorId;

  AddDoctorScreen({this.doctorId});

  @override
  _AddDoctorScreenState createState() => _AddDoctorScreenState();
}

class _AddDoctorScreenState extends State<AddDoctorScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _specializationController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _profilePictureController = TextEditingController();

  Future<void> _addDoctor() async {
    final String name = _nameController.text;
    final String email = _emailController.text;
    final String specialization = _specializationController.text;
    final String phone = _phoneController.text;
    final String profilePicture = _profilePictureController.text;

    if (name.isEmpty || email.isEmpty || specialization.isEmpty || phone.isEmpty || profilePicture.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all fields")),
      );
      return;
    }

    final response = await http.post(
      Uri.parse("http://localhost/php-doctor-appointment/manage_doctors.php"),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "name": name,
        "email": email,
        "specialization": specialization,
        "phone": phone,
        "profile_picture": profilePicture,
      }),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Doctor added successfully!")),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${response.body}")),
      );
    }
  }

  Widget _buildTextField(String label, TextEditingController controller, TextInputType type, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blueAccent),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.grey[100],
        ),
        keyboardType: type,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Doctor"),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: NetworkImage(_profilePictureController.text.isEmpty
                        ? 'https://via.placeholder.com/150'
                        : _profilePictureController.text),
                  ),
                ),
                const SizedBox(height: 20),
                _buildTextField("Profile Picture URL", _profilePictureController, TextInputType.url, Icons.image),
                _buildTextField("Name", _nameController, TextInputType.text, Icons.person),
                _buildTextField("Email", _emailController, TextInputType.emailAddress, Icons.email),
                _buildTextField("Specialization", _specializationController, TextInputType.text, Icons.work),
                _buildTextField("Phone", _phoneController, TextInputType.phone, Icons.phone),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _addDoctor,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    backgroundColor: Colors.blueAccent,
                  ),
                  child: const Text(
                    "Add Doctor",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../models/doctor.dart';
import '../services/doctor_service.dart';

class EditDoctorScreen extends StatefulWidget {
  final Doctor doctor;
  const EditDoctorScreen({Key? key, required this.doctor}) : super(key: key);

  @override
  _EditDoctorScreenState createState() => _EditDoctorScreenState();
}

class _EditDoctorScreenState extends State<EditDoctorScreen> {
  final _formKey = GlobalKey<FormState>();
  final DoctorService _doctorService = DoctorService();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _specializationController;
  late final TextEditingController _phoneController;
  late final TextEditingController _profilePictureController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.doctor.name);
    _emailController = TextEditingController(text: widget.doctor.email);
    _specializationController = TextEditingController(text: widget.doctor.specialization);
    _phoneController = TextEditingController(text: widget.doctor.phone);
    _profilePictureController = TextEditingController(text: widget.doctor.profilePicture);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _specializationController.dispose();
    _phoneController.dispose();
    _profilePictureController.dispose();
    super.dispose();
  }

  void _updateDoctor() async {
    if (_formKey.currentState!.validate()) {
      final updatedDoctor = Doctor(
        id: widget.doctor.id,
        name: _nameController.text,
        email: _emailController.text,
        specialization: _specializationController.text,
        phone: _phoneController.text,
        profilePicture: _profilePictureController.text,
      );

      bool success = await _doctorService.updateDoctor(updatedDoctor);
      if (success) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to update doctor")),
        );
      }
    }
  }

  Widget _buildTextField(String label, TextEditingController controller, TextInputType type, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blueAccent),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.grey[100],
        ),
        keyboardType: type,
        validator: (value) => value!.isEmpty ? 'Enter $label' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Doctor"),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 50,
                      backgroundImage: NetworkImage(widget.doctor.profilePicture),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildTextField("Name", _nameController, TextInputType.text, Icons.person),
                  _buildTextField("Email", _emailController, TextInputType.emailAddress, Icons.email),
                  _buildTextField("Specialization", _specializationController, TextInputType.text, Icons.work),
                  _buildTextField("Phone", _phoneController, TextInputType.phone, Icons.phone),
                  _buildTextField("Profile Picture URL", _profilePictureController, TextInputType.url, Icons.image),
                  const SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: _updateDoctor,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        backgroundColor: Colors.blueAccent,
                      ),
                      child: const Text(
                        "Update Doctor",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
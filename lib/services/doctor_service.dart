import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/doctor.dart';

class DoctorService {
  static const String baseUrl = 'http://localhost/php-doctor-appointment/manage_doctors.php';

  /// ✅ Fetch all doctors from the API
  Future<List<Doctor>> fetchDoctors() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["status"] == "success") {
        return (data["doctors"] as List).map((json) => Doctor.fromJson(json)).toList();
      } else {
        throw Exception("Failed to load doctors: ${data["message"]}");
      }
    } else {
      throw Exception("Failed to connect to server");
    }
  }

  /// ✅ Add a new doctor
  Future<bool> addDoctor(Doctor doctor) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": doctor.name,
        "email": doctor.email,
        "specialization": doctor.specialization,
        "phone": doctor.phone,
        "profile_picture": doctor.profilePicture,
      }),
    );

    final Map<String, dynamic> data = json.decode(response.body);
    return data["status"] == "success";
  }

  /// ✅ Update an existing doctor
  Future<bool> updateDoctor(Doctor doctor) async {
    final response = await http.put(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "id": doctor.id,
        "name": doctor.name,
        "email": doctor.email,
        "specialization": doctor.specialization,
        "phone": doctor.phone,
        "profile_picture": doctor.profilePicture,
      }),
    );

    final Map<String, dynamic> data = json.decode(response.body);
    return data["status"] == "success";
  }

  /// ✅ Delete a doctor by ID
  Future<bool> deleteDoctor(int id) async {
    final response = await http.delete(
      Uri.parse("$baseUrl?id=$id"),
    );

    final Map<String, dynamic> data = json.decode(response.body);
    return data["status"] == "success";
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final String baseUrl = "http://localhost/php-doctor-appointment/"; // Update with your actual server IP

  /// **🔹 User Registration**
  Future<Map<String, dynamic>> registerUser(
      String name, String email, String password, String role) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/register.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name.trim(),
          "email": email.trim(),
          "password": password.trim(),
          "role": role.trim()
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {"status": "error", "message": "Server error: ${response.statusCode}"};
      }
    } catch (e) {
      return {"status": "error", "message": "Request failed: $e"};
    }
  }

  /// **🔹 User Login & Save Session**
  Future<Map<String, dynamic>> loginUser(String email, String password) async {
  try {
    final response = await http.post(
      Uri.parse("http://localhost/php-doctor-appointment/login.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email.trim(), "password": password.trim()}),
    );

    print("🔹 Login Response: ${response.body}"); // Debugging log

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data["status"] == "success") {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setInt("user_id", data["user"]["id"]);
        prefs.setString("user_email", data["user"]["email"]);
        prefs.setString("user_role", data["user"]["role"]);
      }
      return data;
    } else {
      return {"status": "error", "message": "Server error"};
    }
  } catch (e) {
    return {"status": "error", "message": "Request failed: $e"};
  }
}


  /// **🔹 Fetch User Profile**
Future<Map<String, dynamic>> getUserProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? userId = prefs.getInt("user_id");

    if (userId == null) {
      return {"status": "error", "message": "User not logged in"};
    }

    try {
      final response = await http.get(Uri.parse("$baseUrl/get_profile.php?user_id=$userId"));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {"status": "error", "message": "Server error"};
      }
    } catch (e) {
      return {"status": "error", "message": "Request failed: $e"};
    }
  }

  /// **🔹 Update Profile**
  Future<Map<String, dynamic>> updateUserProfile(String name, String email, String profilePicture) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/update_user.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name.trim(),
          "email": email.trim(),
          "profile_picture": profilePicture.trim()
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {"status": "error", "message": "Server error"};
      }
    } catch (e) {
      return {"status": "error", "message": "Request failed: $e"};
    }
  }

  /// **🔹 Forgot Password**
  Future<Map<String, dynamic>> resetPassword(String email) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/forgot_password.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email.trim()}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {"status": "error", "message": "Server error"};
      }
    } catch (e) {
      return {"status": "error", "message": "Request failed: $e"};
    }
  }

  /// **🔹 Logout (Clear Session)**
  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}

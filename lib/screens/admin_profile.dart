import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'admin_home.dart';
import 'package:doctor_appointment/login_register_page.dart';

class AdminProfilePage extends StatefulWidget {
  @override
  _AdminProfilePageState createState() => _AdminProfilePageState();
}

class _AdminProfilePageState extends State<AdminProfilePage> {
  bool isLoading = true;

  // **State Variables for Admin Info**
  String _name = "Admin";
  String _email = "admin@example.com";
  String _role = "Administrator";
  String _profileImage = ""; // Store profile image URL

  @override
  void initState() {
    super.initState();
    _loadAdminInfo(); // ✅ Load from SharedPreferences
  }

  /// **Load Admin Info from SharedPreferences**
  Future<void> _loadAdminInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('admin_name') ?? "Abudahem";
      _email = prefs.getString('admin_email') ?? "admin@example.com";
      _role = prefs.getString('admin_role') ?? "Administrator";
      _profileImage = prefs.getString('admin_profile_image') ?? "https://cdn-icons-png.flaticon.com/512/9703/9703596.png"; // Default Image
      isLoading = false;
    });
  }

  /// **Logout User**
  void logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // ✅ Clear session

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginRegisterPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: AppBar(
        title: const Text("Admin Profile"),
        backgroundColor: Colors.blue.shade50,
        centerTitle: true,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8), // Padding for better appearance
            child: const Icon(
              Icons.arrow_back, // Back arrow icon
              size: 24,
              color: Colors.black, // Adjust icon color if needed
            ),
          ),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => AdminHomePage()),
            );
          },
        ),

      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator()) // ✅ Loading Indicator
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2)
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ✅ Profile Picture using `Image.network()`
                    ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      child: Image.network(
                        _profileImage,
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.blue.shade100,
                          child: Icon(Icons.person, size: 50, color: Colors.blue.shade700),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // ✅ Display Admin Info
                    profileDetail(Icons.person, "Name", _name),
                    profileDetail(Icons.email, "Email", _email),
                    profileDetail(Icons.lock, "Role", _role),

                    const SizedBox(height: 25),

                    // ✅ Logout Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: logout,
                        icon: const Icon(Icons.logout),
                        label: const Text("Logout"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          elevation: 5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  /// **Profile Detail Display**
  Widget profileDetail(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[600])),
                const SizedBox(height: 3),
                Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

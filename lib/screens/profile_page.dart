import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'user_home.dart';
import 'package:doctor_appointment/login_register_page.dart';

class ProfilePage  extends StatefulWidget {
  @override
  _ProfilePageState  createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage > {
  bool isLoading = true;

  // ✅ State ตัวแปรสำหรับข้อมูลผู้ใช้
  String _name = "User";
  String _email = "user@example.com";
  String _phone = "";
  String _profileImage = ""; // สำหรับเก็บ URL รูปโปรไฟล์

  @override
  void initState() {
    super.initState();
    _loadUserInfo(); // โหลดข้อมูลจาก SharedPreferences
  }

  /// ✅ โหลดข้อมูลผู้ใช้
  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('user_name') ?? "User";
      _email = prefs.getString('user_email') ?? "user@example.com";
      _phone = prefs.getString('user_phone') ?? "0954086806";
      _profileImage = prefs.getString('user_profile_image') ?? "https://cdn-icons-png.flaticon.com/512/219/219983.png";
      isLoading = false;
    });
  }

  /// ✅ ออกจากระบบ
  void logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // ล้าง session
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
        title: const Text("My Profile"),
        backgroundColor: Colors.blue.shade50,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => UserHomePage()),
            );
          },
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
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
                    profileDetail(Icons.person, "Name", _name),
                    profileDetail(Icons.email, "Email", _email),
                    profileDetail(Icons.phone, "Phone", _phone),

                    const SizedBox(height: 25),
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

  /// ✅ แสดงข้อมูลโปรไฟล์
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

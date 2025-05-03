import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'admin_home.dart'; // Import Admin Dashboard

class ManageUsersPage extends StatefulWidget {
  @override
  _ManageUsersPageState createState() => _ManageUsersPageState();
}

class _ManageUsersPageState extends State<ManageUsersPage> {
  List<Map<String, dynamic>> users = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getUsers(); // Fetch users from MySQL API
  }

  // Fetch Users from MySQL API
  Future<void> getUsers() async {
    setState(() {
      isLoading = true; // Show loader before fetching
    });

    try {
      final response = await http.get(
        Uri.parse("http://localhost/php-doctor-appointment/get_users.php"),
      );

      if (response.statusCode == 200) {
        setState(() {
          users = List<Map<String, dynamic>>.from(json.decode(response.body)["users"]);
        });
      } else {
        throw Exception("Failed to load users");
      }
    } catch (e) {
      print("Error fetching users: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to fetch users")),
      );
    } finally {
      setState(() {
        isLoading = false; // Hide loader after fetching
      });
    }
  }

  // Delete User from MySQL API and Refresh
  Future<void> deleteUser(int userId) async {
    try {
      final response = await http.post(
        Uri.parse("http://localhost/php-doctor-appointment/delete_user.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id": userId}),
      );

      final data = json.decode(response.body);
      if (data["status"] == "success") {
        getUsers(); // ✅ Refresh Users List after Deletion
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("User deleted successfully!")),
        );
      } else {
        throw Exception("Failed to delete user");
      }
    } catch (e) {
      print("Error deleting user: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to delete user")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => AdminHomePage()),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.blue.shade50,
        appBar: AppBar(
          backgroundColor: Colors.blue.shade50,
          title: Text("Manage Users"),
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => AdminHomePage()),
              );
            },
          ),
        ),
        body: isLoading
            ? Center(child: CircularProgressIndicator()) // Show loader while fetching users
            : users.isEmpty
                ? Center(child: Text("No users found"))
                : ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      return Card(
                        elevation: 2,
                        margin: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                        child: ListTile(
                          leading: Icon(Icons.person, color: Colors.blue),
                          title: Text(users[index]["name"]),
                          subtitle: Text(users[index]["email"]),
                          trailing: IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              int userId = int.tryParse(users[index]["id"].toString()) ?? 0;
                              if (userId > 0) {
                                deleteUser(userId); // ✅ Delete and refresh
                              } else {
                                print("Invalid user ID");
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}

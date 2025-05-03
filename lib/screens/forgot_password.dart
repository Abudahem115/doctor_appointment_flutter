import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class ForgotPasswordPage extends StatefulWidget {
  @override
  _ForgotPasswordPageState createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final AuthService authService = AuthService();
  final TextEditingController emailController = TextEditingController();

  void handleForgotPassword() async {
    final response = await authService.resetPassword(emailController.text);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response["message"])),
    );

    if (response["status"] == "success") {
      // Navigate back to login screen after success
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue, // Set background color to blue
      appBar: AppBar(
        title: Text('Forgot Password', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 40),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  spreadRadius: 5,
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.all(30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Title Text
                  Text(
                    "Enter your email to reset your password",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 30),

                  // Email TextField
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: "Your Email Address",
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: Colors.blueAccent),
                      ),
                      prefixIcon: Icon(Icons.email_outlined, color: Colors.blueAccent),
                      contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 15),
                    ),
                  ),
                  SizedBox(height: 20),

                  // Reset Password Button
                  ElevatedButton(
                    onPressed: handleForgotPassword,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,  // Background color of the button
                      foregroundColor: Colors.white, // Text color of the button
                      padding: EdgeInsets.symmetric(vertical: 15), // Default padding
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ).copyWith(
                      elevation: MaterialStateProperty.all(10), // Optional: Add elevation for a 3D effect
                      padding: MaterialStateProperty.resolveWith<EdgeInsetsGeometry>(
                        (states) {
                          if (states.contains(MaterialState.pressed)) {
                            return EdgeInsets.symmetric(vertical: 25, horizontal: 60); // Increase size when pressed
                          }
                          return EdgeInsets.symmetric(vertical: 15, horizontal: 50); // Default padding
                        },
                      ),
                    ),
                    child: Text(
                      "Reset Password",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),


                  SizedBox(height: 20),

                  // Back to Login Button (optional)
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context); // Go back to login screen
                    },
                    child: Text(
                      "Back to Login",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.blueAccent,
                        fontWeight: FontWeight.bold,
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

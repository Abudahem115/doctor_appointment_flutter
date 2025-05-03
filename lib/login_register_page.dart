import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/auth_service.dart';
import 'screens/admin_home.dart';
import 'screens/user_home.dart';
import 'screens/forgot_password.dart';

class LoginRegisterPage extends StatefulWidget {
  @override
  _LoginRegisterPageState createState() => _LoginRegisterPageState();
}

class _LoginRegisterPageState extends State<LoginRegisterPage> {
  bool isLogin = true;
  bool rememberMe = false;
  String selectedRole = "user"; // Default role

  final AuthService authService = AuthService();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadRememberMe();
  }

  /// **Load Saved Credentials**
  Future<void> loadRememberMe() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      rememberMe = prefs.getBool("rememberMe") ?? false;
      if (rememberMe) {
        emailController.text = prefs.getString("email") ?? "";
        passwordController.text = prefs.getString("password") ?? "";
      }
    });
  }

  /// **Save Login Details**
  Future<void> saveRememberMe() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (rememberMe) {
      await prefs.setBool("rememberMe", true);
      await prefs.setString("email", emailController.text);
      await prefs.setString("password", passwordController.text);
    } else {
      await prefs.setBool("rememberMe", false);
      await prefs.remove("email");
      await prefs.remove("password");
    }
  }

  /// **Handle Login**
  void handleLogin() async {
    final response = await authService.loginUser(emailController.text, passwordController.text);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response["message"])));

    if (response["status"] == "success") {
      await saveRememberMe();

      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString("admin_id", response["user"]["id"].toString());
      await prefs.setString("admin_email", response["user"]["email"]);
      await prefs.setString("admin_role", response["user"]["role"]);

      if (response["user"]["role"] == "admin") {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => AdminHomePage()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => UserHomePage()));
      }
    }
  }

  /// **Handle Register**
  void handleRegister() async {
    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Passwords do not match")));
      return;
    }

    final response = await authService.registerUser(
      nameController.text, emailController.text, passwordController.text, selectedRole
    );

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response["message"])));

    if (response["status"] == "success") {
      setState(() {
        isLogin = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue, 
      body: Center(
        child: Container(
          padding: EdgeInsets.all(25),
          width: MediaQuery.of(context).size.width * 0.85,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => setState(() => isLogin = true),
                    child: Text("Sign In", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isLogin ? Colors.black : Colors.grey)),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => isLogin = false),
                    child: Text("Register", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: !isLogin ? Colors.black : Colors.grey)),
                  ),
                ],
              ),
              SizedBox(height: 20),
              CircleAvatar(radius: 40, backgroundColor: Colors.grey[200], child: Icon(Icons.person, size: 50, color: Colors.grey[600])),
              SizedBox(height: 20),
              isLogin ? loginForm() : registerForm(),
            ],
          ),
        ),
      ),
    );
  }

  /// **Login Form**
  Widget loginForm() {
    return Column(
      children: [
        customTextField("Email", Icons.email, controller: emailController),
        SizedBox(height: 15),
        customTextField("Password", Icons.lock, isPassword: true, controller: passwordController),
        SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Checkbox(
                  value: rememberMe,
                  onChanged: (val) {
                    setState(() {
                      rememberMe = val ?? false;
                    });
                  },
                  activeColor: Colors.blue,
                ),
                Text("Remember me"),
              ],
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => ForgotPasswordPage()));
              },
              child: Text("Forgot password?", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        SizedBox(height: 20),
        customButton("Sign In", Colors.blue, handleLogin),
      ],
    );
  }

  /// **Register Form**
  Widget registerForm() {
    return Column(
      children: [
        customTextField("Username", Icons.person, controller: nameController),
        SizedBox(height: 15),
        customTextField("Email", Icons.email, controller: emailController),
        SizedBox(height: 15),
        customTextField("Password", Icons.lock, isPassword: true, controller: passwordController),
        SizedBox(height: 15),
        customTextField("Confirm Password", Icons.lock, isPassword: true, controller: confirmPasswordController),
        SizedBox(height: 15),
        SizedBox(height: 20),
        customButton("Register", Colors.blue, handleRegister),
      ],
    );
  }

  /// **Custom TextField**
  Widget customTextField(String hint, IconData icon, {bool isPassword = false, TextEditingController? controller}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.grey),
        filled: true,
        fillColor: Colors.grey[200],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
    );
  }

  /// **Custom Button**
  Widget customButton(String text, Color color, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: Text(text, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

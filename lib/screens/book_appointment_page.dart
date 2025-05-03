import 'package:flutter/material.dart';
import '../models/doctor.dart';
import '../services/doctor_service.dart';
import 'doctor_detail_screen.dart';
import 'select_date_page.dart';
import 'user_home.dart';

class BookAppointmentPage extends StatefulWidget {
  @override
  _BookAppointmentPageState createState() => _BookAppointmentPageState();
}

class _BookAppointmentPageState extends State<BookAppointmentPage> {
  final DoctorService _doctorService = DoctorService();
  TextEditingController _searchController = TextEditingController();
  List<Doctor> _filteredDoctors = [];
  List<Doctor> _allDoctors = [];
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _fetchDoctors();
  }

  Future<void> _fetchDoctors() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      List<Doctor> doctorList = await _doctorService.fetchDoctors();
      setState(() {
        _allDoctors = doctorList;
        _filteredDoctors = doctorList;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  void _filterDoctors(String query) {
    setState(() {
      _filteredDoctors = query.isEmpty
          ? _allDoctors
          : _allDoctors
              .where((doctor) =>
                  doctor.name.toLowerCase().contains(query.toLowerCase()) ||
                  doctor.specialization.toLowerCase().contains(query.toLowerCase()))
              .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => UserHomePage()),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.blue.shade50,
        appBar: AppBar(
          backgroundColor: Colors.blue.shade50,
          title: Text("Book Appointment"),
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => UserHomePage()),
              );
            },
          ),
        ),
        body: Column(
          children: [
            // Search Bar
            Container(
              margin: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 1)],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _filterDoctors,
                decoration: InputDecoration(
                  hintText: "Search doctors...",
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),

            // Doctor Grid List
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : _hasError
                      ? Center(child: Text("Failed to load doctors"))
                      : _filteredDoctors.isEmpty
                          ? Center(child: Text("No doctors available"))
                          : GridView.builder(
                              padding: EdgeInsets.all(10),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                                childAspectRatio: 0.85,
                              ),
                              itemCount: _filteredDoctors.length,
                              itemBuilder: (context, index) {
                                Doctor doctor = _filteredDoctors[index];
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => DoctorDetailScreen(doctor: doctor),
                                      ),
                                    );
                                  },
                                  child: Card(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 5,
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(50),
                                            child: doctor.profilePicture.isNotEmpty
                                                ? Image.network(
                                                    doctor.profilePicture,
                                                    width: 80,
                                                    height: 80,
                                                    fit: BoxFit.cover,
                                                  )
                                                : Icon(Icons.person, size: 80, color: Colors.grey),
                                          ),
                                          SizedBox(height: 8),
                                          Text(
                                            doctor.name,
                                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                            textAlign: TextAlign.center,
                                          ),
                                          Text(
                                            doctor.specialization,
                                            style: TextStyle(color: Colors.grey),
                                            textAlign: TextAlign.center,
                                          ),

                                          // ⭐ Rating Section
                                          Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 5),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Text("4.5"),
                                                Icon(Icons.star, color: Colors.amber, size: 18),
                                                Icon(Icons.star, color: Colors.amber, size: 18),
                                                Icon(Icons.star, color: Colors.amber, size: 18),
                                                Icon(Icons.star, color: Colors.amber, size: 18),
                                                Icon(Icons.star_half, color: Colors.amber, size: 20),
                                              ],
                                            ),
                                          ),

                                          Divider(thickness: 1, color: Colors.grey[300]),

                                          // 📅 Book Now Button
                                          SizedBox(
                                            width: double.infinity,
                                            child: ElevatedButton(
                                              onPressed: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => SelectDatePage(doctor: doctor),
                                                  ),
                                                );
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.blue,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(20),
                                                ),
                                              ),
                                              child: Text("Book Now"),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

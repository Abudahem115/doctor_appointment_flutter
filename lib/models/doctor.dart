class Doctor {
  final int id;
  final String name;
  final String email;
  final String specialization;
  final String phone;
  final String profilePicture;

  Doctor({
    required this.id,
    required this.name,
    required this.email,
    required this.specialization,
    required this.phone,
    required this.profilePicture,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      specialization: json['specialization'] ?? '',
      phone: json['phone'] ?? '',
      profilePicture: json['profile_picture'] ?? 'https://example.com/default-profile.png',
    );
  }
}

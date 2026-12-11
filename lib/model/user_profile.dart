class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.email,
    required this.contactNumber,
    required this.location,
  });

  final String fullName;
  final String email;
  final String contactNumber;
  final String location;

  Map<String, Object?> toMap() => {
    'fullName': fullName,
    'email': email,
    'contactNumber': contactNumber,
    'location': location,
  };

  factory UserProfile.fromMap(Map<String, Object?> map) => UserProfile(
    fullName: map['fullName'] as String? ?? '',
    email: map['email'] as String? ?? '',
    contactNumber: map['contactNumber'] as String? ?? '',
    location: map['location'] as String? ?? '',
  );
}

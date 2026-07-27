class User {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final String? phoneNumber;
  final String? address;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.phoneNumber,
    this.address,
  });

  // Create User from Firebase Auth
  factory User.fromFirebase(dynamic firebaseUser, Map<String, dynamic>? userData) {
    return User(
      id: firebaseUser.uid,
      name: firebaseUser.displayName ?? userData?['name'] ?? '',
      email: firebaseUser.email ?? '',
      photoUrl: firebaseUser.photoURL ?? userData?['photo_url'],
      phoneNumber: firebaseUser.phoneNumber ?? userData?['phone_number'],
      address: userData?['address'],
    );
  }

  // Create User from Firestore document
  factory User.fromFirestore(Map<String, dynamic> data, String uid) {
    return User(
      id: uid,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      photoUrl: data['photo_url'],
      phoneNumber: data['phone_number'],
      address: data['address'],
    );
  }

  // Convert User to JSON for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'photo_url': photoUrl,
      'phone_number': phoneNumber,
      'address': address,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }
}
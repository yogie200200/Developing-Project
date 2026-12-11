// lib/shared/models/user_model.dart

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
  });

  // Konversi dari Firebase User object ke UserModel kita
  factory UserModel.fromFirebase(user) {
    return UserModel(
      uid: user.uid,
      name: user.displayName ?? 'Pengguna',
      email: user.email ?? '',
      photoUrl: user.photoURL,
    );
  }
}
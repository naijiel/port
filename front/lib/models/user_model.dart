/// Merepresentasikan data profil pengguna beserta informasi autentikasinya.
class User {
  final int idUser;
  final String username;
  final String email;
  final String? googleId;

  /// Membuat objek [User] baru dengan rincian identitas dan akun pengguna.
  User({
    required this.idUser,
    required this.username,
    required this.email,
    this.googleId,
  });

  /// Membuat objek [User] dari data peta [json] hasil respons API.
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      idUser: json['id_user'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      googleId: json['google_id'],
    );
  }
}

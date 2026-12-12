/// Merepresentasikan data profil pengguna beserta informasi autentikasinya.
class User {
  final int? idUser;
  final String username;
  final String email;
  final String? googleId;
  final bool hasPassword;

  /// Membuat objek [User] baru dengan rincian identitas dan status autentikasi pengguna.
  User({
    this.idUser,
    required this.username,
    required this.email,
    this.googleId,
    this.hasPassword = true,
  });

  /// Membuat objek [User] dari data peta [json] hasil respons API.
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      idUser: json['id_user'] ?? json['id'],
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      googleId: json['google_id'],
      hasPassword: json['has_password'] ?? true,
    );
  }

  /// Membuat salinan objek [User] dengan memperbarui atribut tertentu yang diberikan.
  User copyWith({
    int? idUser,
    String? username,
    String? email,
    String? googleId,
    bool? hasPassword,
  }) {
    return User(
      idUser: idUser ?? this.idUser,
      username: username ?? this.username,
      email: email ?? this.email,
      googleId: googleId ?? this.googleId,
      hasPassword: hasPassword ?? this.hasPassword,
    );
  }
}

class User {
  final int idUser;
  final String username;
  final String email;
  final String? googleId;

  User({
    required this.idUser,
    required this.username,
    required this.email,
    this.googleId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      idUser: json['id_user'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      googleId: json['google_id'],
    );
  }
}

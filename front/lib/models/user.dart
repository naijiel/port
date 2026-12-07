class User {
  final int? idUser;
  final String username;
  final String email;
  final String? googleId;
  final bool hasPassword;

  User({
    this.idUser,
    required this.username,
    required this.email,
    this.googleId,
    this.hasPassword = true,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      idUser: json['id_user'] ?? json['id'],
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      googleId: json['google_id'],
      // Jika backend mengirim 'has_password', gunakan nilainya.
      // Fallback: jika tidak dikirim, anggap true kecuali google_id ada & has_password false.
      hasPassword: json['has_password'] ?? true,
    );
  }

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

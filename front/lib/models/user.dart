class User {
  final int? idUser;
  final String username;
  final String email;
  final String? googleId;

  User({
    this.idUser,
    required this.username,
    required this.email,
    this.googleId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      idUser: json['id_user'] ?? json['id'],
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      googleId: json['google_id'],
    );
  }
}

// class User {
//   final int? idUser;
//   final String username;
//   final String email;

//   User({this.idUser, required this.username, required this.email});

//   factory User.fromJson(Map<String, dynamic> json) {
//     return User(
//       idUser: json['id_user'] ?? json['id'],
//       username: json['username'] ?? '',
//       email: json['email'] ?? '',
//     );
//   }
// }

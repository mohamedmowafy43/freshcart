class AppUser {
  final String name;
  final String email;
  final String phone;
  final String salt;
  final String passwordHash; // the real password is never saved

  AppUser({
    required this.name,
    required this.email,
    required this.phone,
    required this.salt,
    required this.passwordHash,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      salt: json['salt'],
      passwordHash: json['passwordHash'],
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
        'salt': salt,
        'passwordHash': passwordHash,
      };
}

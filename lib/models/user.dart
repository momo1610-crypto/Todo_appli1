class User {
  final int id;
  final String username;
  final String email;
  final String passwordHash;
  final String profileImageUrl;

  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.passwordHash,
    required this.profileImageUrl,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['account_id'] as int,
      username: json['username'] as String? ?? '',
      email: json['email'] as String? ?? '',
      passwordHash: json['password'] as String? ?? '',
      profileImageUrl: json['profileImageUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'account_id': id,
    'username': username,
    'email': email,
    'password': passwordHash,
    'profileImageUrl': profileImageUrl,
  };

  User copyWith({
    int? id,
    String? username,
    String? email,
    String? passwordHash,
    String? profileImageUrl,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }
}

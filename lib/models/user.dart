class User {
  String firstName;
  String lastName;
  String email;
  String password;
  int role;
  DateTime createdAt;

  User({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.role,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'first_name' : firstName,
    'last_name' : lastName,
    'email' : email,
    'password' : password,
    'role' : role
  };
}

class UserCredentials {
  String login; // userName or email
  String password;

  UserCredentials({required this.login, required this.password});

  Map<String, dynamic> toJson() => {
    'login': login, // userName or email
    'password': password,
  };
}
class User {
  String userName;
  String email;
  String password;
  int role;
  int gsm;

  User({
    required this.userName,
    required this.email,
    required this.password,
    required this.role,
    required this.gsm,
  });

  Map<String, dynamic> toJson() => {
    'userName' : userName,
    'email' : email,
    'password' : password,
    'role' : role,
    'gsm' : gsm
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
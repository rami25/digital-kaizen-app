import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/user.dart';
import 'package:intl/intl.dart';

class UserManagerPage extends StatefulWidget {
  const UserManagerPage({super.key});

  @override
  _UserManagerPageState createState() => _UserManagerPageState();
}

class _UserManagerPageState extends State<UserManagerPage> {
  List<User> users = [
    User(
      firstName: "Rami",
      lastName: "Ben Mrad",
      email: "rami@gamil.com",
      password: "password1",
      role: 2,
    ),
    User(
      firstName: "zizo",
      lastName: "arfaoui",
      email: "yazid@gamil.com",
      password: "password0",
      role: 1,
    ),
    User(
      firstName: "youssf",
      lastName: "mezlini",
      email: "youssef@gamil.com",
      password: "password0",
      role: 1,
    ),
    User(
      firstName: "fatma",
      lastName: "salem",
      email: "fatma@gamil.com",
      password: "password0",
      role: 1,
    ),
    User(
      firstName: "taher",
      lastName: "sifi",
      email: "taher@gamil.com",
      password: "password0",
      role: 1,
    ),
  ];

  String _searchQuery = "";
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  AppBar appBar() {
    return AppBar(
      title: !_isSearching
          ? const Text(
              'User Manager',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            )
          : TextField(
              controller: _searchController,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: "Search users...",
                hintStyle: TextStyle(color: Colors.white70),
                border: InputBorder.none,
              ),
              onChanged: (query) {
                setState(() {
                  _searchQuery = query.toLowerCase();
                });
              },
            ),
      backgroundColor: Colors.blue,
      elevation: 0.0,
      actions: [
        !_isSearching
            ? IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () {
                  setState(() {
                    _isSearching = true;
                  });
                },
              )
            : IconButton(
                icon: const Icon(Icons.clear, color: Colors.white),
                onPressed: () {
                  setState(() {
                    _isSearching = false;
                    _searchController.clear();
                    _searchQuery = "";
                  });
                },
              ),
      ],
    );
  }

  void _addOrEditUser({User? user, int? index}) {
    final firstNameController = TextEditingController(text: user?.firstName);
    final lastNameController = TextEditingController(text: user?.lastName);
    final emailController = TextEditingController(text: user?.email);
    final passwordController = TextEditingController(text: user?.password);
    int role = user?.role ?? 1;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(user == null ? 'Add User' : 'Edit User'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: firstNameController,
                decoration: const InputDecoration(labelText: 'First Name'),
              ),
              TextField(
                controller: lastNameController,
                decoration: const InputDecoration(labelText: 'Last Name'),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
              ),
              DropdownButtonFormField<int>(
                value: role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: const [
                  DropdownMenuItem(value: 1, child: Text("Top Manager")),
                  DropdownMenuItem(value: 2, child: Text("Manager")),
                  DropdownMenuItem(value: 3, child: Text("Employee")),
                ],
                onChanged: (val) {
                  if (val != null) role = val;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Cancel', style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: Text(user == null ? 'Add' : 'Update'),
            onPressed: () {
              final newUser = User(
                firstName: firstNameController.text,
                lastName: lastNameController.text,
                email: emailController.text,
                password: passwordController.text,
                role: role,
                createdAt: user?.createdAt, // preserve createdAt on edit
              );

              setState(() {
                if (user == null) {
                  users.add(newUser);
                } else if (index != null) {
                  users[index] = newUser;
                }
              });

              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void _deleteUser(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete User"),
        content: const Text("Are you sure you want to delete this user?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancel", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text("Delete"),
              onPressed: () {
                setState(() {
                  users.removeAt(index);
                });
                Navigator.pop(ctx);
              }),
        ],
      ),
    );
  }

  String roleName(int role) {
    switch (role) {
      case 1:
        return "Top Manager";
      case 2:
        return "Manager";
      case 3:
        return "Employee";
      default:
        return "Unknown";
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredUsers = users.where((user) {
      final fullName = "${user.firstName} ${user.lastName}".toLowerCase();
      return fullName.contains(_searchQuery) ||
          user.email.toLowerCase().contains(_searchQuery);
    }).toList();

    return Scaffold(
      appBar: appBar(),
      body: filteredUsers.isEmpty
          ? const Center(
              child: Text('No users found',
                  style: TextStyle(fontSize: 18, color: Colors.grey)))
          : ListView.builder(
              itemCount: filteredUsers.length,
              itemBuilder: (context, index) {
                final user = filteredUsers[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("${user.firstName} ${user.lastName}"),
                        Text(
                          DateFormat('yyyy-MM-dd HH:mm').format(user.createdAt),
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                    subtitle: Text("${user.email} - ${roleName(user.role)}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _addOrEditUser(
                              user: user, index: users.indexOf(user)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () =>
                              _deleteUser(users.indexOf(user)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _addOrEditUser(),
      ),
    );
  }
}

// void main() {
//   runApp(const MaterialApp(home: UserManagerPage()));
// }

import 'package:flutter/material.dart';
import 'package:flutter_application_1/pages/FormsListPage.dart';
import 'package:flutter_application_1/pages/FormManagerPage.dart'; 
import 'package:flutter_application_1/pages/UserManagerPage.dart';
import 'package:flutter_application_1/pages/form.dart';
import 'package:flutter_application_1/pages/profile.dart';
import 'package:flutter_application_1/pages/signInPage.dart';
import 'package:flutter_application_1/pages/signUpPage.dart';
import 'package:flutter_application_1/services/api.dart';
import 'package:flutter_svg/flutter_svg.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  final api = Api();
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }
  // Function to check if the user is logged in
  Future<void> _checkLoginStatus() async {
    bool isLoggedIn = await api.isLoggedIn();
    setState(() {
      _isLoggedIn = isLoggedIn;
    });
  }

  int _currentIndex = 0;
  final FocusNode _searchFocusNode = FocusNode();
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(),
      endDrawer: drawer(context),
      backgroundColor: const Color.fromARGB(255, 178, 232, 194),
      body : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
         SizedBox(height : 50,),
        Center(
          child: Image.network(
            'assets/images/dayem.png',
            width: 400,
            height: 400,
            fit: BoxFit.cover, // optional, for scaling
          ),
        ),

          // searchField(),
          SizedBox(height : 40,),
          // Title
          // Padding(
          //   padding: const EdgeInsets.only(left: 20),
          //   child: Text(
          //     'Category',
          //     style: TextStyle(
          //       color: Colors.blue,
          //       fontSize: 18,
          //       fontWeight: FontWeight.w600,
          //     ),
          //   ),
          // ),
        ],
      ),
      bottomNavigationBar: bottomNavBar(),
    );
  }

  BottomNavigationBar bottomNavBar() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: _currentIndex,
      onTap: _onTabTapped,
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white,
      backgroundColor : Colors.blue,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.description), // or Icons.note
          label: 'Form', //'Script / Fill Form',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.add),
          label: 'New',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }

  // search focus
  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    if (index == 0) {
      Future.delayed(Duration(milliseconds: 100), () {
        FocusScope.of(context).requestFocus(_searchFocusNode);
      });
    }
    if (index == 1) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => FormsListPage()),
        );
    }
    if (index == 2) {
      if (!_isLoggedIn) {
        Navigator.push(
          context,
          // MaterialPageRoute(builder: (context) => const SignInPage()),
          // MaterialPageRoute(builder: (context) => SignUpPage()),
          // MaterialPageRoute(builder: (context) => UserManagerPage()),
          MaterialPageRoute(builder: (context) => FormManagerPage()),
          // MaterialPageRoute(builder: (context) => FormsListPage()),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ProfilePage()),
        );
      }
    }
    if (index == 3) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => UserManagerPage()),
        );
    }
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Drawer drawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          SizedBox(
            height: 65,
            child: DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue,
              ),
              child: Transform.translate(
                offset: const Offset(0, -7),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Builder(
                    builder: (context) => IconButton(
                      icon: Icon(Icons.arrow_forward),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      // iconSize: 18,
                      color : Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => HomePage()),
              );
              //Navigator.pop(context); // Close drawer
              // Add your navigation logic here
            },
          ),
          if (_isLoggedIn)
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile'),
              onTap: () {
                if (!_isLoggedIn) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SignInPage()),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ProfilePage()),
                  );
                }
              },
            ),
          if (_isLoggedIn)
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => HomePage()),
                );
              },
            ),
          if (_isLoggedIn) 
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                await api.logout();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => HomePage()),
                );
              },
            ),
          if (!_isLoggedIn) 
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('Sign In'),
              onTap: () async {
                await api.logout();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SignInPage()),
                );
              },
            ),
        ],
      ),
    );
  }

  Container searchField() {
    return Container(
          margin : EdgeInsets.only(top : 40, left : 20, right : 20),
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: const Color.fromARGB(255, 183, 190, 194),
                blurRadius: 40,
                spreadRadius: 0.0,
              )
            ],
          ),
          child: TextField(
            focusNode: _searchFocusNode,
            controller: _searchController,
            decoration: InputDecoration(
              filled : true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.all(15),
              hintText: 'Search',
              hintStyle: TextStyle(
                color : const Color.fromARGB(255, 81, 79, 79),
                fontSize : 14,
              ),
              prefixIcon: Padding(
                padding: const EdgeInsets.all(12),
                child: SvgPicture.network('assets/icons/search.svg'),
              ),
              suffixIcon: SizedBox(
                width: 100,
                child: IntrinsicHeight(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      VerticalDivider(
                        color : const Color.fromARGB(255, 59, 58, 58),
                        indent: 10,
                        endIndent: 10,
                        thickness: 0.1,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: SvgPicture.network('assets/icons/Filter.svg'),
                      ),
                    ],
                  ),
                ),
              ),
              border : OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              )
            ),
          ),
        );
  }
 

  AppBar appBar() {
    return AppBar(
      title : Text(
        'Dayem-Team',
        style : TextStyle(
          color : Colors.white,
          fontSize: 24,
          fontWeight : FontWeight.bold
        )
      ),
      backgroundColor: Colors.blue,
      elevation : 0.0,
    );
  }
}
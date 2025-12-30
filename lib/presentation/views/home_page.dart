import 'package:birdid/presentation/views/auth_page.dart';
import 'package:birdid/presentation/views/profile_page.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:flutter/material.dart';

import 'scan_page.dart';


void main() => runApp(MaterialApp(home: BottomNavBar()));

class BottomNavBar extends StatefulWidget {
  @override
  _BottomNavBarState createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _page = 2;


  final List<Widget> _pages = [

    Container(color: Colors.white, child: Center(child: Text('Page Accueil'))),
    Container(color: Colors.white, child: Center(child: Text('Page Carte'))),
    ScanPage(),
    Container(color: Colors.white, child: Center(child: Text('Page Succès'))),
    AuthPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(

        body: _pages[_page],
        bottomNavigationBar: CurvedNavigationBar(
          index: _page,
          items: <CurvedNavigationBarItem>[
            CurvedNavigationBarItem(child: Icon(Icons.home_outlined, size: 30)),
            CurvedNavigationBarItem(child: Icon(Icons.map_outlined, size: 30)),
            CurvedNavigationBarItem(child: Icon(Icons.add, size: 30)),
            CurvedNavigationBarItem(child: Icon(Icons.emoji_events_outlined, size: 30)),
            CurvedNavigationBarItem(child: Icon(Icons.person_outline, size: 30)),
          ],
          color: Colors.white,
          buttonBackgroundColor: Colors.white,
          backgroundColor: Colors.blue,
          animationCurve: Curves.easeInOut,
          animationDuration: Duration(milliseconds: 600),
          onTap: (index) {
            setState(() {
              _page = index;
            });
          },
          letIndexChange: (index) => true,
        ));
  }
}

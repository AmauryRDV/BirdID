import 'package:birdid/ui/notebook_page/notebook_page.dart';
import 'package:birdid/ui/profile_page/profile_page.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:flutter/material.dart';

import 'achievement_page/achievements_page.dart';
import 'map_page/map_page.dart';
import 'scan_page/scan_page.dart';

class BottomNavBar extends StatefulWidget {
  @override
  _BottomNavBarState createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _page = 2;

  final List<Widget> _pages = [
    NotebookPage(),
    MapPage(),
    ScanPage(),
    AchievementsPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: _pages[_page],
        bottomNavigationBar: CurvedNavigationBar(
          index: _page,
          items: <CurvedNavigationBarItem>[
            CurvedNavigationBarItem(child: Semantics(label: 'Carnet', child: Icon(Icons.home_outlined, size: 30))),
            CurvedNavigationBarItem(child: Semantics(label: 'Carte', child: Icon(Icons.map_outlined, size: 30))),
            CurvedNavigationBarItem(child: Semantics(label: 'Scanner un oiseau', child: Icon(Icons.add, size: 30))),
            CurvedNavigationBarItem(child: Semantics(label: 'Succès', child: Icon(Icons.emoji_events_outlined, size: 30))),
            CurvedNavigationBarItem(child: Semantics(label: 'Profil', child: Icon(Icons.person_outline, size: 30))),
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

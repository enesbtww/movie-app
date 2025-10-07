import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../home/home_view.dart';
import '../profile/profile_view.dart';
import 'custom_nav_button.dart';

class NavBarView extends StatefulWidget {
  final int initialIndex;

  const NavBarView({super.key, this.initialIndex = 0});

  @override
  State<NavBarView> createState() => _NavBarViewState();
}

class _NavBarViewState extends State<NavBarView> {
  int _selectedIndex = 0;
  bool _isNavBarVisible = true;

  late final List<Widget> _widgetOptions;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;

    _widgetOptions = <Widget>[
      const HomeView(),
      ProfileView(
        onSheetVisibilityChanged: (isSheetVisible) {
          setState(() {
            _isNavBarVisible = !isSheetVisible;
          });
        },
      ),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _widgetOptions.elementAt(_selectedIndex),
          Align(
            alignment: Alignment.bottomCenter,
            child: Visibility(
              visible: _isNavBarVisible,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 24.0),
                color: Colors.transparent,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Expanded(
                      child: CustomNavButton(
                        text: 'home_tab'.tr(),
                        icon: Icons.home,
                        isActive: _selectedIndex == 0,
                        onTap: () => _onItemTapped(0),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomNavButton(
                        text: 'profile_tab'.tr(),
                        icon: Icons.person,
                        isActive: _selectedIndex == 1,
                        onTap: () => _onItemTapped(1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:primahealthy/E-Catalog.dart';
import 'package:primahealthy/HomePage.dart'; 
import 'package:primahealthy/dokter/LihatJadwal.dart'; 
import 'package:primahealthy/profile/MyProfilePage.dart';

class HomeWrapper extends StatefulWidget {
  final int initialIndex;
  
  const HomeWrapper({
    super.key, 
    this.initialIndex = 0,
  });

  @override
  State<HomeWrapper> createState() => _HomeWrapperState();
}

class _HomeWrapperState extends State<HomeWrapper> {
  late PersistentTabController _controller;
  late int _currentIndex;
  bool _isAnimating = false;

  // Cache screens
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PersistentTabController(initialIndex: widget.initialIndex);
    
    // Cache screens
    _screens = _buildScreens();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Widget> _buildScreens() {
    return [
      _wrapWithBottomPadding(const HomePage()),
      _wrapWithBottomPadding(const LihatJadwalPage()),
      _wrapWithBottomPadding(const ECatalogPage()),
      _wrapWithBottomPadding(const MyProfilePage()),
    ];
  }

  Widget _wrapWithBottomPadding(Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 100),
      child: child,
    );
  }

  void _onItemTapped(int index) {
    if (_isAnimating || _currentIndex == index) return;
    
    HapticFeedback.selectionClick();
    
    setState(() {
      _isAnimating = true;
      _currentIndex = index;
      _controller.index = index;
    });
    
    // Simple delay
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) {
        setState(() {
          _isAnimating = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: false,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildSimpleBottomNavBar(),
    );
  }

  Widget _buildSimpleBottomNavBar() {
    final screenWidth = MediaQuery.of(context).size.width;
    
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2C7D67).withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Stack(
              children: [
                // Simple sliding indicator
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 150),
                  curve: Curves.easeOut,
                  left: _getIndicatorPosition(screenWidth),
                  top: 3,
                  bottom: 3,
                  child: Container(
                    width: _getItemWidth(screenWidth) - 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2C7D67),
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                
                // Navigation items
                Row(
                  children: [
                    _buildSimpleNavItem(Icons.home_rounded, "Beranda", 0, screenWidth),
                    _buildSimpleNavItem(Icons.calendar_today_rounded, "Jadwal", 1, screenWidth),
                    _buildSimpleNavItem(Icons.shopping_bag_rounded, "Katalog", 2, screenWidth),
                    _buildSimpleNavItem(Icons.person_rounded, "Profil", 3, screenWidth),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  double _getItemWidth(double screenWidth) {
    double containerWidth = screenWidth - 24;
    double availableWidth = containerWidth - 16;
    return availableWidth / 4;
  }

  double _getIndicatorPosition(double screenWidth) {
    double itemWidth = _getItemWidth(screenWidth);
    return _currentIndex * itemWidth + 2;
  }

  Widget _buildSimpleNavItem(IconData icon, String label, int index, double screenWidth) {
    final bool isActive = _currentIndex == index;
    
    double iconSize = screenWidth < 350 ? 18 : 20;
    double fontSize = screenWidth < 350 ? 9 : 10;
    
    String shortLabel = label;
    if (screenWidth < 380) {
      switch (label) {
        case "Beranda": shortLabel = "Home"; break;
        case "Jadwal": shortLabel = "Jadwal"; break;
        case "Katalog": shortLabel = "Shop"; break;
        case "Profil": shortLabel = "Profil"; break;
      }
    }
    
    return Expanded(
      child: GestureDetector(
        onTap: () => _onItemTapped(index),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Simple icon without animation
              Icon(
                icon,
                color: isActive ? Colors.white : const Color(0xFF5A6F7B),
                size: iconSize,
              ),
              
              // Simple text show/hide
              if (isActive && screenWidth > 280) ...[
                const SizedBox(height: 2),
                Text(
                  shortLabel,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: fontSize,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
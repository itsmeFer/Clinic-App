import 'package:flutter/material.dart';
import 'package:primahealthy/components/home_wrapper.dart';
import 'package:primahealthy/profile/MyProfilePage.dart';
import 'package:primahealthy/E-Catalog.dart';

class NavigationHelper {
  static void navigateToProfile(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const HomeWrapper(initialIndex: 3), // Index 3 = Profile
      ),
      (route) => false,
    );
  }
  
  static void navigateToHome(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const HomeWrapper(initialIndex: 0), // Index 0 = Home
      ),
      (route) => false,
    );
  }
  
  static void navigateToSchedule(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const HomeWrapper(initialIndex: 1), // Index 1 = Schedule
      ),
      (route) => false,
    );
  }
  
  static void navigateToCatalog(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const HomeWrapper(initialIndex: 2), // Index 2 = Catalog
      ),
      (route) => false,
    );
  }

  // Method untuk navigasi ke MyProfilePage dari luar aplikasi (tanpa bottom nav)
  static void navigateToProfileFromExternal(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const MyProfilePage(),
      ),
    );
  }

  // Method untuk navigasi langsung ke ECatalogPage (tanpa bottom nav)
  static void navigateToCatalogFromExternal(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const ECatalogPage(),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:primahealthy/dokter/EMRDetailPage.dart';
import 'package:primahealthy/profile/EditProfile.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:primahealthy/profile/Privacy&Security.dart';
import 'package:primahealthy/role_dokter/Dashboard.dart';
import 'package:primahealthy/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:lottie/lottie.dart';
import 'package:primahealthy/screens/PusatBantuan.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:primahealthy/navigation_helper.dart';
import 'package:primahealthy/components/home_wrapper.dart';

// --- FUNGSI RESPONSIVITAS GLOBAL ---

int getStatGridColumns(double width) {
  if (width >= 900) return 3;
  if (width >= 600) return 3;
  return 2;
}

double getStatCardAspectRatio(double width) {
  if (width >= 900) return 1.5;
  if (width >= 600) return 1.35; 
  return 1.15;
}

double getHorizontalPadding(double width) {
  if (width >= 900) return 40.0;
  if (width >= 600) return 32.0;
  return 24.0;
}

double getTitleFontSize(double width) {
  if (width >= 900) return 20.0;
  return 18.0;
}

double getStatValueFontSize(double width) {
  if (width >= 900) return 22.0;
  if (width >= 600) return 20.0;
  return 18.0;
}

double getStatIconSize(double width) {
  if (width >= 600) return 32.0;
  return 28.0;
}

double getProfilePhotoSize(double width) {
  if (width >= 900) return 130.0;
  if (width >= 600) return 120.0;
  return 110.0;
}

class MyProfilePage extends StatefulWidget {
  const MyProfilePage({Key? key}) : super(key: key);

  @override
  State<MyProfilePage> createState() => _MyProfilePageState();
}

class _MyProfilePageState extends State<MyProfilePage> {
  int? idPasien;
  Map<String, dynamic>? _userData;
  bool _isLoading = true;
  String _errorMessage = '';
  bool _showAllStats = false;

  @override
  void initState() {
    super.initState();
    _checkNavigationContext();
    _fetchUserData();
  }

  // Check if this page is accessed from outside HomeWrapper
  void _checkNavigationContext() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final homeWrapper = context.findAncestorWidgetOfExactType<HomeWrapper>();
      if (homeWrapper == null) {
        // If not inside HomeWrapper, redirect to HomeWrapper with profile tab
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const HomeWrapper(initialIndex: 3),
          ),
        );
      }
    });
  }

  Future<void> _fetchUserData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? authToken = prefs.getString('authToken');
      final String? idPasien = prefs.getString('idPasien');

      if (authToken == null || idPasien == null) {
        throw Exception('Autentikasi tidak ditemukan. Silakan login kembali.');
      }

      final baseUrl = 'https://admin.royal-klinik.cloud/api';
      final url = Uri.parse('$baseUrl/pasien/$idPasien');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $authToken',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (mounted) {
          setState(() {
            if (responseData.containsKey('data') && responseData['data'] != null) {
              _userData = responseData['data'];
            } else {
              _userData = responseData;
            }
            _isLoading = false;
          });
        }
      } else {
        throw Exception('Gagal memuat data pengguna: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Terjadi kesalahan: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleLogoutProcess() async {
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('authToken');
    await prefs.remove('idPasien');

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        Future.delayed(const Duration(seconds: 5), () {
          if (mounted) {
            Navigator.of(context).pop();
          }
        });

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset('assets/animations/Exit.json',
                  width: 150,
                  height: 150,
                  repeat: true),
              const SizedBox(height: 16),
              Text(
                "Anda Berhasil Logout",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2C7D67),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                "Sampai Bertemu Lagi",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.black54,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );

    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  void _showLogoutConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Konfirmasi Logout"),
          content: const Text("Apakah Anda yakin ingin keluar dari akun?"),
          actions: <Widget>[
            TextButton(
              child: const Text("Batal"),
              onPressed: () {
                Navigator.of(context).pop(); 
              },
            ),
            TextButton(
              child: const Text("Ya"),
              onPressed: () {
                Navigator.of(context).pop(); 
                _handleLogoutProcess(); 
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F3F7),
      appBar: AppBar(
        title: Text(
          'My Profile', 
          style: GoogleFonts.poppins(
            color: Colors.black87, 
            fontWeight: FontWeight.bold
          ),
        ),
        backgroundColor: const Color(0xFFF0F3F7),
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Color(0xFF5A6F7B)),
            onPressed: () {
              // TODO: Aksi untuk tombol Pengaturan
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double screenWidth = constraints.maxWidth;
          final double horizontalPadding = getHorizontalPadding(screenWidth);
          
          if (_isLoading) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF2C7D67)));
          }
          
          if (_errorMessage.isNotEmpty) {
            return Center(child: Text(_errorMessage, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)));
          }

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildProfileHeader(screenWidth),
                const SizedBox(height: 32),
                _buildSectionTitle('Statistik Kesehatan Anda', screenWidth),
                const SizedBox(height: 16),
                _buildTop4StatsGrid(screenWidth),
                AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  alignment: Alignment.topCenter,
                  child: Column(
                    children: [
                      if (_showAllStats) ...[
                        const SizedBox(height: 16),
                        _buildRemainingStatsGrid(screenWidth),
                      ],
                      _buildToggleStatsButton(),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                _buildSectionTitle('Wawasan DNA Anda', screenWidth),
                const SizedBox(height: 16),
                _buildDnaOverviewCard(screenWidth),
                const SizedBox(height: 32),
                _buildSectionTitle('Menu Profil', screenWidth),
                const SizedBox(height: 16),
                _buildProfileMenu(context, screenWidth),
                const SizedBox(height: 24),
                _buildGradientButton(
                  onPressed: () => _showLogoutConfirmationDialog(),
                  label: 'Log Out',
                  icon: Icons.logout,
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildToggleStatsButton() {
    return Align( 
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () {
          setState(() {
            _showAllStats = !_showAllStats;
          });
        },
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFF2C7D67),
          padding: EdgeInsets.zero,
          minimumSize: Size.zero, 
          tapTargetSize: MaterialTapTargetSize.shrinkWrap, 
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _showAllStats ? 'Sembunyikan' : 'Lihat Selengkapnya',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2C7D67),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                _showAllStats ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: const Color(0xFF2C7D67),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(double screenWidth) {
    final String fullName = _userData?['nama_lengkap'] ?? 'Nama Pengguna';
    final String email = _userData?['email'] ?? 'email@example.com';
    final String? photoUrlApi = _userData?['foto_profil'];
    String? fullPhotoUrl;
    if (photoUrlApi != null && photoUrlApi.isNotEmpty) {
      fullPhotoUrl = 'https://admin.royal-klinik.cloud/storage/$photoUrlApi'; 
    }
    
    final double photoSize = getProfilePhotoSize(screenWidth);

    return Column(
      children: [
        Container(
          width: photoSize,
          height: photoSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF2C7D67).withOpacity(0.5),
              width: 4,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipOval(
            child: fullPhotoUrl != null
                ? CachedNetworkImage(
                    imageUrl: fullPhotoUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const Center(child: CircularProgressIndicator(color: Color(0xFF2C7D67))),
                    errorWidget: (context, url, error) => Icon(
                      Icons.person,
                      size: photoSize * 0.5,
                      color: Colors.grey[600],
                    ),
                  )
                : Icon(
                    Icons.person,
                    size: photoSize * 0.5,
                    color: Colors.grey[600],
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          fullName,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: screenWidth >= 600 ? 28 : 24,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          email,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: screenWidth >= 600 ? 18 : 16,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const EditProfilePage()),
            );
            _fetchUserData();
          },
          icon: const Icon(Icons.edit_outlined, size: 20),
          label: Text(
            'Edit Profil',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF2C7D67),
            side: const BorderSide(color: Color(0xFF2C7D67), width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: EdgeInsets.symmetric(horizontal: screenWidth >= 600 ? 24 : 20, vertical: screenWidth >= 600 ? 12 : 10),
          ),
        ),
      ],
    );
  }
  
  Widget _buildSectionTitle(String title, double screenWidth) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: getTitleFontSize(screenWidth),
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildTop4StatsGrid(double screenWidth) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: getStatGridColumns(screenWidth),
      childAspectRatio: getStatCardAspectRatio(screenWidth),
      mainAxisSpacing: screenWidth >= 600 ? 18 : 16,
      crossAxisSpacing: screenWidth >= 600 ? 18 : 16,
      children: [
        _buildStatCard('65 kg', 'Berat Badan', Icons.monitor_weight_outlined, const Color(0xFF81C784), screenWidth),
        _buildStatCard('23.0', 'Gula Darah', Icons.bloodtype_outlined, const Color(0xFF4DB6AC), screenWidth),
        _buildStatCard('135 mmHg', 'Sistole', Icons.arrow_upward_rounded, const Color(0xFF42A5F5), screenWidth),
        _buildStatCard('85 mmHg', 'Diastole', Icons.arrow_downward_rounded, const Color(0xFF26C6DA), screenWidth),
      ],
    );
  }

  Widget _buildRemainingStatsGrid(double screenWidth) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: getStatGridColumns(screenWidth),
      childAspectRatio: getStatCardAspectRatio(screenWidth),
      mainAxisSpacing: screenWidth >= 600 ? 18 : 16,
      crossAxisSpacing: screenWidth >= 600 ? 18 : 16,
      children: [
        _buildStatCard('168 cm', 'Tinggi Badan', Icons.height_outlined, const Color(0xFF67B09F), screenWidth),
        _buildStatCard('36.5 °C', 'Suhu Tubuh', Icons.thermostat_outlined, const Color(0xFF66BB6A), screenWidth),
        _buildStatCard('18 x/menit', 'Laju Pernapasan', Icons.air, const Color(0xFF9CCC65), screenWidth),
        _buildStatCard('98 %', 'Saturasi Oksigen', Icons.opacity_outlined, const Color(0xFF7986CB), screenWidth),
        _buildStatCard('72 bpm', 'Denyut Nadi', Icons.monitor_heart_outlined, const Color(0xFFEF5350), screenWidth),
        _buildStatCard('80 cm', 'Lingkar Perut', Icons.accessibility_new_outlined, const Color(0xFFFFB300), screenWidth),
      ],
    );
  }
  
  Widget _buildStatCard(String value, String label, IconData icon, Color color, double screenWidth) {
    return Container(
      constraints: const BoxConstraints(minHeight: 120),
      padding: EdgeInsets.all(screenWidth >= 600 ? 20 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: getStatIconSize(screenWidth)),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: getStatValueFontSize(screenWidth),
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: screenWidth >= 600 ? 13 : 12,
              color: Colors.black.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDnaOverviewCard(double screenWidth) {
    final double titleSize = screenWidth >= 600 ? 22 : 20;
    final double textSize = screenWidth >= 600 ? 16 : 14;
    final double iconSize = screenWidth >= 600 ? 48 : 40;

    return Container(
      padding: EdgeInsets.all(screenWidth >= 600 ? 28 : 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2C7D67), Color(0xFF67B09F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2C7D67).withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Laporan DNA Anda',
                  style: GoogleFonts.poppins(
                    fontSize: titleSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Dapatkan wawasan genetik untuk hidup lebih sehat.',
                  style: GoogleFonts.poppins(
                    fontSize: textSize,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.science_outlined,
              color: Colors.white,
              size: iconSize,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildProfileMenu(BuildContext context, double screenWidth) {
    return Column(
      children: [
        _buildMenuItem(context, Icons.account_circle_outlined, 'Pengaturan Akun', () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const EditProfilePage()),
          );
          _fetchUserData();
        }),
        const Divider(height: 24, color: Color(0xFFE0E0E0)),
        
        _buildMenuItem(context, Icons.history_outlined, 'Riwayat Medis', () async {
          final prefs = await SharedPreferences.getInstance();
          final idPasienStr = prefs.getString('idPasien');
          final int? idPasienFromPrefs = idPasienStr != null ? int.tryParse(idPasienStr) : null;

          if (idPasienFromPrefs != null) {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => EMRDetailPage(pasienId: idPasienFromPrefs),
              ),
            );
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Gagal ambil data pasien. Harap login ulang."),
                ),
              );
            }
          }
        }),
        const Divider(height: 24, color: Color(0xFFE0E0E0)),
        
        _buildMenuItem(context, Icons.family_restroom_outlined, 'Keluarga & Relasi', () {
          // Future implementation
        }),
        const Divider(height: 24, color: Color(0xFFE0E0E0)),
        
        _buildMenuItem(context, Icons.lock_outlined, 'Privasi & Keamanan', () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const PrivacySecurityPage()),
          );
        }),
        const Divider(height: 24, color: Color(0xFFE0E0E0)),
        
        _buildMenuItem(context, Icons.call_outlined, 'Kontak Darurat', () {
          // Future implementation
        }),
        const Divider(height: 24, color: Color(0xFFE0E0E0)),
        
        _buildMenuItem(context, Icons.help_outline, 'Pusat Bantuan', () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const PusatBantuan()),
          );
        }),
        const Divider(height: 24, color: Color(0xFFE0E0E0)),
      ],
    );
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double iconPadding = screenWidth >= 600 ? 10 : 8;
    final double menuFontSize = screenWidth >= 600 ? 18 : 16;
    final double menuIconSize = screenWidth >= 600 ? 26 : 24;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(iconPadding),
              decoration: BoxDecoration(
                color: const Color(0xFF2C7D67).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: const Color(0xFF2C7D67), size: menuIconSize),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: menuFontSize,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Color(0xFFB0BEC5), size: 16),
          ],
        ),
      ),
    );
  }
  
  Widget _buildGradientButton({
    required VoidCallback onPressed,
    required String label,
    required IconData icon,
  }) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double buttonFontSize = screenWidth >= 600 ? 20 : 18;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFB71C1C), Color(0xFFD32F2F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFB71C1C).withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 24, color: Colors.white),
                const SizedBox(width: 16),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: buttonFontSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
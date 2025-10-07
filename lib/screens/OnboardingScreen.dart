import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lottie/lottie.dart'; 
import 'dart:async'; // <--- Wajib untuk Timer
// Ganti dengan path ke halaman register Anda
import 'package:primahealthy/screens/register_screen.dart'; 

// --- KONSTANTA WARNA SESUAI TEMA HIJAU ANDA ---
class OnboardingColors {
  static const Color primary = Color(0xFF2C7D67); 
  static const Color accentLight = Color(0xFF67B09F);
  static const Color textDark = Color(0xFF212121);
  static const Color textLight = Color(0xFF757575);
  static const Color backgroundLight = Color(0xFFF7F9FC); 
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  
  // Variabel untuk Auto-Scroll
  late Timer _timer;
  final int _scrollDuration = 4; // Scroll setiap 4 detik

  // Data Onboarding - Diubah menjadi 5 item
  final List<Map<String, dynamic>> _onboardingData = [
    {
      'title': 'Pesan Layanan Kesehatan Cepat',
      'subtitle': 'Temukan dan pesan jadwal konsultasi dengan dokter terbaik hanya dalam beberapa ketukan.',
      'animation_path': 'assets/animations/Doctor.json', 
    },
    {
      'title': 'Lihat E-Katalog Terbaru',
      'subtitle': 'Jelajahi berbagai produk dan penawaran spesial klinik kami dengan mudah.',
      'animation_path': 'assets/animations/Catalog.json', 
    },
    {
      'title': 'Akses Riwayat dan Profil',
      'subtitle': 'Semua riwayat kunjungan dan data diri Anda tersimpan aman dan dapat diakses kapan saja.',
      'animation_path': 'assets/animations/History.json', 
    },
    {
      'title': 'Tersedia Layanan Telekonsultasi',
      'subtitle': 'Dapatkan saran medis dari rumah melalui layanan konsultasi jarak jauh yang terpercaya.',
      'animation_path': 'assets/animations/Tele.json', // Ganti dengan path Lottie yang relevan
    },
    {
      'title': 'Pembayaran Mudah dan Aman',
      'subtitle': 'Selesaikan pembayaran layanan dan produk Anda dengan berbagai metode yang aman.',
      'animation_path': 'assets/animations/Payment.json', // Ganti dengan path Lottie yang relevan
    },
  ];

  @override
  void initState() {
    super.initState();
    _startTimer(); // Mulai timer saat widget dibuat
  }

  @override
  void dispose() {
    _stopTimer(); // Hentikan timer saat widget dihancurkan
    _pageController.dispose();
    super.dispose();
  }

  // Fungsi untuk memulai auto-scroll
  void _startTimer() {
    _timer = Timer.periodic(Duration(seconds: _scrollDuration), (timer) {
      if (!_pageController.hasClients) return;

      int nextPage = _currentPage + 1;
      
      // Jika sudah di halaman terakhir, kembali ke halaman pertama
      if (nextPage >= _onboardingData.length) {
        nextPage = 0; 
      }
      
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeIn,
      );
    });
  }
  
  // Fungsi untuk menghentikan auto-scroll
  void _stopTimer() {
    if (_timer.isActive) {
      _timer.cancel();
    }
  }

  void _onIntroEnd(BuildContext context) async {
    _stopTimer(); // Hentikan timer sebelum navigasi
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_finished', true);
    
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const RegisterScreen(), 
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OnboardingColors.backgroundLight, 
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              // NotificationListener: untuk mendeteksi interaksi user (scroll)
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  // Jika user mulai menggeser, hentikan timer
                  if (notification is ScrollStartNotification) {
                    _stopTimer();
                  } 
                  // Jika user selesai menggeser, mulai timer lagi
                  else if (notification is ScrollEndNotification) {
                    _startTimer();
                  }
                  return false;
                },
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _onboardingData.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                    // Timer akan otomatis di-reset/di-restart melalui ScrollEndNotification
                  },
                  itemBuilder: (context, index) => _OnboardingSlide(
                    data: _onboardingData[index],
                  ),
                ),
              ),
            ),
            
            // Indikator dan Tombol
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // Indikator Titik
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _onboardingData.length,
                      (index) => _buildDot(index: index),
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Tombol Utama
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [OnboardingColors.primary, OnboardingColors.accentLight],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: OnboardingColors.primary.withOpacity(0.3),
                            spreadRadius: 2,
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            if (_currentPage == _onboardingData.length - 1) {
                              _onIntroEnd(context); // Navigasi ke RegisterScreen
                            } else {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 400),
                                curve: Curves.easeIn,
                              );
                            }
                          },
                          borderRadius: BorderRadius.circular(15),
                          child: Center(
                            child: Text(
                              _currentPage == _onboardingData.length - 1 
                                  ? 'Mulai Sekarang' 
                                  : 'Lanjut',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDot({required int index}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(right: 5),
      height: 8,
      width: _currentPage == index ? 24 : 8,
      decoration: BoxDecoration(
        color: _currentPage == index ? OnboardingColors.primary : OnboardingColors.textLight.withOpacity(0.4),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  final Map<String, dynamic> data;

  const _OnboardingSlide({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Ilustrasi/Lottie Animation
          Lottie.asset(
            data['animation_path'] as String, 
            width: 250, 
            height: 250, 
            fit: BoxFit.contain,
            repeat: true,
          ),
          const SizedBox(height: 40),
          
          // Judul
          Text(
            data['title'] as String,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: OnboardingColors.textDark,
              height: 1.4
            ),
          ),
          const SizedBox(height: 16),
          
          // Subtitle/Deskripsi
          Text(
            data['subtitle'] as String,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: OnboardingColors.textLight,
            ),
          ),
        ],
      ),
    );
  }
}
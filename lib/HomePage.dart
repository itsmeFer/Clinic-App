import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:primahealthy/Article.dart';
import 'package:primahealthy/BarcodeScannerPage.dart';
import 'package:primahealthy/HealthAssessment.dart';
import 'package:primahealthy/dokter/EMRDetailPage.dart';
import 'package:primahealthy/lab/HasilLab.dart';
import 'package:primahealthy/profile/MyProfilePage.dart';
import 'dart:async';
import 'package:url_launcher/url_launcher.dart';
import 'package:primahealthy/dokter/LihatJadwal.dart';
import '../components/animated_search_field.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:primahealthy/E-Catalog.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// ✅ IMPORT PERSISTENT BOTTOM NAV BAR
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

// Responsive Helper Classes
class ResponsiveHelper {
  static ResponsiveConfig getConfig(double screenWidth) {
    if (screenWidth <= 320) {
      return ResponsiveConfig.extraSmall();
    } else if (screenWidth <= 360) {
      return ResponsiveConfig.small();
    } else if (screenWidth <= 414) {
      return ResponsiveConfig.medium();
    } else if (screenWidth <= 480) {
      return ResponsiveConfig.large();
    } else {
      return ResponsiveConfig.extraLarge();
    }
  }
}

class ResponsiveConfig {
  final double padding;
  final double cardSpacing;
  final double borderRadius;
  final double iconSize;
  final double titleSize;
  final double subtitleSize;
  final double buttonSize;
  final double imageHeight;
  final double cardWidth;
  final double cardHeight;

  ResponsiveConfig({
    required this.padding,
    required this.cardSpacing,
    required this.borderRadius,
    required this.iconSize,
    required this.titleSize,
    required this.subtitleSize,
    required this.buttonSize,
    required this.imageHeight,
    required this.cardWidth,
    required this.cardHeight,
  });

  factory ResponsiveConfig.extraSmall() => ResponsiveConfig(
    padding: 8.0, cardSpacing: 6.0, borderRadius: 12.0, iconSize: 18.0,
    titleSize: 11.0, subtitleSize: 8.0, buttonSize: 7.0, imageHeight: 70.0,
    cardWidth: 120.0, cardHeight: 160.0,
  );

  factory ResponsiveConfig.small() => ResponsiveConfig(
    padding: 10.0, cardSpacing: 8.0, borderRadius: 14.0, iconSize: 20.0,
    titleSize: 12.0, subtitleSize: 9.0, buttonSize: 8.0, imageHeight: 80.0,
    cardWidth: 135.0, cardHeight: 170.0,
  );

  factory ResponsiveConfig.medium() => ResponsiveConfig(
    padding: 12.0, cardSpacing: 10.0, borderRadius: 16.0, iconSize: 24.0,
    titleSize: 14.0, subtitleSize: 11.0, buttonSize: 9.0, imageHeight: 90.0,
    cardWidth: 155.0, cardHeight: 185.0,
  );

  factory ResponsiveConfig.large() => ResponsiveConfig(
    padding: 14.0, cardSpacing: 12.0, borderRadius: 18.0, iconSize: 26.0,
    titleSize: 16.0, subtitleSize: 12.0, buttonSize: 10.0, imageHeight: 100.0,
    cardWidth: 170.0, cardHeight: 200.0,
  );

  factory ResponsiveConfig.extraLarge() => ResponsiveConfig(
    padding: 16.0, cardSpacing: 14.0, borderRadius: 20.0, iconSize: 28.0,
    titleSize: 18.0, subtitleSize: 13.0, buttonSize: 11.0, imageHeight: 110.0,
    cardWidth: 190.0, cardHeight: 220.0,
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  int? idPasien;
  List<Map<String, dynamic>> _doctors = [];
  bool _isLoadingDoctors = false;

  // Animation controllers untuk optimasi
  late AnimationController _fadeController;
  late AnimationController _slideController;
  
  final List<Map<String, dynamic>> _mainFeatures = [
    {
      'iconPath': 'assets/icons/medical_record.png',
      'name': 'Riwayat Kunjungan',
      'color': const Color(0xFF4A90E2), // Blue
      'bgColor': const Color(0xFFE3F2FD),
    },
    {
      'iconPath': 'assets/icons/consultation.png', 
      'name': 'Konsultasi',
      'color': const Color(0xFF2C7D67), // Green
      'bgColor': const Color(0xFFE8F5E8),
    },
    {
      'iconPath': 'assets/icons/lab_result.png',
      'name': 'Hasil Lab',
      'color': const Color(0xFFFF6B6B), // Red
      'bgColor': const Color(0xFFFFEBEE),
    },
    {
      'iconPath': 'assets/icons/more.png',
      'name': 'More',
      'color': const Color(0xFF9C27B0), // Purple
      'bgColor': const Color(0xFFF3E5F5),
    },
  ];

  final List<Map<String, dynamic>> _allFeatures = [
    {
      'iconPath': 'assets/icons/medical_record.png',
      'name': 'Riwayat Kunjungan',
      'color': const Color(0xFF4A90E2),
      'bgColor': const Color(0xFFE3F2FD),
    },
    {
      'iconPath': 'assets/icons/consultation.png',
      'name': 'Konsultasi',
      'color': const Color(0xFF2C7D67),
      'bgColor': const Color(0xFFE8F5E8),
    },
    {
      'iconPath': 'assets/icons/lab_result.png',
      'name': 'Hasil Lab',
      'color': const Color(0xFFFF6B6B),
      'bgColor': const Color(0xFFFFEBEE),
    },
    {
      'iconPath': 'assets/icons/shop.png',
      'name': 'Toko',
      'color': const Color(0xFFFF9800),
      'bgColor': const Color(0xFFFFF3E0),
    },
    {
      'iconPath': 'assets/icons/health_assessment.png',
      'name': 'Health Assessment',
      'color': const Color(0xFF8BC34A),
      'bgColor': const Color(0xFFF1F8E9),
    },
    {
      'iconPath': 'assets/icons/article.png',
      'name': 'Artikel',
      'color': const Color(0xFF00BCD4),
      'bgColor': const Color(0xFFE0F7FA),
    },
    {
      'iconPath': 'assets/icons/media_library.png',
      'name': 'Media Library',
      'color': const Color(0xFF9C27B0),
      'bgColor': const Color(0xFFF3E5F5),
    },
    {
      'iconPath': 'assets/icons/health_tracker.png',
      'name': 'Health Tracker',
      'color': const Color(0xFFE91E63),
      'bgColor': const Color(0xFFFCE4EC),
    },
    {
      'iconPath': 'assets/icons/lab_examination.png',
      'name': 'Lab Examination',
      'color': const Color(0xFF673AB7),
      'bgColor': const Color(0xFFEDE7F6),
    },
  ];

  final List<String> _promoBanners = [
    'https://lua.co.id/wp-content/uploads/2020/02/Backdrop-Kemenkes-01.jpg',
    'https://marketplace.canva.com/EAGpXfombiY/1/0/1600w/canva-spanduk-ucapan-selamat-hari-bidan-nasional-ilustratif-modern-biru-muda-dan-putih-7MICg7A4XmQ.jpg',
    'https://marketplace.canva.com/EAGweTqOjN8/1/0/800w/canva-biru-kuning-ilustrasi-pemeriksaan-kesehatan-spanduk-9iJ8ol18hLA.jpg',
  ];

  final List<Map<String, String>> _podcastVideos = [
    {
      'title': 'The Stress Expert: Your Brain is Like a Phone Battery! (9 Ways to Instantly Recharge)',
      'thumbnail': 'https://i.ytimg.com/vi/9EqrUK7ghho/hqdefault.jpg',
      'url': 'https://www.youtube.com/watch?v=9EqrUK7ghho',
    },
    {
      'title': 'Healthy Canadians Podcast: Talking About Health',
      'thumbnail': 'https://i.ytimg.com/vi/R48Kf9HlMeo/hqdefault.jpg',
      'url': 'https://www.youtube.com/watch?v=R48Kf9HlMeo',
    },
    {
      'title': 'On Nutrition Podcast',
      'thumbnail': 'https://i.ytimg.com/vi/73J_PTTNRDE/hqdefault.jpg',
      'url': 'https://www.youtube.com/watch?v=73J_PTTNRDE',
    },
    {
      'title': 'Navigating health\'s biggest questions | Health Compass Podcast',
      'thumbnail': 'https://i.ytimg.com/vi/SpDdR9iU_LI/hqdefault.jpg',
      'url': 'https://www.youtube.com/watch?v=SpDdR9iU_LI',
    },
    {
      'title': 'I Listened to 18,000 Health Podcasts, Here\'s the Top 18 Tips',
      'thumbnail': 'https://i.ytimg.com/vi/pt131kJtbrQ/hqdefault.jpg',
      'url': 'https://www.youtube.com/watch?v=pt131kJtbrQ',
    },
  ];

  final List<Map<String, String>> _healthArticles = [
    {
      'title': 'Kebiasaan yang Tidak Disadari Dapat Merusak Mata',
      'description': 'Pelajari kebiasaan sehari-hari yang tanpa disadari dapat membahayakan kesehatan mata Anda.',
      'image': 'https://kemkes.go.id/app_asset/image_content/175332152368819033664526.49740847.png',
      'date': '17 Sep 2024',
      'url': 'https://kemkes.go.id/id/kebiasaan-yang-tidak-disadari-dapat-merusak-mata',
    },
    {
      'title': 'Depresi Bisa Diatasi, Bunuh Diri Bisa Dicegah: Pemerintah Hadir Lewat healing119.id',
      'description': 'Kenali tanda-tanda depresi dan ketahui bagaimana cara mendapatkan bantuan profesional.',
      'image': 'https://kemkes.go.id/app_asset/image_content/1754052968688cb9682490f4.09536048.png',
      'date': '15 Sep 2024',
      'url': 'https://kemkes.go.id/id/Depresi%20Bisa%20Diatasi,%20Bunuh%20Diri%20Bisa%20Dicegah:%20Pemerintah%20Hadir%20Lewat%20healing119.id',
    },
    {
      'title': '5 Tips Menjaga Kesehatan Balita yang Sering Dianggap Sepele tapi Penting',
      'description': 'Tips praktis untuk orang tua dalam menjaga kesehatan anak balita dengan cara yang mudah.',
      'image': 'https://kemkes.go.id/app_asset/image_content/1746782777681dca3965b979.04277915.png',
      'date': '12 Sep 2024',
      'url': 'https://kemkes.go.id/id/5-tips-menjaga-kesehatan-balita-yang-sering-dianggap-sepele-tapi-penting',
    },
    {
      'title': '5 Latihan Sederhana untuk Kesehatan Jantung',
      'description': 'Olahraga ringan yang dapat dilakukan di rumah untuk menjaga kesehatan jantung Anda.',
      'image': 'https://kemkes.go.id/app_asset/image_content/166537241863439102822591.79968505.jpg',
      'date': '10 Sep 2024',
      'url': 'https://kemkes.go.id/id/germas-gerakan-masyarakat-hidup-sehat',
    },
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controllers
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    
    _startAutoScroll();
    _searchFocusNode.addListener(_onFocusChange);
    _loadIdPasien();
    _fetchDoctors();
    
    // Start animations
    _fadeController.forward();
    _slideController.forward();
  }

  Future<void> _fetchDoctors() async {
    setState(() => _isLoadingDoctors = true);

    try {
      final response = await http.get(
        Uri.parse('https://admin.royal-klinik.cloud/api/getDataTenagaMedis'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) {
          setState(() {
            _doctors = List<Map<String, dynamic>>.from(data);
            _isLoadingDoctors = false;
          });
        }
      }
    } catch (e) {
      setState(() => _isLoadingDoctors = false);
    }
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 10), (Timer timer) {
      if (_pageController.hasClients) {
        _currentPage = (_currentPage + 1) % _promoBanners.length;
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _onFocusChange() => setState(() {});

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    _searchFocusNode.removeListener(_onFocusChange);
    _searchFocusNode.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }

  Future<void> _loadIdPasien() async {
    final prefs = await SharedPreferences.getInstance();
    final idPasienStr = prefs.getString('idPasien');
    setState(() {
      idPasien = idPasienStr != null ? int.tryParse(idPasienStr) : null;
    });
  }

  Future<void> _scanBarcode() async {
    try {
      final String? barcodeScanRes = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const BarcodeScannerPage()),
      );

      if (!mounted) return;

      if (barcodeScanRes != null && barcodeScanRes != '-1') {
        _showScanResult(barcodeScanRes);
      } else {
        _showScanResult('Pemindaian Dibatalkan');
      }
    } catch (e) {
      _showScanResult('Error: $e');
    }
  }

  void _showScanResult(String result) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Hasil Pemindaian Barcode',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
          content: Text(result),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double screenWidth = constraints.maxWidth;
        ResponsiveConfig config = ResponsiveHelper.getConfig(screenWidth);
        double horizontalPadding = config.padding;

        return Scaffold(
          backgroundColor: const Color(0xFFF7F9FC),
          appBar: _buildOptimizedAppBar(config),
          body: FadeTransition(
            opacity: _fadeController,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.all(horizontalPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AnimatedSearchField(),
                    SizedBox(height: config.padding * 2),
                    _buildMainFeatures(config),
                    SizedBox(height: config.padding * 2),
                    _buildSectionHeader('Health Assessment', 'Yuk, kenali kondisi kesehatanmu lebih dalam.'),
                    SizedBox(height: config.padding),
                    _buildHealthAssessmentSection(config),
                    SizedBox(height: config.padding * 2),
                    _buildPromoBanner(config),
                    SizedBox(height: config.padding * 2),
                    _buildConsultationSection(config),
                    SizedBox(height: config.padding * 2),
                    _buildDnaReportSection(),
                    SizedBox(height: config.padding * 2),
                    _buildArticleSection(),
                    SizedBox(height: config.padding * 2),
                    _buildPodcastSection(),
                    SizedBox(height: config.padding * 2),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildOptimizedAppBar(ResponsiveConfig config) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      shadowColor: Colors.grey.withOpacity(0.1),
      title: Row(
        children: [
          Image.asset('assets/images/logo.png', height: config.iconSize + 6),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'Royal Clinic',
              style: GoogleFonts.poppins(
                fontSize: config.titleSize,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2C7D67),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      actions: [
        _buildAppBarAction(Icons.notifications_none, () {}, config),
        _buildAppBarAction(Icons.qr_code_scanner_outlined, _scanBarcode, config),
        _buildAppBarAction(Icons.person_outline, () {
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: const MyProfilePage(),
            withNavBar: true,
            pageTransitionAnimation: PageTransitionAnimation.cupertino,
          );
        }, config),
        SizedBox(width: config.padding * 0.5),
      ],
    );
  }

  Widget _buildAppBarAction(IconData icon, VoidCallback onPressed, ResponsiveConfig config) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, color: const Color(0xFF5A6F7B), size: config.iconSize),
      padding: EdgeInsets.all(config.padding * 0.8),
      constraints: const BoxConstraints(),
    );
  }

  Widget _buildMainFeatures(ResponsiveConfig config) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double availableWidth = constraints.maxWidth;
        double spacing = config.cardSpacing;
        double itemWidth = (availableWidth - (3 * spacing)) / 4;
        itemWidth = itemWidth.clamp(config.cardWidth * 0.5, config.cardWidth * 0.8);

        return SizedBox(
          height: config.cardHeight * 0.7,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _mainFeatures.map((feature) {
              return SizedBox(
                width: itemWidth,
                child: _buildFeatureItem(
                  feature['iconPath'] as String,
                  feature['name'] as String,
                  feature['color'] as Color,
                  feature['bgColor'] as Color,
                  () => _handleFeatureTap(feature['name']),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Future<void> _handleFeatureTap(String featureName) async {
    switch (featureName) {
      case 'Riwayat Kunjungan':
        if (idPasien != null) {
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: EMRDetailPage(pasienId: idPasien!),
            withNavBar: true,
            pageTransitionAnimation: PageTransitionAnimation.cupertino,
          );
        }
        break;
      case 'More':
        _showAllFeaturesModal();
        break;
      case 'Konsultasi':
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: const LihatJadwalPage(),
          withNavBar: true,
          pageTransitionAnimation: PageTransitionAnimation.cupertino,
        );
        break;
      case 'Hasil Lab':
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: const Hasillab(),
          withNavBar: true,
          pageTransitionAnimation: PageTransitionAnimation.cupertino,
        );
        break;
    }
  }

  Widget _buildFeatureItem(String iconPath, String text, Color iconColor, Color bgColor, VoidCallback onTap) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double screenWidth = MediaQuery.of(context).size.width;
        ResponsiveConfig config = ResponsiveHelper.getConfig(screenWidth);

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(config.borderRadius),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    // Background container
                    Container(
                      width: config.iconSize + (config.padding * 2.4),
                      height: config.iconSize + (config.padding * 2.4),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(config.borderRadius),
                        boxShadow: [
                          BoxShadow(
                            color: iconColor.withOpacity(0.15),
                            offset: const Offset(0, 4),
                            blurRadius: 8,
                            spreadRadius: 0,
                          ),
                          BoxShadow(
                            color: Colors.white.withOpacity(0.8),
                            offset: const Offset(-2, -2),
                            blurRadius: 6,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                    ),
                    // Floating icon positioned above background
                    Positioned(
                      bottom: -config.padding * 1.0,
                      right: -config.padding * 1.0,
                      child: Image.asset(
                        iconPath,
                        width: config.iconSize * 2.2, // Perbesar icon jauh lebih besar
                        height: config.iconSize * 2.2,
                        errorBuilder: (context, error, stackTrace) {
                          // Fallback to Icons if image fails to load
                          IconData fallbackIcon = Icons.medical_services;
                          if (text.contains('Riwayat')) fallbackIcon = Icons.history;
                          if (text.contains('Konsultasi')) fallbackIcon = Icons.chat;
                          if (text.contains('Lab')) fallbackIcon = Icons.science;
                          if (text.contains('More')) fallbackIcon = Icons.more_horiz;
                          
                          return Icon(
                            fallbackIcon,
                            color: iconColor,
                            size: config.iconSize * 2.2,
                          );
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: config.padding * 1.2), // Tambah spacing karena icon lebih besar
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: config.buttonSize + 1,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                    height: 1.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHealthAssessmentSection(ResponsiveConfig config) {
    return SizedBox(
      height: config.cardHeight + 20,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 2),
        itemCount: 3,
        separatorBuilder: (context, index) => SizedBox(width: config.cardSpacing),
        itemBuilder: (context, index) {
          final items = [
            {
              'color1': const Color(0xFFE57373),
              'color2': const Color(0xFFEF9A9A),
              'title': 'Heart',
              'icon': Icons.favorite_rounded,
              'subtitle': 'Cek risiko penyakit jantung.',
            },
            {
              'color1': const Color(0xFF66BB6A),
              'color2': const Color(0xFFA5D6A7),
              'title': 'Diabetes',
              'icon': Icons.local_hospital_rounded,
              'subtitle': 'Deteksi dini diabetes.',
            },
            {
              'color1': const Color(0xFFBA68C8),
              'color2': const Color(0xFFE1BEE7),
              'title': 'Hypertension',
              'icon': Icons.monitor_heart_rounded,
              'subtitle': 'Ukur tekanan darahmu.',
            },
          ];
          return _buildHealthAssessmentCard(
            items[index]['color1'] as Color,
            items[index]['color2'] as Color,
            items[index]['title'] as String,
            items[index]['icon'] as IconData,
            items[index]['subtitle'] as String,
          );
        },
      ),
    );
  }

  Widget _buildHealthAssessmentCard(
    Color startColor, Color endColor, String title, IconData icon, String subtitle) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double screenWidth = MediaQuery.of(context).size.width;
        ResponsiveConfig config = ResponsiveHelper.getConfig(screenWidth);

        return Container(
          width: config.cardWidth,
          height: config.cardHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(config.borderRadius),
            gradient: LinearGradient(
              colors: [startColor, endColor, startColor.withOpacity(0.8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: const [0.0, 0.6, 1.0],
            ),
            boxShadow: [
              BoxShadow(
                color: startColor.withOpacity(0.2),
                spreadRadius: 0,
                blurRadius: config.padding,
                offset: Offset(0, config.padding * 0.5),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                PersistentNavBarNavigator.pushNewScreen(
                  context,
                  screen: const HealthAssessment(),
                  withNavBar: true,
                  pageTransitionAnimation: PageTransitionAnimation.cupertino,
                );
              },
              borderRadius: BorderRadius.circular(config.borderRadius),
              child: Padding(
                padding: EdgeInsets.all(config.padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.all(config.padding * 0.6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(config.borderRadius * 0.7),
                          ),
                          child: Icon(icon, color: Colors.white, size: config.iconSize),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: config.padding * 0.8,
                            vertical: config.padding * 0.4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(config.borderRadius),
                          ),
                          child: Text(
                            'Start',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: config.buttonSize,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: config.titleSize,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: config.padding * 0.4),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: config.subtitleSize,
                        color: Colors.white.withOpacity(0.85),
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPromoBanner(ResponsiveConfig config) {
    return SizedBox(
      height: config.cardHeight * 0.8,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _promoBanners.length,
            onPageChanged: (int page) => setState(() => _currentPage = page),
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(config.borderRadius),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 0,
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(config.borderRadius),
                  child: Image.network(
                    _promoBanners[index],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.image, size: 50, color: Colors.grey),
                      );
                    },
                  ),
                ),
              );
            },
          ),
          Positioned(
            bottom: 10,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _promoBanners.asMap().entries.map((entry) {
                return Container(
                  width: 8.0,
                  height: 8.0,
                  margin: const EdgeInsets.symmetric(horizontal: 4.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentPage == entry.key
                        ? const Color(0xFF2C7D67)
                        : Colors.grey.withOpacity(0.5),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsultationSection(ResponsiveConfig config) {
    return Column(
      children: [
        _buildSectionHeader(
          'Consultation',
          'Konsultasi langsung dengan dokter spesialis.',
          onViewAllPressed: () {
            PersistentNavBarNavigator.pushNewScreen(
              context,
              screen: const LihatJadwalPage(),
              withNavBar: true,
              pageTransitionAnimation: PageTransitionAnimation.cupertino,
            );
          },
        ),
        SizedBox(height: config.padding),
        _isLoadingDoctors
            ? SizedBox(
                height: config.cardHeight + 40,
                child: const Center(
                  child: CircularProgressIndicator(color: Color(0xFF2C7D67)),
                ),
              )
            : _doctors.isEmpty
                ? SizedBox(
                    height: config.cardHeight + 40,
                    child: Center(
                      child: Text(
                        'Tidak ada data dokter',
                        style: GoogleFonts.poppins(
                          color: Colors.grey,
                          fontSize: config.titleSize,
                        ),
                      ),
                    ),
                  )
                : SizedBox(
                    height: config.cardHeight + 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      itemCount: _doctors.length,
                      separatorBuilder: (context, index) =>
                          SizedBox(width: config.cardSpacing),
                      itemBuilder: (context, index) {
                        final doctor = _doctors[index];
                        return _buildDoctorCard(
                          doctor['name'] ?? 'Dokter',
                          doctor['specialty'] ?? 'Spesialis',
                          doctor['image_url'] ?? '',
                          (doctor['rating'] ?? 4).toDouble(),
                        );
                      },
                    ),
                  ),
      ],
    );
  }

  Widget _buildDoctorCard(String name, String specialty, String imageUrl, double rating) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double screenWidth = MediaQuery.of(context).size.width;
        ResponsiveConfig config = ResponsiveHelper.getConfig(screenWidth);
        double doctorCardWidth = config.cardWidth + 20;
        double doctorImageHeight = config.imageHeight + 15;

        return Container(
          width: doctorCardWidth,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(config.borderRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.08),
                spreadRadius: 0,
                blurRadius: config.padding,
                offset: Offset(0, config.padding * 0.3),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                PersistentNavBarNavigator.pushNewScreen(
                  context,
                  screen: const LihatJadwalPage(),
                  withNavBar: true,
                  pageTransitionAnimation: PageTransitionAnimation.cupertino,
                );
              },
              borderRadius: BorderRadius.circular(config.borderRadius),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(config.borderRadius),
                    ),
                    child: imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            height: doctorImageHeight,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                _buildDoctorPlaceholder(doctorImageHeight, config),
                          )
                        : _buildDoctorPlaceholder(doctorImageHeight, config),
                  ),
                  Padding(
                    padding: EdgeInsets.all(config.padding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: config.titleSize,
                            color: Colors.black87,
                            height: 1.1,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: config.padding * 0.3),
                        Text(
                          specialty,
                          style: GoogleFonts.poppins(
                            fontSize: config.subtitleSize,
                            color: const Color(0xFF7B8D9C),
                            height: 1.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: config.padding * 0.5),
                        Row(
                          children: [
                            Icon(
                              Icons.star,
                              color: Colors.amber[600],
                              size: config.iconSize * 0.7,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '$rating',
                              style: GoogleFonts.poppins(
                                fontSize: config.subtitleSize + 1,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              ' (120)',
                              style: GoogleFonts.poppins(
                                fontSize: config.buttonSize,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDoctorPlaceholder(double height, ResponsiveConfig config) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2C7D67), Color(0xFF67B09F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(
        Icons.person,
        size: config.iconSize + 20,
        color: Colors.white.withOpacity(0.8),
      ),
    );
  }

  void _showAllFeaturesModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        double screenWidth = MediaQuery.of(context).size.width;
        double screenHeight = MediaQuery.of(context).size.height;
        ResponsiveConfig config = ResponsiveHelper.getConfig(screenWidth);

        return Container(
          height: screenHeight * 0.75,
          decoration: BoxDecoration(
            color: const Color(0xFFF7F9FC),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(config.borderRadius + 8),
              topRight: Radius.circular(config.borderRadius + 8),
            ),
          ),
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.only(top: config.padding),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(config.padding * 1.5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'All Services',
                      style: GoogleFonts.poppins(
                        fontSize: config.titleSize + 6,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: const Color(0xFF7B8D9C),
                        size: config.iconSize,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: config.padding * 1.5),
                  child: GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: config.cardSpacing + 4,
                      mainAxisSpacing: config.cardSpacing + 4,
                      childAspectRatio: 1.2,
                    ),
                    itemCount: _allFeatures.length,
                    itemBuilder: (context, index) {
                      final feature = _allFeatures[index];
                      return _buildServiceCard(
                        feature['iconPath'] as String,
                        feature['name'] as String,
                        feature['color'] as Color,
                        feature['bgColor'] as Color,
                        () => _handleServiceTap(feature['name'] as String),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleServiceTap(String serviceName) {
    Navigator.pop(context);
    
    switch (serviceName) {
      case 'Artikel':
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: const ArticlePage(),
          withNavBar: true,
          pageTransitionAnimation: PageTransitionAnimation.cupertino,
        );
        break;
      case 'Health Assessment':
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: const HealthAssessment(),
          withNavBar: true,
          pageTransitionAnimation: PageTransitionAnimation.cupertino,
        );
        break;
      case 'Hasil Lab':
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: const Hasillab(),
          withNavBar: true,
          pageTransitionAnimation: PageTransitionAnimation.cupertino,
        );
        break;
      case 'Riwayat Kunjungan':
        if (idPasien != null) {
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: EMRDetailPage(pasienId: idPasien!),
            withNavBar: true,
            pageTransitionAnimation: PageTransitionAnimation.cupertino,
          );
        }
        break;
      case 'Toko':
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: const ECatalogPage(),
          withNavBar: true,
          pageTransitionAnimation: PageTransitionAnimation.cupertino,
        );
        break;
      case 'Konsultasi':
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: const LihatJadwalPage(),
          withNavBar: true,
          pageTransitionAnimation: PageTransitionAnimation.cupertino,
        );
        break;
    }
  }

  Widget _buildServiceCard(String iconPath, String text, Color iconColor, Color bgColor, VoidCallback onTap) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double screenWidth = MediaQuery.of(context).size.width;
        ResponsiveConfig config = ResponsiveHelper.getConfig(screenWidth);

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(config.borderRadius + 4),
            boxShadow: [
              BoxShadow(
                color: iconColor.withOpacity(0.1),
                spreadRadius: 0,
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(config.borderRadius + 4),
              child: Padding(
                padding: EdgeInsets.all(config.padding * 1.2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icon positioned directly in center without Stack
                    Image.asset(
                      iconPath,
                      width: config.iconSize * 1.8,
                      height: config.iconSize * 1.8,
                      errorBuilder: (context, error, stackTrace) {
                        // Fallback to Icons if image fails to load
                        IconData fallbackIcon = Icons.medical_services;
                        if (text.contains('Riwayat')) fallbackIcon = Icons.history;
                        if (text.contains('Konsultasi')) fallbackIcon = Icons.chat;
                        if (text.contains('Lab')) fallbackIcon = Icons.science;
                        if (text.contains('Artikel')) fallbackIcon = Icons.article;
                        if (text.contains('Toko')) fallbackIcon = Icons.shopping_bag;
                        if (text.contains('Health')) fallbackIcon = Icons.health_and_safety;
                        if (text.contains('Media')) fallbackIcon = Icons.photo_library;
                        if (text.contains('Tracker')) fallbackIcon = Icons.track_changes;
                        
                        return Icon(
                          fallbackIcon,
                          color: iconColor,
                          size: config.iconSize * 1.8,
                        );
                      },
                    ),
                    SizedBox(height: config.padding), // Spacing normal
                    Text(
                      text,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: config.titleSize - 1,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildArticleSection() {
    return Column(
      children: [
        _buildSectionHeader(
          'Artikel Kesehatan',
          'Dapatkan info terbaru tentang gaya hidup sehat.',
          onViewAllPressed: () {
            PersistentNavBarNavigator.pushNewScreen(
              context,
              screen: const ArticlePage(),
              withNavBar: true,
              pageTransitionAnimation: PageTransitionAnimation.cupertino,
            );
          },
        ),
        const SizedBox(height: 12),
        _buildArticleList(),
      ],
    );
  }

  Widget _buildArticleList() {
    return LayoutBuilder(
      builder: (context, constraints) {
        double screenWidth = MediaQuery.of(context).size.width;
        ResponsiveConfig config = ResponsiveHelper.getConfig(screenWidth);

        return SizedBox(
          height: config.cardHeight + 80, // Tambah tinggi untuk deskripsi
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 2),
            itemCount: _healthArticles.length,
            itemBuilder: (context, index) {
              final article = _healthArticles[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ArticlePage()),
                  );
                },
                child: ArticleCard(
                  title: article['title']!,
                  description: article['description']!,
                  imageUrl: article['image']!,
                  date: article['date']!,
                  url: article['url']!,
                ),
              );
            },
            separatorBuilder: (context, index) => SizedBox(width: config.cardSpacing),
          ),
        );
      },
    );
  }

  Widget _buildPodcastSection() {
    return Column(
      children: [
        _buildSectionHeader(
          'Latest Podcast',
          'Dengarkan episode terbaru dari ahli kesehatan.',
        ),
        const SizedBox(height: 12),
        _buildPodcastList(),
      ],
    );
  }

  Widget _buildPodcastList() {
    return LayoutBuilder(
      builder: (context, constraints) {
        double screenWidth = MediaQuery.of(context).size.width;
        ResponsiveConfig config = ResponsiveHelper.getConfig(screenWidth);

        return SizedBox(
          height: config.cardHeight * 0.6,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 2),
            itemCount: _podcastVideos.length,
            itemBuilder: (context, index) {
              final video = _podcastVideos[index];
              return _buildPodcastCard(
                video['title']!,
                video['thumbnail']!,
                video['url']!,
              );
            },
            separatorBuilder: (context, index) => SizedBox(width: config.cardSpacing),
          ),
        );
      },
    );
  }

  Widget _buildPodcastCard(String title, String thumbnail, String url) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double screenWidth = MediaQuery.of(context).size.width;
        ResponsiveConfig config = ResponsiveHelper.getConfig(screenWidth);
        double podcastCardWidth = (config.cardWidth * 1.8).clamp(200.0, 320.0);

        return Container(
          width: podcastCardWidth,
          padding: EdgeInsets.all(config.padding),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(config.borderRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 0,
                blurRadius: config.padding,
                offset: Offset(0, config.padding * 0.3),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(config.borderRadius * 0.6),
                child: Image.network(
                  thumbnail,
                  width: config.imageHeight,
                  height: config.imageHeight * 0.7,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: config.imageHeight,
                      height: config.imageHeight * 0.7,
                      color: Colors.grey[300],
                      child: Icon(Icons.image, size: config.iconSize, color: Colors.grey),
                    );
                  },
                ),
              ),
              SizedBox(width: config.padding),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: config.subtitleSize + 1,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: config.padding * 0.3),
                    GestureDetector(
                      onTap: () => _launchURL(url),
                      child: Text(
                        'Play Episode',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF2C7D67),
                          fontWeight: FontWeight.w600,
                          fontSize: config.subtitleSize,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, String subtitle, {VoidCallback? onViewAllPressed}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double screenWidth = MediaQuery.of(context).size.width;
        ResponsiveConfig config = ResponsiveHelper.getConfig(screenWidth);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: config.titleSize + 2,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                if (onViewAllPressed != null)
                  TextButton(
                    onPressed: onViewAllPressed,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: config.padding),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'View All',
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF2C7D67),
                        fontWeight: FontWeight.w600,
                        fontSize: config.titleSize,
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                subtitle,
                style: GoogleFonts.poppins(
                  fontSize: config.subtitleSize + 1,
                  color: const Color(0xFF7B8D9C),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDnaReportSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        double screenWidth = MediaQuery.of(context).size.width;
        ResponsiveConfig config = ResponsiveHelper.getConfig(screenWidth);

        return Column(
          children: [
            _buildSectionHeader('DNA Report', 'Dapatkan wawasan kesehatan personal Anda.'),
            SizedBox(height: config.padding * 1.5),
            Container(
              padding: EdgeInsets.all(config.padding),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(config.borderRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 0,
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Temukan Cetak Biru Genetik Anda',
                    style: GoogleFonts.poppins(
                      fontSize: config.titleSize,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0D47A1),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Jelajahi profil genetik unik Anda untuk membuka wawasan tentang kesehatan, kebugaran, dan sifat-sifat turunan.',
                    style: GoogleFonts.poppins(
                      fontSize: config.subtitleSize + 1,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2C7D67),
                        padding: EdgeInsets.symmetric(
                          horizontal: config.padding * 1.5,
                          vertical: config.padding * 0.8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(config.borderRadius),
                        ),
                      ),
                      child: Text(
                        'Dapatkan Laporan DNA Saya',
                        style: GoogleFonts.poppins(
                          fontSize: config.titleSize,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

// Optimized Article Card
class ArticleCard extends StatelessWidget {
  final String title;
  final String description;
  final String imageUrl;
  final String date;
  final String url;

  const ArticleCard({
    Key? key,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.date,
    required this.url,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double screenWidth = MediaQuery.of(context).size.width;
        ResponsiveConfig config = ResponsiveHelper.getConfig(screenWidth);
        double articleCardWidth = config.cardWidth + 30; // Perbesar sedikit

        return Container(
          width: articleCardWidth,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(config.borderRadius + 2),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.12),
                spreadRadius: 0,
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () async {
                final Uri uri = Uri.parse(url);
                if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
                  throw 'Could not launch $url';
                }
              },
              borderRadius: BorderRadius.circular(config.borderRadius + 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image dengan aspect ratio yang konsisten
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(config.borderRadius + 2),
                    ),
                    child: AspectRatio(
                      aspectRatio: 16 / 9, // Konsisten aspect ratio
                      child: Image.network(
                        imageUrl,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: Icon(
                              Icons.article,
                              size: config.iconSize + 10,
                              color: Colors.grey,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  
                  // Content area dengan fixed height
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(config.padding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Date badge
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: config.padding * 0.6,
                              vertical: config.padding * 0.3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2C7D67).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(config.borderRadius * 0.5),
                            ),
                            child: Text(
                              date,
                              style: GoogleFonts.poppins(
                                fontSize: config.buttonSize,
                                color: const Color(0xFF2C7D67),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          
                          SizedBox(height: config.padding * 0.6),
                          
                          // Title
                          Text(
                            title,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: config.titleSize,
                              color: Colors.black87,
                              height: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          
                          SizedBox(height: config.padding * 0.4),
                          
                          // Description
                          Expanded(
                            child: Text(
                              description,
                              style: GoogleFonts.poppins(
                                fontSize: config.subtitleSize,
                                color: const Color(0xFF7B8D9C),
                                height: 1.3,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          
                          SizedBox(height: config.padding * 0.6),
                          
                          // CTA Button
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              vertical: config.padding * 0.6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2C7D67),
                              borderRadius: BorderRadius.circular(config.borderRadius),
                            ),
                            child: Text(
                              'Baca Selengkapnya',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: config.buttonSize + 1,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
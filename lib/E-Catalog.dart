import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';

// Custom HTTP Client
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

// --- WARNA & TEMA ---
class AppColors {
  static const Color primary = Color(0xFF2C7D67);
  static const Color primaryDark = Color(0xFF1A5A49);
  static const Color primaryLight = Color(0xFF4A9E88);
  
  static const Color background = Color(0xFFF8F9FA);
  static const Color card = Colors.white;
  
  static const Color priceRed = Color(0xFFE63946);
  static const Color priceOriginal = Color(0xFF9CA3AF);
  
  static const Color textDark = Color(0xFF1F2937);
  static const Color textMedium = Color(0xFF6B7280);
  static const Color textLight = Color(0xFF9CA3AF);
  
  static const Color whatsapp = Color(0xFF25D366);
  static const Color discountBg = Color(0xFFFF6B6B);
}

// --- RESPONSIVE UTILITY ---
class Responsive {
  static int gridColumns(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    if (width >= 1200) return 4;
    if (width >= 900) return 3;
    if (width >= 600) return 2;
    return 2;
  }

  static double cardAspectRatio(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    if (width >= 1200) return 0.70;
    if (width >= 900) return 0.68;
    if (width >= 600) return 0.65;
    if (width >= 400) return 0.62;
    if (width >= 360) return 0.60;
    return 0.58;
  }

  static EdgeInsets screenPadding(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    if (width >= 1200) return const EdgeInsets.all(24.0);
    if (width >= 800) return const EdgeInsets.all(16.0);
    if (width >= 360) return const EdgeInsets.all(12.0);
    return const EdgeInsets.all(10.0);
  }

  static double gridSpacing(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    if (width >= 800) return 14.0;
    if (width >= 360) return 10.0;
    return 8.0;
  }

  static double imageHeight(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    if (width >= 1200) return 160.0;
    if (width >= 900) return 140.0;
    if (width >= 600) return 120.0;
    if (width >= 400) return 105.0;
    if (width >= 360) return 95.0;
    return 85.0;
  }

  static double titleSize(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    if (width >= 800) return 15.0;
    if (width >= 400) return 13.5;
    return 12.5;
  }

  static double priceSize(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    if (width >= 800) return 18.0;
    if (width >= 400) return 16.5;
    return 15.5;
  }
}

class ECatalogPage extends StatefulWidget {
  const ECatalogPage({super.key});

  @override
  State<ECatalogPage> createState() => _ECatalogPageState();
}

class _ECatalogPageState extends State<ECatalogPage> {
  List<dynamic> catalogs = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    HttpOverrides.global = MyHttpOverrides();
    fetchCatalogs();
  }

  Future<void> fetchCatalogs() async {
    final url = Uri.parse("https://backend.royal-klinik.cloud/api/upload/catalogs");
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> fetchedCatalogs = (data['data']['catalogs'] as List?)
            ?.where((catalog) => catalog['status'] == 'published')
            .toList() ?? [];
        
        setState(() {
          catalogs = fetchedCatalogs;
          isLoading = false;
        });
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Gagal memuat katalog.\n${e.toString()}';
      });
    }
  }

  Future<void> _launchWhatsApp(String waLink) async {
    final Uri uri = Uri.parse(waLink);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Gagal membuka WhatsApp'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  String _formatRupiah(String? amountStr) {
    if (amountStr == null || amountStr.isEmpty) return 'Rp -';
    final double amount = double.tryParse(amountStr) ?? 0.0;
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );
    return formatter.format(amount).replaceAll('Rp', 'Rp ').trim();
  }

  String _stripHtml(String htmlString) {
    // Remove HTML tags
    String text = htmlString.replaceAll(RegExp(r'<[^>]*>'), '');
    // Decode HTML entities
    text = text
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");
    return text.trim();
  }

  void _showDetailDialog(Map<String, dynamic> catalog) {
    final descriptionText = _stripHtml(catalog['content'] ?? '');
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Image
              if (catalog['imageUrl'] != null)
                CachedNetworkImage(
                  imageUrl: catalog['imageUrl'],
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 220,
                    color: AppColors.background,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 220,
                    color: AppColors.background,
                    child: const Icon(Icons.image, size: 60),
                  ),
                ),
              
              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        catalog['title'] ?? 'Produk',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      
                      // Category Badge
                      if (catalog['category'] != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            catalog['category']['name'] ?? '',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      
                      // Price Section
                      Row(
  crossAxisAlignment: CrossAxisAlignment.center,
  children: [
    Flexible(  // ✅ Tambahkan Flexible
      child: Text(
        _formatRupiah(catalog['price_discount']),
        style: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.bold,
          color: AppColors.priceRed,
          letterSpacing: 0.5,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  ],
),
const SizedBox(height: 8),  // ✅ Pisahkan dengan SizedBox vertikal
if (catalog['price_original'] != catalog['price_discount'])
  Text(
    _formatRupiah(catalog['price_original']),
    style: const TextStyle(
      fontSize: 15,
      color: AppColors.priceOriginal,
      decoration: TextDecoration.lineThrough,
    ),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  ),
                      const SizedBox(height: 20),
                      
                      // Divider
                      Container(
                        height: 1,
                        color: Colors.grey.shade200,
                      ),
                      const SizedBox(height: 20),
                      
                      // Description Label
                      const Text(
                        'Deskripsi Produk',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      
                      // Description Text
                      Text(
                        descriptionText.isNotEmpty ? descriptionText : 'Tidak ada deskripsi.',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textMedium,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Action Button
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _launchWhatsApp(catalog['waLink'] ?? '');
                    },
                    icon: const Icon(Icons.chat_bubble_rounded, size: 20),
                    label: const Text(
                      'Pesan via WhatsApp',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.whatsapp,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      // Batasi text scale factor maksimal 1.3x (30% lebih besar dari default)
      data: MediaQuery.of(context).copyWith(
        textScaleFactor: MediaQuery.of(context).textScaleFactor.clamp(0.8, 1.3),
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
        title: const Text(
          "E-Katalog",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: _buildBody(),
    ));
  }

  Widget _buildBody() {
    if (isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3),
            SizedBox(height: 16),
            Text(
              "Memuat produk...",
              style: TextStyle(
                color: AppColors.textMedium,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.red),
              const SizedBox(height: 20),
              const Text(
                "Terjadi Kesalahan",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppColors.textMedium),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: fetchCatalogs,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (catalogs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.shopping_bag_outlined, size: 60, color: AppColors.primary),
            SizedBox(height: 20),
            Text("Belum ada produk", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            Text("Produk akan segera hadir", style: TextStyle(fontSize: 14, color: AppColors.textMedium)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: fetchCatalogs,
      color: AppColors.primary,
      child: GridView.builder(
        padding: Responsive.screenPadding(context),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: Responsive.gridColumns(context),
          crossAxisSpacing: Responsive.gridSpacing(context),
          mainAxisSpacing: Responsive.gridSpacing(context),
          childAspectRatio: Responsive.cardAspectRatio(context),
        ),
        itemCount: catalogs.length,
        itemBuilder: (context, index) {
          return _CatalogCard(
            catalog: catalogs[index],
            formatRupiah: _formatRupiah,
            onTap: () => _showDetailDialog(catalogs[index]),
            onWhatsAppPressed: _launchWhatsApp,
          );
        },
      ),
    );
  }
}

// --- WIDGET KARTU KATALOG ---
class _CatalogCard extends StatelessWidget {
  final Map<String, dynamic> catalog;
  final String Function(String?) formatRupiah;
  final VoidCallback onTap;
  final Future<void> Function(String) onWhatsAppPressed;

  const _CatalogCard({
    required this.catalog,
    required this.formatRupiah,
    required this.onTap,
    required this.onWhatsAppPressed,
  });

  int _calculateDiscountPercentage(String original, String discount) {
    final origPrice = double.tryParse(original) ?? 0.0;
    final discPrice = double.tryParse(discount) ?? 0.0;
    if (origPrice <= 0 || discPrice <= 0) return 0;
    return (((origPrice - discPrice) / origPrice) * 100).round();
  }

  @override
  Widget build(BuildContext context) {
    final String priceOriginal = catalog['price_original'] ?? '0.00';
    final String priceDiscount = catalog['price_discount'] ?? '0.00';
    final bool hasDiscount = priceOriginal != priceDiscount;
    final int discountPercent = hasDiscount ? _calculateDiscountPercentage(priceOriginal, priceDiscount) : 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Stack(
                  children: [
                    SizedBox(
                      height: Responsive.imageHeight(context),
                      width: double.infinity,
                      child: catalog['imageUrl'] != null
                          ? CachedNetworkImage(
                              imageUrl: catalog['imageUrl'],
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: AppColors.background,
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: AppColors.background,
                                child: const Icon(Icons.image_not_supported_rounded, size: 40),
                              ),
                            )
                          : Container(
                              color: AppColors.background,
                              child: const Icon(Icons.image_not_supported_rounded, size: 40),
                            ),
                    ),
                    
                    // Discount Badge
                    if (hasDiscount && discountPercent > 0)
                      Positioned(
                        top: 10,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.discountBg,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(20),
                              bottomLeft: Radius.circular(20),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.discountBg.withOpacity(0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.local_offer, color: Colors.white, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                '$discountPercent%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              
              // Content Section
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        catalog['title'] ?? "Nama Produk",
                        style: TextStyle(
                          fontSize: Responsive.titleSize(context),
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      
                      // Price Section - Fixed with Row + Flexible
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              formatRupiah(priceDiscount),
                              style: TextStyle(
                                fontSize: Responsive.priceSize(context),
                                fontWeight: FontWeight.w800,
                                color: AppColors.priceRed,
                                letterSpacing: 0.3,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      
                      // Original Price
                      if (hasDiscount)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  formatRupiah(priceOriginal),
                                  style: TextStyle(
                                    fontSize: Responsive.titleSize(context) - 1,
                                    color: AppColors.priceOriginal,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      
                      const Spacer(),
                      
                      // WhatsApp Button
                      SizedBox(
                        width: double.infinity,
                        height: 38,
                        child: ElevatedButton(
                          onPressed: () => onWhatsAppPressed(catalog['waLink'] ?? ''),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.whatsapp,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.chat_bubble_rounded, size: 16),
                              SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  "Pesan Sekarang",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.3,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
            ],
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:url_launcher/url_launcher.dart';

class PusatBantuan extends StatelessWidget {
  const PusatBantuan({Key? key}) : super(key: key);

  // Fungsi untuk membuka WhatsApp (tidak ada perubahan, sudah baik)
  void _openWhatsApp(BuildContext context) async {
    const String whatsappNumber = '+6281375383041';
    final String message = Uri.encodeComponent(
        "Halo, saya membutuhkan bantuan dari aplikasi Royal Clinic.");
    final Uri whatsappUrl =
        Uri.parse('https://wa.me/$whatsappNumber?text=$message');

    try {
      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    'Tidak dapat membuka WhatsApp. Pastikan aplikasi ter-install.')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Terjadi kesalahan: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F3F7),
      appBar: AppBar(
        title: Text(
          'Pusat Bantuan',
          style: GoogleFonts.poppins(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFF0F3F7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF5A6F7B)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      // Menggunakan LayoutBuilder untuk mendapatkan constraint dari parent
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Dapatkan lebar layar untuk penyesuaian
          final screenWidth = constraints.maxWidth;

          // Tentukan padding horizontal berdasarkan lebar layar
          final horizontalPadding = screenWidth * 0.08;

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 24.0,
            ),
            child: Center(
              // Center widget agar konten berada di tengah
              child: ConstrainedBox(
                // Batasi lebar maksimum konten agar tidak terlalu lebar di tablet/lanskap
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Buat ukuran Lottie dinamis, misal 60% dari lebar layar
                    Lottie.asset(
                      'assets/animations/CustomerServices.json',
                      width: screenWidth * 0.6,
                      height: screenWidth * 0.6,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Kami Siap Membantu Anda',
                      textAlign: TextAlign.center,
                      // Ukuran font sedikit disesuaikan untuk layar sangat kecil/besar
                      style: GoogleFonts.poppins(
                        fontSize: screenWidth < 360 ? 22 : 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Jika Anda memiliki pertanyaan atau kendala, jangan ragu untuk menghubungi tim support kami melalui WhatsApp.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: screenWidth < 360 ? 14 : 16,
                        color: Colors.black54,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 40),
                    _buildContactButton(context),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Widget tombol (tidak ada perubahan, sudah baik)
  Widget _buildContactButton(BuildContext context) {
    const Color primaryColor = Color(0xFF2C7D67);
    const Color secondaryColor = Color(0xFF67B09F);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryColor, secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openWhatsApp(context),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.support_agent, color: Colors.white),
                const SizedBox(width: 12),
                Text(
                  'Hubungi Tim Support',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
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
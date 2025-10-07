import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

// --- KONSTANTA GAYA (Konsisten dengan PusatBantuan dan Register Screen) ---
class AppColors {
  // Hijau Tua - Primary Color (Digunakan pada Register/Button)
  static const Color primary = Color(0xFF2C7D67);
  // Abu-abu Muda - Background Color dari Register Screen (F7F9FC)
  static const Color background = Color(0xFFF7F9FC);
  static const Color card = Colors.white;
  static const Color textPrimary = Colors.black87;
  // Abu-abu Menengah/Gelap - Digunakan untuk teks sekunder
  static const Color textSecondary = Color(0xFF616161);
  // Merah untuk aksi sensitif
  static const Color accentRed = Color(0xFFD32F2F);
  // Hijau Muda untuk Gradient (Diambil dari tombol Register)
  static const Color gradientLight = Color(0xFF67B09F);
  // Warna Icon Navigasi/Trailing (Diambil dari PusatBantuan: 5A6F7B)
  static const Color iconNavigation = Color(0xFF5A6F7B);
}

class AppTextStyles {
  static TextStyle headerTitle = GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary, // Diubah menjadi TextPrimary
  );
  static TextStyle sectionTitle = GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
    letterSpacing: 0.5,
  );
  static TextStyle listItemTitle = GoogleFonts.poppins(
    fontSize: 15,
    color: AppColors.textPrimary,
  );
}

// ------------------------------------------------------------------------

class PrivacySecurityPage extends StatefulWidget {
  const PrivacySecurityPage({super.key});

  @override
  State<PrivacySecurityPage> createState() => _PrivacySecurityPageState();
}

class _PrivacySecurityPageState extends State<PrivacySecurityPage> {
  bool _isBiometricEnabled = true; // State untuk Switch Biometrik

  // Fungsi untuk membuka URL
  void _launchURL(BuildContext context, String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tidak dapat membuka tautan.',
            style: GoogleFonts.poppins(color: AppColors.card),
          ),
          backgroundColor: AppColors.accentRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(10),
        ),
      );
    }
  }

  // Fungsi untuk menampilkan konfirmasi hapus akun
  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          backgroundColor: AppColors.card,
          title: Text(
            "Hapus Akun?",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          content: Text(
            "Anda yakin ingin menghapus akun ini secara permanen? Aksi ini tidak dapat dibatalkan.",
            style: GoogleFonts.poppins(color: AppColors.textSecondary),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                "Batal",
                style: GoogleFonts.poppins(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(
                "Hapus",
                style: GoogleFonts.poppins(color: AppColors.accentRed, fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                // TODO: Logika penghapusan akun
                Navigator.of(context).pop(); // Tutup dialog
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Aksi Hapus Akun berhasil dijalankan. (Simulasi)',
                      style: GoogleFonts.poppins(color: AppColors.card),
                    ),
                    backgroundColor: AppColors.primary,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    margin: const EdgeInsets.all(10),
                  ),
                );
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
      // Menggunakan warna background solid dari AppColors
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // App Bar mengikuti style PusatBantuan (transparan, elevation 0)
          AppBar(
            title: Text(
              "Privasi & Keamanan",
              style: AppTextStyles.headerTitle.copyWith(color: AppColors.textPrimary), // Warna teks hitam
            ),
            backgroundColor: AppColors.background, // Background transparan
            elevation: 0, // Tanpa bayangan
            foregroundColor: AppColors.iconNavigation, // Ikon panah menggunakan warna navigasi
            centerTitle: true,
          ),

          // List Konten
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              children: <Widget>[
                // ===============================
                // Bagian Kontrol Keamanan
                // ===============================
                _SectionTitle(title: "Keamanan Akun"),
                _GroupedCard(
                  children: [
                    _CustomListTile(
                      icon: Icons.lock_outline,
                      title: 'Ubah Kata Sandi',
                      onTap: () {
                        // TODO: Arahkan ke ChangePasswordPage
                      },
                    ),
                    _CustomSwitchListTile(
                      icon: Icons.fingerprint,
                      title: 'Aktifkan Biometrik (Sidik Jari/Wajah)',
                      value: _isBiometricEnabled,
                      onChanged: (value) {
                        setState(() {
                          _isBiometricEnabled = value;
                          // TODO: Simpan status ke Shared Preferences / secure storage
                        });
                      },
                    ),
                    _CustomListTile(
                      icon: Icons.devices_other,
                      title: 'Kelola Sesi Aktif',
                      isLast: true,
                      onTap: () {
                        // TODO: Arahkan ke ManageSessionsPage
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // ===============================
                // Bagian Kebijakan dan Informasi
                // ===============================
                _SectionTitle(title: "Kebijakan & Informasi"),
                _GroupedCard(
                  children: [
                    _CustomListTile(
                      icon: Icons.description_outlined,
                      title: 'Kebijakan Privasi',
                      trailingIcon: Icons.open_in_new,
                      onTap: () => _launchURL(context, "https://link-kebijakan-privasi-anda.com"),
                    ),
                    _CustomListTile(
                      icon: Icons.fact_check_outlined,
                      title: 'Syarat dan Ketentuan Layanan',
                      trailingIcon: Icons.open_in_new,
                      onTap: () => _launchURL(context, "https://link-syarat-layanan-anda.com"),
                    ),
                    _CustomListTile(
                      icon: Icons.code,
                      title: 'Lisensi Open Source',
                      trailingIcon: Icons.info_outline,
                      isLast: true,
                      onTap: () {
                        showLicensePage(context: context, applicationName: 'Prima Healthy EMR App');
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // ===============================
                // Bagian Sensitif (Paling Bawah)
                // ===============================
                _SectionTitle(title: "Manajemen Data"),
                _GroupedCard(
                  children: [
                    _CustomListTile(
                      icon: Icons.delete_forever,
                      title: 'Hapus Akun Permanen',
                      color: AppColors.accentRed, // Teks dan ikon berwarna merah
                      onTap: () => _showDeleteConfirmation(context),
                      isLast: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- WIDGET KOMPONEN BARU ---

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title.toUpperCase(),
        style: AppTextStyles.sectionTitle.copyWith(color: AppColors.primary),
      ),
    );
  }
}

class _GroupedCard extends StatelessWidget {
  final List<Widget> children;
  const _GroupedCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: children.asMap().entries.map((entry) {
          final index = entry.key;
          final widget = entry.value;
          final isLast = index == children.length - 1;

          bool shouldShowDivider = !isLast;
          // Logic untuk memastikan isLast di CustomListTile dan CustomSwitchListTile dihormati
          if (widget is _CustomListTile && widget.isLast) {
            shouldShowDivider = false;
          }

          return Column(
            children: [
              widget,
              if (shouldShowDivider)
                const Divider(
                  height: 0,
                  indent: 60,
                  thickness: 1.0,
                  color: Color(0xFFE0E0E0),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _CustomListTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final IconData trailingIcon;
  final Color color;
  final bool isLast;

  const _CustomListTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailingIcon = Icons.arrow_forward_ios,
    this.color = AppColors.primary,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    // Warna konten (ikon utama & teks merah)
    final contentColor = color == AppColors.accentRed ? AppColors.accentRed : AppColors.primary;
    final textColor = color == AppColors.accentRed ? AppColors.accentRed : AppColors.textPrimary;
    
    // Warna ikon trailing (panah/link) disamakan dengan warna ikon navigasi di PusatBantuan
    final trailingColor = AppColors.iconNavigation.withOpacity(0.8);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 18.0),
        child: Row(
          children: [
            Icon(icon, color: contentColor, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.listItemTitle.copyWith(color: textColor, fontWeight: FontWeight.w500),
              ),
            ),
            Icon(trailingIcon, color: trailingColor, size: 16),
          ],
        ),
      ),
    );
  }
}

class _CustomSwitchListTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _CustomSwitchListTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 18.0),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.listItemTitle.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: AppColors.primary,
              activeTrackColor: AppColors.primary.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }
}
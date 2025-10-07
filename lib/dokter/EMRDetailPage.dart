import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lottie/lottie.dart'; // Import Lottie
import 'package:primahealthy/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:primahealthy/components/animated_search_field.dart';

// --- KONSTANTA UNTUK GAYA & WARNA ---
class _AppColors {
  static const Color primary = Color(0xFF2C7D67);
  static const Color primaryLight = Color(0xFF67B09F);
  static const Color background = Color(0xFFF7F9FC);
  static const Color textPrimary = Colors.black87;
  static const Color textSecondary = Color(0xFF616161);
  static const Color white = Colors.white;
  static const Color accentf = Color(0xFFF9AA33);
}

class _AppTextStyles {
  static TextStyle appBarTitle = GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: _AppColors.white,
  );
  static TextStyle cardTitle = GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: _AppColors.textPrimary,
  );
  static TextStyle infoLabel = GoogleFonts.poppins(
    fontSize: 13,
    color: _AppColors.textSecondary,
    fontWeight: FontWeight.w500,
  );
  static TextStyle infoValue = GoogleFonts.poppins(
    fontSize: 14,
    color: _AppColors.textPrimary,
    fontWeight: FontWeight.w600,
  );
  static TextStyle dropdownLabel = GoogleFonts.poppins(
    fontSize: 14,
    color: _AppColors.textPrimary,
    fontWeight: FontWeight.w500,
  );
}

// --- HALAMAN UTAMA ---
class EMRDetailPage extends StatefulWidget {
  final int pasienId;

  const EMRDetailPage({super.key, required this.pasienId});

  @override
  State<EMRDetailPage> createState() => _EMRDetailPageState();
}

class _EMRDetailPageState extends State<EMRDetailPage>
    with SingleTickerProviderStateMixin {
  Map<String, List<Map<String, dynamic>>> _groupedEmr = {};
  List<String> _visitDates = [];

  bool _isLoading = true;
  String? _errorMessage;
  
  String? _selectedDate; 

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID', null).then((_) {
      _fetchEmrData();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('d MMM yyyy', 'id_ID').format(date);
    } catch (e) {
      return dateString;
    }
  }

  Future<void> _fetchEmrData() async {
    if (widget.pasienId <= 0) {
       setState(() {
          _isLoading = false;
          _errorMessage = "ID Pasien tidak valid. Harap periksa riwayat kunjungan Anda secara manual.";
        });
        return;
    }
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('authToken');
      if (token == null) throw Exception("Token tidak ditemukan. Harap login ulang.");

      final List<dynamic> rawEmrList =
          await ApiService().getAllEmrPasien(token, widget.pasienId);

      final List<Map<String, dynamic>> processedList = rawEmrList
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      processedList.sort((a, b) {
        final dateA = DateTime.tryParse(a['tanggal_kunjungan'] ?? '');
        final dateB = DateTime.tryParse(b['tanggal_kunjungan'] ?? '');
        if (dateA == null || dateB == null) return 0;
        return dateB.compareTo(dateA);
      });

      final Map<String, List<Map<String, dynamic>>> tempGroupedData = {};
      for (var emr in processedList) {
        final date = emr['tanggal_kunjungan'];
        if (date != null && date is String) {
          if (tempGroupedData[date] == null) {
            tempGroupedData[date] = [];
          }
          tempGroupedData[date]!.add(emr);
        }
      }

      setState(() {
        _groupedEmr = tempGroupedData;
        _visitDates = _groupedEmr.keys.toList();
        
        if (_visitDates.isNotEmpty) {
          _selectedDate = _visitDates.first;
        } else {
          _selectedDate = null;
        }
      });
    } catch (e) {
      debugPrint("❌ Error fetching EMR: $e");
      setState(() {
        _errorMessage = "Gagal mengambil data: ${e.toString()}";
      });
    } finally {
      if(mounted) { 
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  
  Widget _buildDateSelectionButton() {
    if (_visitDates.isEmpty || _selectedDate == null) {
      return const SizedBox.shrink();
    }

    return InkWell(
      onTap: () => _showDateSelectionDialog(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        margin: const EdgeInsets.only(top: 10.0),
        decoration: BoxDecoration(
          color: _AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _AppColors.primaryLight.withOpacity(0.5)), 
          boxShadow: [
            BoxShadow(
              color: _AppColors.primary.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined, color: _AppColors.primary, size: 20),
                const SizedBox(width: 10),
                Text(
                  "Kunjungan pada:",
                  style: _AppTextStyles.dropdownLabel.copyWith(
                    color: _AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Text(
              _formatDate(_selectedDate!),
              style: _AppTextStyles.infoValue.copyWith(
                color: _AppColors.primary, 
                fontSize: 15,
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: _AppColors.primary, size: 16),
          ],
        ),
      ),
    );
  }

  void _showDateSelectionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text("Pilih Tanggal Kunjungan", style: _AppTextStyles.cardTitle),
          content: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _selectedDate,
              items: _visitDates.map<DropdownMenuItem<String>>((String date) {
                return DropdownMenuItem<String>(
                  value: date,
                  child: Text(
                    _formatDate(date),
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500,
                      color: _AppColors.textPrimary,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedDate = newValue;
                  });
                  Navigator.of(dialogContext).pop();
                }
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text("Tutup", style: TextStyle(color: _AppColors.textSecondary)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AppColors.background,
      appBar: AppBar(
        backgroundColor: _AppColors.primary,
        elevation: 0,
        title: Text("Riwayat Kunjungan", style: _AppTextStyles.appBarTitle), 
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: const [SizedBox.shrink()],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: _AppColors.primary));
    }
    if (_errorMessage != null) {
      return _StatusIndicator(
        icon: Icons.error_outline, 
        title: "Oops, ada kendala teknis", 
        message: "Mohon maaf, terjadi gangguan sementara dalam mengakses data. Silakan coba kembali dalam beberapa saat.", 
        showLottie: false, // Error tidak pakai Lottie
      );
    }
    if (_visitDates.isEmpty || _selectedDate == null) { 
      return _StatusIndicator(
        title: "Riwayat Kesehatan Anda", 
        message: "Belum ada catatan kunjungan medis yang tersimpan.\nSilakan lakukan konsultasi dengan dokter untuk memulai perjalanan kesehatan Anda bersama kami.", 
        showLottie: true, // No data pakai Lottie
      );
    }

    final visitsOnThisDay = _groupedEmr[_selectedDate!]!;
    final patientData = visitsOnThisDay.first;

    return RefreshIndicator(
      onRefresh: _fetchEmrData,
      color: _AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 50),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PatientHeaderCard(emrData: patientData),
            _buildDateSelectionButton(),
            const SizedBox(height: 20),
            AnimatedSearchField(),
            const SizedBox(height: 20),
            ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: visitsOnThisDay.length,
              itemBuilder: (context, index) {
                final singleVisitData = visitsOnThisDay[index];
                return _VisitDetailsCard(emrData: singleVisitData);
              }, 
              separatorBuilder: (context, index) => const Divider(
                height: 32, thickness: 1.5, color: Color(0xFFE0E0E0),
              ),
            )
          ],
        ),
      ),
    );
  }
}

// --- WIDGET KOMPONEN ---

class _VisitDetailsCard extends StatelessWidget {
  final Map<String, dynamic> emrData;
  const _VisitDetailsCard({required this.emrData});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (emrData['tenaga_medis'] != null)
        Text(
          "Layanan: ${emrData['tenaga_medis']}",
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _AppColors.primary,
          ),
        ),
        if (emrData['tenaga_medis'] != null)
        const SizedBox(height: 16),

        _InfoSectionCard(
          title: "Informasi Kunjungan",
          icon: Icons.calendar_today_outlined,
          children: [
            _InfoRow(label: "Kode Antrian", value: emrData['kode_antrian']),
            _InfoRow(label: "Nama Dokter", value: emrData['tenaga_medis']),
            _InfoRow(label: "Spesialisasi", value: emrData['spesialisasi']),
            _InfoRow(label: "RS Perujuk", value: emrData['nama_rs_perujuk']),
            _InfoRow(label: "Dokter Perujuk", value: emrData['nama_dokter_perujuk']),
            _InfoRow(label: "Jenis Kunjungan", value: emrData['jenis_kunjungan']),
            _InfoRow(label: "Jenis Perawatan", value: emrData['jenis_perawatan']),
          ],
        ),
        const SizedBox(height: 16),
        _InfoSectionCard(
          title: "Informasi Penjamin",
          icon: Icons.credit_card_outlined,
          children: [
            _InfoRow(label: "Penjamin", value: emrData['penjamin']),
            _InfoRow(label: "Tipe", value: emrData['tipe_penjamin']),
            _InfoRow(label: "Nomor Kartu", value: emrData['nomor_kartu']),
            _InfoRow(label: "Catatan", value: emrData['catatan_penjamin']),
          ],
        ),
        const SizedBox(height: 16),
        _InfoSectionCard(
          title: "Informasi Medis",
          icon: Icons.medical_information_outlined,
          children: [
            _InfoRow(label: "Keluhan", value: emrData['keluhan']),
            _InfoRow(label: "Rencana Prosedur", value: emrData['prosedur_rencana']),
            _InfoRow(label: "Kondisi Pasien", value: emrData['informasi_kondisi_pasien']),
            _InfoRow(label: "Status", value: emrData['status']),
          ],
        ),
         const SizedBox(height: 16),
        if (emrData['resep_obat'] != null && (emrData['resep_obat'] as List).isNotEmpty)
          _InfoSectionCard(
            title: "Catatan Pengobatan",
            icon: Icons.medication_outlined,
            children: [
              ...(emrData['resep_obat'] as List).asMap().entries.map((entry) {
                final index = entry.key;
                final resep = entry.value;
                return Column(
                  children: [
                    if (index > 0) const Divider(height: 24, thickness: 0.5),
                    _MedicationCard(resep: resep),
                  ],
                );
              }).toList(),
            ],
          )
        else
          _InfoSectionCard(
            title: "Catatan Pengobatan",
            icon: Icons.medication_outlined,
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(Icons.medication_outlined, 
                        size: 48, 
                        color: Colors.grey[300]),
                      const SizedBox(height: 8),
                      Text(
                        'Belum ada resep obat',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: _AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _PatientHeaderCard extends StatelessWidget {
  final Map<String, dynamic> emrData;
  const _PatientHeaderCard({required this.emrData});

  @override
  Widget build(BuildContext context) {
    const String baseUrl = "https://admin.royal-klinik.cloud/api/storage/";
    final fotoProfil = emrData['foto_profil'];
    final fotoProfilUrl = (fotoProfil != null && fotoProfil.toString().isNotEmpty)
        ? "$baseUrl$fotoProfil"
        : null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_AppColors.primary, _AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _AppColors.primary.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: _AppColors.white.withOpacity(0.2),
                backgroundImage:
                    fotoProfilUrl != null ? NetworkImage(fotoProfilUrl) : null,
                child: fotoProfilUrl == null
                    ? const Icon(Icons.person, color: _AppColors.white, size: 38)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      emrData['nama'] ?? "Nama Pasien",
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _AppColors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "No. RM: ${emrData['no_rm'] ?? "-"}",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: _AppColors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: _AppColors.white.withOpacity(0.2)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildDetailItem(Icons.cake_outlined, emrData['tgl_lahir']),
              _buildDetailItem(Icons.wc_outlined, emrData['jenis_kelamin']),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String? value) {
    return Row(
      children: [
        Icon(icon, color: _AppColors.white, size: 16),
        const SizedBox(width: 8),
        Text(
          value ?? "-",
          style: GoogleFonts.poppins(fontSize: 13, color: _AppColors.white),
        ),
      ],
    );
  }
}

class _InfoSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _InfoSectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: _AppColors.primary, size: 24),
              const SizedBox(width: 12),
              Text(title, style: _AppTextStyles.cardTitle),
            ],
          ),
          const Divider(height: 24, thickness: 0.5),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: children.length,
            itemBuilder: (context, index) => children[index],
            separatorBuilder: (context, index) => const SizedBox(height: 12),
          ),
        ],
      ),
    );
  }
}

class _MedicationCard extends StatelessWidget {
  final Map<String, dynamic> resep;
  
  const _MedicationCard({required this.resep});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _AppColors.primaryLight.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _AppColors.primaryLight.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.medication,
                  color: _AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resep['nama_obat'] ?? '-',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: _AppColors.primary,
                      ),
                    ),
                    Text(
                      '${resep['jenis']} • ${resep['kategori_obat']}',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: _AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: _buildMedInfo(
                  Icons.water_drop_outlined,
                  'Dosis',
                  '${resep['dosis']} mg',
                ),
              ),
              Container(
                width: 1,
                height: 30,
                color: Colors.grey[300],
              ),
              Expanded(
                child: _buildMedInfo(
                  Icons.inventory_2_outlined,
                  'Jumlah',
                  '${resep['jumlah_obat']} ${resep['satuan']}',
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _AppColors.accentf.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  color: _AppColors.accentf,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    resep['aturan_pakai'] ?? '-',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 12),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Brand: ${resep['brand_farmasi']}',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: _AppColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  resep['harga'] ?? '-',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMedInfo(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 18, color: _AppColors.primary),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10,
            color: _AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: _AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String? value;

  const _InfoRow({required this.label, this.value});

  @override
  Widget build(BuildContext context) {
    final bool isValueEmpty = value?.trim().isEmpty ?? true;
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: _AppTextStyles.infoLabel),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: Text(isValueEmpty ? "-" : value!, style: _AppTextStyles.infoValue),
        ),
      ],
    );
  }
}

class _StatusIndicator extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String message;
  final bool showLottie;

  const _StatusIndicator({
    this.icon,
    required this.title,
    required this.message,
    this.showLottie = false,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Tampilkan Lottie atau Icon berdasarkan kondisi
            if (showLottie)
              Lottie.asset(
                'assets/animations/No-Data.json',
                width: 240,
                height: 240,
                fit: BoxFit.contain,
                repeat: true,
              )
            else if (icon != null)
              Icon(icon!, size: 64, color: _AppColors.primary.withOpacity(0.6)),
            
            const SizedBox(height: 24),
            
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: _AppColors.textPrimary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: _AppColors.textSecondary,
                height: 1.6,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
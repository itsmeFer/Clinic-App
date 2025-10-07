import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:primahealthy/components/home_wrapper.dart';
import 'package:primahealthy/dokter/EMRDetailPage.dart';
import '../components/animated_search_field.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

String bpjsNumber = '';

// --- MODEL DOKTER DAN JADWAL ---
class Doctor {
  final int id;
  final int poliId;
  final String name;
  final String specialty;
  final String subspecialty;
  final double rating;
  final String imageUrl;
  final String experience;
  final int patients;
  final String description;
  final List<Schedule> schedules;

  Doctor({
    required this.id,
    required this.poliId,
    required this.name,
    required this.specialty,
    required this.subspecialty,
    required this.rating,
    required this.imageUrl,
    required this.experience,
    required this.patients,
    required this.description,
    required this.schedules,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id'],
      poliId: json['poli_id'] ?? 1,
      name: json['name'],
      specialty: json['specialty'] ?? '-',
      subspecialty: json['subspecialty'] ?? '-',
      rating: (json['rating'] as num).toDouble(),
      imageUrl: json['image_url'] ?? '',
      experience: json['experience'] ?? '',
      patients: json['patients'] ?? 0,
      description: json['description'] ?? '',
      schedules: (json['schedules'] as List<dynamic>)
          .map((e) => Schedule.fromJson(e))
          .toList(),
    );
  }
}

class Schedule {
  final String day;
  final List<String> times;
  final List<String> fullTimes;

  Schedule({
    required this.day,
    required this.times,
    required this.fullTimes,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      day: json['day'],
      times: List<String>.from(json['times']),
      fullTimes: List<String>.from(json['full_times']),
    );
  }
}

// --- HALAMAN UTAMA ---
class LihatJadwalPage extends StatefulWidget {
  const LihatJadwalPage({Key? key}) : super(key: key);

  @override
  State<LihatJadwalPage> createState() => _LihatJadwalPageState();
}

class _LihatJadwalPageState extends State<LihatJadwalPage>
    with TickerProviderStateMixin {
  
  int? _expandedDoctorIndex;
  String? _selectedSpecialty;
  String? _selectedSubspecialty;
  String? _selectedDay; 
  String? _selectedTime; 

  List<Doctor> _allDoctors = [];
  List<String> _fetchedSpecialties = [];
  List<Map<String, dynamic>> get _dynamicSpecialtySearches {
    return _fetchedSpecialties.map((specialty) {
      String name = specialty;
      String? specialtyValue = (specialty == 'Semua') ? null : specialty;
      IconData icon;

      if (name.contains('Mata')) icon = Icons.remove_red_eye;
      else if (name.contains('Umum')) icon = Icons.local_hospital;
      else if (name.contains('Gigi')) icon = Icons.health_and_safety;
      else if (name.contains('Poli Anak')) icon = Icons.child_care;
      else if (name.contains('Kandungan')) icon = Icons.pregnant_woman;
      else icon = Icons.medical_services_outlined;

      return {'name': name, 'specialty': specialtyValue, 'icon': icon};
    }).toList();
  }
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkNavigationContext();
    _fetchDoctors();
    _fetchSpecialties();
    _completeDebug();
  }

  @override
  void dispose() {
    super.dispose();
  }

  // Check if this page is accessed from outside HomeWrapper
  void _checkNavigationContext() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final homeWrapper = context.findAncestorWidgetOfExactType<HomeWrapper>();
      if (homeWrapper == null) {
        // If not inside HomeWrapper, redirect to HomeWrapper with schedule tab
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const HomeWrapper(initialIndex: 1), // Index 1 = Schedule
          ),
        );
      }
    });
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('authToken');
    debugPrint('Token from SharedPreferences: $token');
    
    if (token == null) {
      debugPrint('Available keys in SharedPreferences:');
      Set<String> keys = prefs.getKeys();
      for (String key in keys) {
        debugPrint('  $key: ${prefs.get(key)}');
      }
    }
    
    return token;
  }

  Future<void> _debugLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    
    debugPrint('=== DEBUG LOGIN STATUS ===');
    
    Set<String> keys = prefs.getKeys();
    debugPrint('All stored keys: $keys');
    
    for (String key in keys) {
      debugPrint('$key: ${prefs.get(key)}');
    }
    
    List<String> possibleTokenKeys = ['authToken', 'auth_token', 'token', 'access_token'];
    
    for (String key in possibleTokenKeys) {
      String? value = prefs.getString(key);
      debugPrint('Checking $key: ${value != null ? "EXISTS (${value.length} chars)" : "NULL"}');
    }
    
    String? token = prefs.getString('authToken');
    if (token != null) {
      try {
        final response = await http.get(
          Uri.parse('https://admin.royal-klinik.cloud/api/login/user'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        );
        debugPrint('API /user test: ${response.statusCode}');
        debugPrint('Response: ${response.body}');
      } catch (e) {
        debugPrint('API test error: $e');
      }
    }
  }

  Future<void> _fetchDoctors() async {
    if (!mounted) return; // Tambahkan pengecekan mounted
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final response = await http.get(
        Uri.parse('https://admin.royal-klinik.cloud/api/getDataTenagaMedis'),
        headers: {
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        
        // Tambahkan pengecekan mounted sebelum setState
        if (mounted) {
          setState(() {
            _allDoctors = data.map((d) => Doctor.fromJson(d)).toList();
            _isLoading = false;
          });
        }
      } else {
        throw Exception(
            'Failed to load doctors with status code: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching doctors: $e'); 
      
      // Tambahkan pengecekan mounted sebelum setState
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

Future<void> _fetchSpecialties() async {
    try {
      final response = await http.get(
        Uri.parse('https://admin.royal-klinik.cloud/api/getSpecialties'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        
        // Tambahkan pengecekan mounted sebelum setState
        if (mounted) {
          setState(() {
            _fetchedSpecialties = data.map((s) => s.toString().trim()).toList();
            if (!_fetchedSpecialties.contains('Semua')) {
              _fetchedSpecialties.insert(0, 'Semua');
            }
            _selectedSpecialty = null;
          });
        }
      } else {
        debugPrint('Failed to load specialties: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching specialties: $e');
    }
  }

  void _toggleDoctorCard(int index) {
    if (!mounted) return; // Tambahkan pengecekan mounted
    
    setState(() {
      if (_expandedDoctorIndex == index) {
        _expandedDoctorIndex = null;
        _selectedTime = null;
        _selectedDay = null;
      } 
      else {
        _expandedDoctorIndex = index;
        _selectedTime = null;
        _selectedDay = null;
        
        final doctor = _filteredDoctors[index];
        if (doctor.schedules.isNotEmpty) {
          _selectedDay = doctor.schedules.first.day;
        }
      }
    });
  }

  Future<bool> _bookSchedule({
    required Doctor doctor,
    required String selectedDay,
    required String selectedHour,
    required String keluhan,
    String? rsPerujuk,
    String? dokterPerujuk,
  }) async {
    final token = await _getToken();

    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Token tidak ditemukan. Silakan login ulang.')),
      );
      return false;
    }

    try {
      final requestData = {
        'doctor_id': doctor.id,
        'poli_id': doctor.poliId,
        'day': selectedDay,
        'time': selectedHour,
        'keluhan': keluhan,
        'nama_rs_perujuk': rsPerujuk,
        'nama_dokter_perujuk': dokterPerujuk,
      };
      
      final response = await http.post(
        Uri.parse('https://admin.royal-klinik.cloud/api/book-schedule'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        body: json.encode(requestData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);

        if (responseData['status'] == 'success') {
          final prefs = await SharedPreferences.getInstance(); 
          
          Map<String, dynamic> emrData = {};
          if (responseData['data'] != null &&
              responseData['data'] is Map &&
              responseData['data']['emr'] != null) {
            emrData = Map<String, dynamic>.from(responseData['data']['emr']);
          }

          final int apiPasienId = emrData['pasien_id'] as int? ?? 0;
          final int localPasienId = prefs.getInt('pasienId') ?? 0; 
          final int finalPasienId = apiPasienId > 0 ? apiPasienId : localPasienId;
          
          if (finalPasienId <= 0) {
            _showSuccessDialog(
              onDone: () {
                // Navigate back to schedule tab
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (_) => const HomeWrapper(initialIndex: 1), // Index 1 = Schedule
                  ),
                  (route) => false,
                );
                
                Future.delayed(const Duration(milliseconds: 500), () {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Jadwal berhasil dipesan. ID pasien tidak ditemukan. Periksa Riwayat Kunjungan.'),
                      ),
                    );
                  }
                });
              },
            );
            return true;
          }

          _showSuccessDialog(
            onDone: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Close schedule page
              
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => EMRDetailPage(pasienId: finalPasienId),
                ),
              );
            },
          );
          return true;

        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(responseData['message'] ?? 'Booking gagal')),
          );
          return false;
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal booking: Status ${response.statusCode} - ${response.body}')),
        );
        return false;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Network error: $e')),
      );
      return false;
    }
  }

  Future<void> _debugTokenInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    debugPrint('Stored token: $token');
    
    Set<String> keys = prefs.getKeys();
    debugPrint('All SharedPreferences keys: $keys');
    
    for (String key in keys) {
      debugPrint('$key: ${prefs.get(key)}');
    }
  }

  Future<void> _completeDebug() async {
    debugPrint('=== COMPLETE DEBUG START ===');
    
    final prefs = await SharedPreferences.getInstance();
    Set<String> keys = prefs.getKeys();
    
    debugPrint('SharedPreferences contents:');
    for (String key in keys) {
      var value = prefs.get(key);
      debugPrint('  $key: $value');
    }
    
    String? token = prefs.getString('authToken');
    debugPrint('Token found: ${token != null ? "YES (${token.length} chars)" : "NO"}');
    
    if (token != null) {
      String tokenPreview = token.length > 20 ? token.substring(0, 20) + '...' : token;
      debugPrint('Token preview: $tokenPreview');
      
      try {
        debugPrint('Testing API /user endpoint...');
        final response = await http.get(
          Uri.parse('https://admin.royal-klinik.cloud/api/user'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        );
        
        debugPrint('API /user response: ${response.statusCode}');
        debugPrint('API /user body: ${response.body}');
        
      } catch (e) {
        debugPrint('API /user error: $e');
      }
    } else {
      debugPrint('No token found - user needs to login');
    }
    
    debugPrint('=== COMPLETE DEBUG END ===');
  }

  List<Doctor> get _filteredDoctors {
    return _allDoctors.where((doctor) {
      final doctorSpecialty = doctor.specialty.trim().toLowerCase();
      final selectedSpecialty = _selectedSpecialty?.trim().toLowerCase();

      final specialtyMatch = selectedSpecialty == null || 
          doctorSpecialty.contains(selectedSpecialty);

      final subspecialtyMatch = _selectedSubspecialty == null ||
          doctor.subspecialty.trim().toLowerCase() == _selectedSubspecialty?.trim().toLowerCase();

      return specialtyMatch && subspecialtyMatch;
    }).toList();
  }

  Schedule? _findScheduleByDay(Doctor doctor, String day) {
    try {
      return doctor.schedules.firstWhere((s) => s.day == day);
    } catch (e) {
      return null; 
    }
  }

  void _showSuccessDialog({required VoidCallback onDone}) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Tutup',
      transitionDuration: const Duration(milliseconds: 400),
      transitionBuilder: (context, a1, a2, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: a1, curve: Curves.easeOutBack),
          child: child,
        );
      },
      pageBuilder: (context, a1, a2) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Lottie.asset('assets/animations/SuccesDoctor.json',
                    width: 250, height: 250, repeat: true),
                const SizedBox(height: 16),
                Text('Jadwal Berhasil Dipesan!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2C7D67))),
                const SizedBox(height: 8),
                Text(
                    'Anda akan segera menerima notifikasi tentang jadwal konsultasi Anda.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(fontSize: 14, color: Colors.black54)),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: onDone,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2C7D67),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  ),
                  child: Text('Selesai',
                      style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  void _showBookingFormDialog(Doctor doctor, String selectedTime) {
    if (selectedTime.isEmpty) return;

    String selectedDay = selectedTime.split(',')[0].trim();
    String selectedHour = selectedTime.split(',')[1].trim();

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Tutup',
      transitionDuration: const Duration(milliseconds: 400),
      transitionBuilder: (context, a1, a2, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: a1, curve: Curves.easeOutBack),
          child: child,
        );
      },
      pageBuilder: (context, a1, a2) {
        bool isRujukanChecked = false;

        final TextEditingController keluhanController = TextEditingController();
        final TextEditingController rsPerujukController = TextEditingController();
        final TextEditingController dokterPerujukController = TextEditingController();

        bool isLoading = false;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Konfirmasi & Detail Pemesanan',
                    style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2C7D67)),
                  ),
                  Text(
                    'Jadwal Dr. ${doctor.name} - $selectedDay Pukul $selectedHour',
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: Colors.black54),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Divider(height: 16),
                ],
              ),
              contentPadding:
                  const EdgeInsets.only(top: 0, left: 24, right: 24, bottom: 0),
              content: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSummaryRow('Dokter', doctor.name),
                          _buildSummaryRow('Spesialisasi', doctor.specialty),
                          _buildSummaryRow('Tanggal Kunjungan', selectedDay),
                          _buildSummaryRow('Waktu Kunjungan', selectedHour),
                          const Divider(height: 24),

                          _buildFormLabel('Keluhan Utama *', isRequired: true),
                          TextFormField(
                            controller: keluhanController,
                            maxLines: 3,
                            decoration: _inputDecoration(
                                'Jelaskan keluhan/alasan Anda berkonsultasi...',
                                isTextArea: true),
                          ),
                          const SizedBox(height: 16),

                          const  Divider(height: 16),
                          Row(
                            children: [Checkbox( 
                                value: isRujukanChecked,
                                onChanged: (bool? value) {
                                  setState(() {
                                    isRujukanChecked = value ?? false;
                                    if (!isRujukanChecked) {
                                      rsPerujukController.clear();
                                      dokterPerujukController.clear();
                                    }
                                  });
                                  
                                },
                                activeColor: const Color(0xFF2C7D67),
                              ),
                              Text('Tambahkan data rujukan?' ,style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),)
                            ],
                          ),
                          if (isRujukanChecked) ...[
                            const SizedBox(height: 8),
                            _buildFormLabel('Nama RS Perujuk'),
                            TextFormField(
                              controller: rsPerujukController,
                              decoration: _inputDecoration('Contoh: RSUD Dr. Soetomo'),
                            ),
                            const SizedBox(height: 16),
                            _buildFormLabel('Nama Dokter Perujuk'),
                            TextFormField(
                              controller: dokterPerujukController,
                              decoration: _inputDecoration('Contoh: Dr. Budi Santoso'),
                            ),
                          ],
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () async {
                                  if (keluhanController.text.trim().isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Keluhan Utama wajib diisi.')),
                                    );
                                    return;
                                  }

                                  setState(() => isLoading = true); 

                                  final success = await _bookSchedule(
                                    doctor: doctor,
                                    selectedDay: selectedDay,
                                    selectedHour: selectedHour,
                                    keluhan: keluhanController.text.trim(),
                                    rsPerujuk: isRujukanChecked ? rsPerujukController.text.trim() : null,
                                    dokterPerujuk: isRujukanChecked ? dokterPerujukController.text.trim() : null,
                                  );

                                  if (mounted) {
                                      setState(() => isLoading = false);
                                      
                                      if (!success) {
                                          Navigator.of(context).pop(); 
                                          
                                          setState(() {
                                              _selectedTime = null;
                                              _selectedDay = null;
                                              _expandedDoctorIndex = null;
                                          });
                                      }
                                  }
                              },
                                        
                                            child: Text('Pesan Sekarang'),
                                      )

                      ),
                    ],
                  ),
                )

              ],
            );
          },
        );
      },
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text('Jadwal Dokter',
            style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2C7D67))),
        automaticallyImplyLeading: false, // Remove back button for bottom nav consistency
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  
                  const AnimatedSearchField(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Pencarian Populer 🔍'),
                  const SizedBox(height: 16),
                  _buildPopularSearches(),
                  const SizedBox(height: 24),

                  if (_selectedSpecialty != null && _selectedSpecialty != 'Semua')
                    _buildSectionTitle('Dokter Subspesialis 👩‍⚕️'),
                  if (_selectedSpecialty != null && _selectedSpecialty != 'Semua')
                    const SizedBox(height: 16),
                  if (_selectedSpecialty != null && _selectedSpecialty != 'Semua')
                    _buildSubspecialtyList(),
                  const SizedBox(height: 24),

                  _buildSectionTitle(
                      'Dokter Tersedia (${_filteredDoctors.length})'),
                  const SizedBox(height: 16),
                  _buildDoctorList(),

                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title,
        style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF2C7D67)));
  }

  Widget _buildPopularSearches() {
    final specialties = _dynamicSpecialtySearches; 

    if (_isLoading || specialties.isEmpty) {
      return Center(
          child: Text(
            _isLoading ? 'Memuat spesialisasi...' : 'Tidak ada spesialisasi tersedia.',
            style: GoogleFonts.poppins(color: Colors.black54),
          ));
    }

    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: specialties.length,
        itemBuilder: (context, index) {
          final item = specialties[index];
          final bool isSelected = (_selectedSpecialty == null &&
                  item['specialty'] == null) ||
              _selectedSpecialty == item['specialty'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: isSelected ? const Color(0xFF2C7D67) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: () {
                  if (!mounted) return; // Tambahkan pengecekan mounted
                  
                  setState(() {
                    _selectedSpecialty = item['specialty'] as String?;
                    _selectedSubspecialty = null;
                    _expandedDoctorIndex = null;
                    _selectedDay = null;
                  });
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? Colors.transparent
                          : const Color(0xFFE0E5EC)),
                  ),
                  child: Center(
                    child: Row(
                      children: [
                        Icon(item['icon'] as IconData,
                            size: 16,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF2C7D67)),
                        const SizedBox(width: 8),
                        Text(item['name'] as String,
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF2C7D67),
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSubspecialtyList() {
    final filteredSpecialtyDoctors = _allDoctors
        .where((doc) =>
            doc.specialty.trim().toLowerCase() ==
            _selectedSpecialty?.trim().toLowerCase())
        .toList();

    final availableSubspecialties = filteredSpecialtyDoctors
        .map((doc) => doc.subspecialty)
        .where((sub) => sub.isNotEmpty && sub != '-')
        .toSet()
        .toList();

    if (availableSubspecialties.isNotEmpty) {
      availableSubspecialties.insert(0, 'Semua');
    }

    if (availableSubspecialties.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: availableSubspecialties.length,
        itemBuilder: (context, index) {
          final subspecialty = availableSubspecialties[index];
          final bool isSelected = (subspecialty == 'Semua' &&
                  _selectedSubspecialty == null) ||
              (subspecialty != 'Semua' &&
                  _selectedSubspecialty == subspecialty);

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: isSelected ? const Color(0xFF2C7D67) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: () {
                  if (!mounted) return; // Tambahkan pengecekan mounted
                  
                  setState(() {
                    _selectedSubspecialty =
                        (subspecialty == 'Semua') ? null : subspecialty;
                    _expandedDoctorIndex = null;
                    _selectedDay = null;
                  });
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? Colors.transparent
                          : const Color(0xFFE0E5EC)),
                  ),
                  child: Center(
                    child: Text(
                      subspecialty,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF2C7D67),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDoctorList() {
    final filteredDoctors = _filteredDoctors;

    if (filteredDoctors.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40.0),
          child: Text(
            'Tidak ada dokter yang tersedia dengan kriteria ini. 🙁',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: const Color(0xFF5A6F7B),
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filteredDoctors.length,
      itemBuilder: (context, index) {
        final doctor = filteredDoctors[index];
        final isExpanded = index == _expandedDoctorIndex;
        return _buildDoctorCard(doctor, index, isExpanded);
      },
    );
  }

  Widget _buildDoctorCard(Doctor doctor, int index, bool isExpanded) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: const Color(0xFF2C7D67).withOpacity(0.5), width: 2),
                ),
                child: ClipOval(
                  child: doctor.imageUrl != null && doctor.imageUrl!.isNotEmpty
                      ? Image.network(
                          doctor.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.person,
                                  size: 60, color: Color(0xFF7B8D9C)),
                        )
                      : const Icon(Icons.person,
                          size: 60, color: Color(0xFF7B8D9C)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.name,
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${doctor.specialty}${doctor.subspecialty != '-' ? ' (${doctor.subspecialty})' : ''}',
                      style: GoogleFonts.poppins(
                          fontSize: 14, color: const Color(0xFF5A6F7B)),
                      overflow: TextOverflow.ellipsis, 
                    ),
                    const SizedBox(height: 8),
                    Wrap( 
                      spacing: 16.0,
                      runSpacing: 4.0,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              doctor.rating.toString(),
                              style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.work_outline,
                                color: Color(0xFF67B09F), size: 16),
                            const SizedBox(width: 4),
                            Text(
                              doctor.experience,
                              style: GoogleFonts.poppins(
                                  fontSize: 14, color: Colors.black87),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: isExpanded
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        doctor.description,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                            fontSize: 14, color: Colors.black54),
                      ),
                      const SizedBox(height: 16),
                      if (doctor.schedules.isNotEmpty)
                        _buildScheduleSection(doctor), 
                      if (doctor.schedules.isEmpty)
                        Center(
                          child: Text(
                            'Tidak ada jadwal praktik yang tersedia. 😴',
                            style: GoogleFonts.poppins(
                                fontSize: 14, color: Colors.black54),
                          ),
                        ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _selectedTime != null
                            ? () {
                                if (_selectedTime != null) {
                                  _showBookingFormDialog(doctor, _selectedTime!);
                                }
                              }
                            : null, 
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2C7D67),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 15),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30)),
                          elevation: 5,
                          disabledBackgroundColor: Colors.grey.shade300,
                          disabledForegroundColor: Colors.grey.shade600,
                        ),
                        child: Text('Pesan Jadwal',
                            style: GoogleFonts.poppins(
                                fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            height: 40,
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _toggleDoctorCard(index),
              borderRadius: BorderRadius.circular(10),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isExpanded ? 'Tutup Detail' : 'Lihat Detail',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isExpanded
                            ? const Color(0xFF5A6F7B)
                            : const Color(0xFF2C7D67),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: isExpanded
                            ? const Color(0xFF5A6F7B)
                            : const Color(0xFF2C7D67),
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

   Widget _buildScheduleSection(Doctor doctor) {
    Schedule? currentSchedule = _findScheduleByDay(doctor, _selectedDay ?? '');
    
    if (_selectedDay == null && doctor.schedules.isNotEmpty) {
      _selectedDay = doctor.schedules.first.day;
      currentSchedule = doctor.schedules.first;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text('Jadwal Tersedia',
            style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2C7D67))),
        const SizedBox(height: 12),
        
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: doctor.schedules.length,
            itemBuilder: (context, index) {
              final schedule = doctor.schedules[index];
              final isSelected = schedule.day == _selectedDay;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(schedule.day),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected && mounted) { // Tambahkan pengecekan mounted
                      setState(() {
                        _selectedDay = schedule.day;
                        _selectedTime = null;
                      });
                    }
                  },
                  selectedColor: const Color(0xFF2C7D67),
                  backgroundColor: Colors.white,
                  labelStyle: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF2C7D67),
                  ),
                  side: BorderSide(
                      color: isSelected ? Colors.transparent : const Color(0xFFE0E5EC)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        
        if (currentSchedule != null)
          _buildTimeSlots(currentSchedule)
        else
          Center(
            child: Text(
              'Pilih hari terlebih dahulu.',
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.black54),
            ),
          )
      ],
    );
  }

  Widget _buildTimeSlots(Schedule schedule) {
    List<String> combinedTimes = schedule.fullTimes
        .map((time) => '${schedule.day}, $time')
        .toList();

    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: combinedTimes.length,
        itemBuilder: (context, index) {
          final time = combinedTimes[index];
          final isSelected = _selectedTime == time;
          final displayTime = time.split(', ')[1]; 
          
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: InkWell(
              onTap: () {
                if (!mounted) return; // Tambahkan pengecekan mounted
                
                setState(() {
                  _selectedTime = isSelected ? null : time;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF2C7D67) : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE0E5EC)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5),
                  ],
                ),
                child: Center(
                  child: Text(
                    displayTime,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? Colors.white : const Color(0xFF2C7D67),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
  
  InputDecoration _inputDecoration(String hint, {bool isTextArea = false}) {
    return InputDecoration(
      hintText: hint,
      isDense: true,
      hintStyle: GoogleFonts.poppins(fontSize: 14, color: Colors.black38),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE0E5EC)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF2C7D67), width: 1.5),
      ),
      contentPadding: isTextArea
          ? const EdgeInsets.symmetric(horizontal: 15, vertical: 10)
          : const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
    );
  }

  Widget _buildFormLabel(String label, {bool isRequired = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        label,
        style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isRequired ? Colors.black87 : Colors.black54),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.black54),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2C7D67)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
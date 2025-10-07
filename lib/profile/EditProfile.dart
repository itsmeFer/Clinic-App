import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:http_parser/http_parser.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({Key? key}) : super(key: key);

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _namaLengkapController = TextEditingController();
  final TextEditingController _nomorRmController = TextEditingController();
  final TextEditingController _tempatLahirController = TextEditingController();
  final TextEditingController _tanggalLahirController = TextEditingController();
  final TextEditingController _nomorKtpController = TextEditingController();
  final TextEditingController _noTlpController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _provinsiController = TextEditingController();
  final TextEditingController _kotaController = TextEditingController();
  final TextEditingController _kecamatanController = TextEditingController();
  final TextEditingController _kelurahanController = TextEditingController();
  final TextEditingController _kodePosController = TextEditingController();
  final TextEditingController _pekerjaanController = TextEditingController();
  final TextEditingController _pendidikanController = TextEditingController();

  DateTime? _selectedDate;
  bool _isLoading = true;
  String? _fotoProfilUrl;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  // Variabel untuk Dropdown
  String? _selectedJenisKelamin;
  String? _selectedAgama;
  String? _selectedStatus;
  String? _selectedGolonganDarah;
  String? _selectedPendidikanTerakhir;

  final List<String> _jenisKelaminOptions = ['Laki-laki', 'Perempuan'];
  final List<String> _agamaOptions = ['Islam', 'Kristen Katholik', 'Kristen Protestan', 'Hindu', 'Buddha', 'Konghucu'];
  final List<String> _statusOptions = ['Belum Menikah', 'Menikah', 'Cerai Hidup', 'Cerai Mati'];
  final List<String> _golonganDarahOptions = ['A', 'B', 'AB', 'O'];
  final List<String> _PendidikanTerakhir = ['SD', 'SMP', 'SMA', 'Diploma', 'Sarjana', 'Magister'];

  @override
  void initState() {
    super.initState();
    _fetchProfileData();
  }

  @override
  void dispose() {
    _namaLengkapController.dispose();
    _nomorRmController.dispose();
    _tempatLahirController.dispose();
    _tanggalLahirController.dispose();
    _nomorKtpController.dispose();
    _noTlpController.dispose();
    _emailController.dispose();
    _alamatController.dispose();
    _provinsiController.dispose();
    _kotaController.dispose();
    _kecamatanController.dispose();
    _kelurahanController.dispose();
    _kodePosController.dispose();
    _pekerjaanController.dispose();
    _pendidikanController.dispose();
    super.dispose();
  }

  // Widget untuk menampilkan dialog sukses dengan animasi Lottie
  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: ModalRoute.of(context)!.animation!,
            curve: Curves.elasticOut,
          ),
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    spreadRadius: 0,
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Animasi Lottie
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: Lottie.asset(
                      'assets/animations/SuccessProfile.json',
                      repeat: false,
                      animate: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Judul
                  Text(
                    'Berhasil!',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2C7D67),
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  // Pesan
                  Text(
                    'Profil Anda berhasil diperbarui',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Tombol OK
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Tutup dialog
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2C7D67),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        elevation: 2,
                      ),
                      child: Text(
                        'OK',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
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
  
  Future<void> _fetchProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');
    final idPasien = prefs.getString('idPasien');

    if (token == null || idPasien == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Anda belum login atau ID pasien tidak ditemukan.', style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
          ),
        );
      }
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final String url = 'https://admin.royal-klinik.cloud/api/pasien/$idPasien';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (mounted) {
        if (response.statusCode == 200) {
          final Map<String, dynamic> data = jsonDecode(response.body);
          
          setState(() {
            _namaLengkapController.text = data['nama_lengkap'] ?? '';
            _nomorRmController.text = data['nomor_rm'] ?? '';
            _tempatLahirController.text = data['tempat_lahir'] ?? '';
            _tanggalLahirController.text = data['tanggal_lahir'] ?? '';
            _nomorKtpController.text = data['nomor_ktp'] ?? '';
            _noTlpController.text = data['no_tlp'] ?? '';
            _emailController.text = data['email'] ?? '';
            _alamatController.text = data['alamat_rumah'] ?? '';
            _provinsiController.text = data['provinsi'] ?? '';
            _kotaController.text = data['kota_kabupaten'] ?? '';
            _kecamatanController.text = data['kecamatan'] ?? '';
            _kelurahanController.text = data['kelurahan'] ?? '';
            _kodePosController.text = data['kode_pos'] ?? '';
            _pekerjaanController.text = data['pekerjaan'] ?? '';
            _pendidikanController.text = data['pendidikan_terakhir'] ?? '';

            _selectedJenisKelamin = data['jenis_kelamin'];
            _selectedAgama = data['agama'];
            _selectedStatus = data['status'];
            _selectedGolonganDarah = data['golongan_darah'];
            _selectedPendidikanTerakhir = data['pendidikan_terakhir'];

            _fotoProfilUrl = data['foto_profil'] != null
                ? 'https://admin.royal-klinik.cloud/storage/' + data['foto_profil']
                : null;

            _selectedDate = DateTime.tryParse(_tanggalLahirController.text);
            _isLoading = false;
          });

        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal mengambil data profil. Kode: ${response.statusCode}', style: GoogleFonts.poppins()),
              backgroundColor: Colors.red,
            ),
          );
          setState(() {
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan: $e', style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
          ),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2C7D67),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _tanggalLahirController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _updateProfileData() async {
    if (!_formKey.currentState!.validate()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Mohon perbaiki data yang tidak valid.', style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');
    final idPasien = prefs.getString('idPasien');

    if (token == null || idPasien == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Anda belum login atau data ID pasien tidak ditemukan.', style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final String url = 'https://admin.royal-klinik.cloud/api/pasien/$idPasien';

    final Map<String, dynamic> requestData = {
      'nama_lengkap': _namaLengkapController.text,
      'tempat_lahir': _tempatLahirController.text,
      'tanggal_lahir': _tanggalLahirController.text,
      'nomor_ktp': _nomorKtpController.text,
      'jenis_kelamin': _selectedJenisKelamin,
      'agama': _selectedAgama,
      'status': _selectedStatus,
      'golongan_darah': _selectedGolonganDarah,
      'pendidikan_terakhir': _selectedPendidikanTerakhir,
      'pekerjaan': _pekerjaanController.text,
      'no_tlp': _noTlpController.text,
      'alamat_rumah': _alamatController.text,
      'provinsi': _provinsiController.text,
      'kota_kabupaten': _kotaController.text,
      'kecamatan': _kecamatanController.text,
      'kelurahan': _kelurahanController.text,
      'kode_pos': _kodePosController.text,
    };

    try {
      final response = await http.patch(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestData),
      );

      if (mounted) {
        if (response.statusCode == 200) {
          // Tampilkan dialog sukses dengan animasi Lottie
          _showSuccessDialog();
        } else {
          final responseData = jsonDecode(response.body);
          final errorMessage = responseData['message'] ?? 'Gagal memperbarui profil. Kode: ${response.statusCode}';
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage, style: GoogleFonts.poppins()),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan: $e', style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,  // Batasi ukuran
      maxHeight: 1024,
      imageQuality: 85, // Kompres kualitas
    );
    
    if (pickedFile != null) {
      // Proses dan bersihkan foto sebelum upload
      final processedFile = await _processImage(pickedFile);
      setState(() {
        _imageFile = processedFile;
      });
      await _uploadImage();
    }
  }

  Future<File> _processImage(XFile pickedFile) async {
    try {
      // Baca file original
      final bytes = await pickedFile.readAsBytes();
      
      // Decode image menggunakan package image
      img.Image? originalImage = img.decodeImage(bytes);
      
      if (originalImage == null) {
        throw Exception('Gagal memproses gambar');
      }
      
      // Rotasi otomatis berdasarkan EXIF (fix orientation)
      originalImage = img.bakeOrientation(originalImage);
      
      // Resize jika terlalu besar
      if (originalImage.width > 1024 || originalImage.height > 1024) {
        originalImage = img.copyResize(
          originalImage,
          width: originalImage.width > originalImage.height ? 1024 : null,
          height: originalImage.height > originalImage.width ? 1024 : null,
        );
      }
      
      // Encode ke JPEG dengan kualitas tertentu (menghilangkan metadata EXIF)
      final processedBytes = img.encodeJpg(originalImage, quality: 85);
      
      // Simpan ke file temporary
      final tempDir = await getTemporaryDirectory();
      final fileName = 'processed_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final processedFile = File(path.join(tempDir.path, fileName));
      
      await processedFile.writeAsBytes(processedBytes);
      
      print('Original size: ${bytes.length} bytes');
      print('Processed size: ${processedBytes.length} bytes');
      
      return processedFile;
    } catch (e) {
      print('Error processing image: $e');
      // Fallback ke file original jika gagal
      return File(pickedFile.path);
    }
  }

  Future<void> _uploadImage() async {
    if (_imageFile == null) return;

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');
    final idPasien = prefs.getString('idPasien');

    if (token == null || idPasien == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Anda belum login atau ID pasien tidak ditemukan.', style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final String uploadUrl = 'https://admin.royal-klinik.cloud/api/pasien/$idPasien/update-foto-profil';

    try {
      var request = http.MultipartRequest('POST', Uri.parse(uploadUrl));
      request.headers['Authorization'] = 'Bearer $token';
      
      // Pastikan file exists dan readable
      if (!await _imageFile!.exists()) {
        throw Exception('File tidak ditemukan');
      }
      
      final fileSize = await _imageFile!.length();
      print('Uploading file size: $fileSize bytes');
      
      // Tambahkan file dengan contentType eksplisit
      request.files.add(await http.MultipartFile.fromPath(
        'foto_profil',
        _imageFile!.path,
        contentType: MediaType('image', 'jpeg'), // Eksplisit set content type
      ));

      print('Sending request to: $uploadUrl');
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print('Upload response status: ${response.statusCode}');
      print('Upload response body: ${response.body}');

      if (mounted) {
        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Foto profil berhasil diperbarui!', style: GoogleFonts.poppins()),
              backgroundColor: const Color(0xFF2C7D67),
            ),
          );
          final responseData = jsonDecode(response.body);
          setState(() {
            _fotoProfilUrl = 'https://admin.royal-klinik.cloud/storage/' + (responseData['data']['foto_profil'] ?? '');
          });
        } else {
          final responseData = jsonDecode(response.body);
          final errorMessage = responseData['message'] ?? 'Gagal mengunggah foto. Kode: ${response.statusCode}';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage, style: GoogleFonts.poppins()),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('Upload error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan saat mengunggah: $e', style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
          ),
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
          'Edit Profil', 
          style: GoogleFonts.poppins(color: Colors.black87, fontWeight: FontWeight.bold)
        ),
        backgroundColor: const Color(0xFFF0F3F7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF5A6F7B)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? _buildSkeletonProfileScreen()
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildProfileHeader(),
                      const SizedBox(height: 32),
                      
                      _buildFormSection(
                        title: 'Informasi Pribadi',
                        children: [
                          _buildTextField(
                            controller: _namaLengkapController,
                            label: 'Nama Lengkap',
                            icon: Icons.person_outline,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Nama Lengkap wajib diisi.';
                              }
                              return null;
                            },
                          ),
                          _buildTextField(
                            controller: _nomorRmController,
                            label: 'Nomor Rekam Medis',
                            icon: Icons.assignment_ind_outlined,
                            enabled: false,
                          ),
                          _buildTextField(
                            controller: _tempatLahirController,
                            label: 'Tempat Lahir',
                            icon: Icons.location_city_outlined,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Tempat Lahir wajib diisi.';
                              }
                              return null;
                            },
                          ),
                          _buildDateField(
                            controller: _tanggalLahirController,
                            label: 'Tanggal Lahir',
                            icon: Icons.calendar_today_outlined,
                            onTap: () => _selectDate(context),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Tanggal Lahir wajib diisi.';
                              }
                              return null;
                            },
                          ),
                          _buildTextField(
                            controller: _nomorKtpController,
                            label: 'Nomor KTP',
                            icon: Icons.credit_card_outlined,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Nomor KTP wajib diisi.';
                              } else if (value.length != 16) {
                                  return 'Nomor KTP harus 16 digit.';
                              }
                              return null;
                            },
                          ),
                          _buildDropdownField(
                            value: _selectedJenisKelamin,
                            label: 'Jenis Kelamin',
                            icon: Icons.people_outline,
                            options: _jenisKelaminOptions,
                            onChanged: (String? newValue) {
                              setState(() {
                                _selectedJenisKelamin = newValue;
                              });
                            },
                            validator: (value) {
                              if (value == null) {
                                return 'Jenis Kelamin wajib diisi.';
                              }
                              return null;
                            },
                          ),
                          _buildDropdownField(
                            value: _selectedAgama,
                            label: 'Agama',
                            icon: Icons.account_balance_outlined,
                            options: _agamaOptions,
                            onChanged: (String? newValue) {
                              setState(() {
                                _selectedAgama = newValue;
                              });
                            },
                            validator: (value) {
                              return null;
                            },
                          ),
                          _buildDropdownField(
                            value: _selectedStatus,
                            label: 'Status',
                            icon: Icons.favorite_border_outlined,
                            options: _statusOptions,
                            onChanged: (String? newValue) {
                              setState(() {
                                _selectedStatus = newValue;
                              });
                            },
                            validator: (value) {
                              return null;
                            },
                          ),
                          _buildDropdownField(
                            value: _selectedGolonganDarah,
                            label: 'Golongan Darah',
                            icon: Icons.bloodtype_outlined,
                            options: _golonganDarahOptions,
                            onChanged: (String? newValue) {
                              setState(() {
                                _selectedGolonganDarah = newValue;
                              });
                            },
                            validator: (value) {
                              return null;
                            },
                          ),
                          _buildDropdownField(
                          value: _selectedPendidikanTerakhir,
                          label: 'Pendidikan Terakhir',
                          icon: Icons.school_outlined,
                          options: _PendidikanTerakhir,
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedPendidikanTerakhir = newValue;
                            });
                          },
                          validator: (value) {
                            if (value == null) return 'Pendidikan Terakhir wajib diisi';
                            return null;
                          },
                        ),
                          _buildTextField(
                            controller: _pekerjaanController,
                            label: 'Pekerjaan',
                            icon: Icons.work_outline,
                          ),
                          _buildTextField(
                            controller: _noTlpController,
                            label: 'Nomor Telepon',
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Nomor Telepon wajib diisi.';
                              } else if (value.length < 10 || value.length > 12) {
                                  return 'Nomor Telepon harus 10-12 digit.';
                              } else if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                                  return 'Nomor Telepon hanya boleh angka.';
                              }
                              return null;
                            },
                          ),
                          _buildTextField(
                            controller: _emailController,
                            label: 'Email',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            enabled: false,
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 32),
                      
                      _buildFormSection(
                        title: 'Informasi Alamat',
                        children: [
                          _buildTextField(
                            controller: _alamatController,
                            label: 'Alamat Rumah',
                            icon: Icons.home_outlined,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Alamat Rumah wajib diisi.';
                              }
                              return null;
                            },
                          ),
                          _buildTextField(
                            controller: _provinsiController,
                            label: 'Provinsi',
                            icon: Icons.location_on_outlined,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Provinsi wajib diisi.';
                              }
                              return null;
                            },
                          ),
                          _buildTextField(
                            controller: _kotaController,
                            label: 'Kota/Kabupaten',
                            icon: Icons.location_city_outlined,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Kota/Kabupaten wajib diisi.';
                              }
                              return null;
                            },
                          ),
                          _buildTextField(
                            controller: _kecamatanController,
                            label: 'Kecamatan',
                            icon: Icons.location_on_outlined,
                          ),
                          _buildTextField(
                            controller: _kelurahanController,
                            label: 'Kelurahan',
                            icon: Icons.location_on_outlined,
                          ),
                          _buildTextField(
                            controller: _kodePosController,
                            label: 'Kode Pos',
                            icon: Icons.markunread_mailbox_outlined,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Kode Pos wajib diisi.';
                              } else if (value.length != 5) {
                                  return 'Kode Pos harus 5 digit.';
                              } else if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                                  return 'Kode Pos hanya boleh angka.';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 40),

                      _buildGradientButton(
                        onPressed: () async {
                          await _updateProfileData();
                        },
                        label: 'Simpan Perubahan',
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    bool enabled = true,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        enabled: enabled,
        style: GoogleFonts.poppins(color: Colors.black87),
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
          prefixIcon: Icon(icon, color: const Color(0xFF2C7D67)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2C7D67), width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildDateField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        onTap: onTap,
        style: GoogleFonts.poppins(color: Colors.black87),
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
          prefixIcon: Icon(icon, color: const Color(0xFF2C7D67)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2C7D67), width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String? value,
    required String label,
    required IconData icon,
    required List<String> options,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: DropdownButtonFormField<String>(
        value: options.contains(value) ? value : null,
        items: options.map<DropdownMenuItem<String>>((String option) {
          return DropdownMenuItem<String>(
            value: option,
            child: Text(option, style: GoogleFonts.poppins()),
          );
        }).toList(),
        onChanged: onChanged,
        validator: validator,
        style: GoogleFonts.poppins(color: Colors.black87),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
          prefixIcon: Icon(icon, color: const Color(0xFF2C7D67)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2C7D67), width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildFormSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2C7D67),
          ),
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }

  Widget _buildProfileHeader() {
    return SafeArea(
      child: Column(
        children: [
          SizedBox(height: 20,),
          CircleAvatar(
            radius: 77,
            backgroundColor: Color(0xFF2C7D67),
            child: ClipOval(
              child: SizedBox(
                width: 150,
                height: 150,
                child: _imageFile != null
                    ? Image.file(
                        _imageFile!,
                        fit: BoxFit.cover,
                      )
                    : (_fotoProfilUrl != null && _fotoProfilUrl!.isNotEmpty)
                        ? Image.network(
                            _fotoProfilUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => 
                                const Icon(Icons.person, size: 110, color: Color(0xFF7B8D9C)),
                          )
                        : const Icon(Icons.account_circle, size: 110, color: Color(0xFF7B8D9C)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.camera_alt_outlined, size: 18, color: Color(0xFF2C7D67)),
            label: Text('Ganti Foto Profil', style: GoogleFonts.poppins(color: const Color(0xFF2C7D67), fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildGradientButton({
    required VoidCallback onPressed,
    required String label,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2C7D67), Color(0xFF67B09F)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: MaterialButton(
        onPressed: onPressed,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildSkeletonProfileScreen() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSkeletonProfileHeader(),
            const SizedBox(height: 32),
            
            _buildSkeletonFormSection(
              title: 'Informasi Pribadi',
              count: 10,
            ),
            
            const SizedBox(height: 32),
            
            _buildSkeletonFormSection(
              title: 'Informasi Alamat',
              count: 6,
            ),

            const SizedBox(height: 40),
            _buildSkeletonButton(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonProfileHeader() {
    return Column(
      children: [
        CircleAvatar(
          radius: 60,
          backgroundColor: Colors.grey[300],
        ),
        const SizedBox(height: 16),
        Container(
          width: 150,
          height: 20,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ],
    );
  }

  Widget _buildSkeletonFormSection({required String title, required int count}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 150,
          height: 20,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(count, (index) => _buildSkeletonTextField()),
      ],
    );
  }

  Widget _buildSkeletonTextField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildSkeletonButton() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(30),
      ),
    );
  }
}
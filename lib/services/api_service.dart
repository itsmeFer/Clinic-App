import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final String _baseUrl = "https://admin.royal-klinik.cloud/api";

  // Helper method untuk handle response errors
  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.body.trim().startsWith('<') || 
        response.body.trim().startsWith('<!DOCTYPE')) {
      throw Exception('Server error: Received HTML instead of JSON');
    }

    try {
      final data = json.decode(response.body);
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      } else if (response.statusCode == 401) {
        // Handle specific error types for login
        if (data.containsKey('error_type')) {
          switch (data['error_type']) {
            case 'username_not_found':
              throw Exception('Username tidak ditemukan. Silakan periksa kembali atau daftar akun baru.');
            case 'wrong_password':
              throw Exception('Password yang Anda masukkan salah. Silakan coba lagi.');
            default:
              throw Exception(data['message'] ?? 'Username atau password salah');
          }
        } else {
          throw Exception(data['message'] ?? 'Username atau password salah');
        }
      } else if (response.statusCode == 422) {
        // Laravel validation errors
        String errorMessage = 'Data yang dimasukkan tidak valid';
        if (data.containsKey('message')) {
          errorMessage = data['message'];
        } else if (data.containsKey('errors')) {
          final errors = data['errors'] as Map<String, dynamic>;
          errorMessage = errors.values.first[0];
        }
        throw Exception(errorMessage);
      } else if (response.statusCode >= 500) {
        throw Exception('Server sedang mengalami masalah. Silakan coba lagi nanti.');
      } else {
        String errorMessage = 'Terjadi kesalahan';
        if (data.containsKey('message')) {
          errorMessage = data['message'];
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Data dari server tidak valid');
    }
  }

  // ========== FORGOT PASSWORD METHODS ==========

  /// Kirim OTP ke email untuk reset password
  Future<Map<String, dynamic>> sendOTP(String email) async {
    try {
      final url = Uri.parse('$_baseUrl/forgot-password/send-otp');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
        }),
      ).timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa koneksi Anda.');
    } on TimeoutException {
      throw Exception('Koneksi timeout. Silakan coba lagi.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  /// Check availability of username or email
  Future<Map<String, dynamic>> checkAvailability(String type, String value) async {
  try {
    print('=== CHECK AVAILABILITY DEBUG ===');
    print('URL: $_baseUrl/check-availability');
    print('Type: $type');
    print('Value: $value');
    
    final response = await http.post(
      Uri.parse('$_baseUrl/check-availability'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'type': type,
        'value': value,
      }),
    ).timeout(const Duration(seconds: 30));
    
    print('Response Status: ${response.statusCode}');
    print('Response Body: ${response.body}');
    
    return _handleResponse(response);
  } on SocketException catch (e) {
    print('SocketException: $e');
    throw Exception('Tidak ada koneksi internet. Periksa koneksi Anda.');
  } on TimeoutException catch (e) {
    print('TimeoutException: $e');
    throw Exception('Koneksi timeout. Silakan coba lagi.');
  } on http.ClientException catch (e) {
    print('ClientException: $e');
    throw Exception('Gagal terhubung ke server.');
  } catch (e) {
    print('Unknown Error: $e');
    throw Exception('Terjadi kesalahan: $e');
  }
}

  /// Verifikasi kode OTP
  Future<Map<String, dynamic>> verifyOTP(String email, String otp) async {
    try {
      final url = Uri.parse('$_baseUrl/forgot-password/verify-otp');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'otp': otp,
        }),
      ).timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa koneksi Anda.');
    } on TimeoutException {
      throw Exception('Koneksi timeout. Silakan coba lagi.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  /// Reset password dengan OTP
  Future<Map<String, dynamic>> resetPassword(String email, String otp, String newPassword) async {
    try {
      final url = Uri.parse('$_baseUrl/forgot-password/reset');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'otp': otp,
          'password': newPassword,
          'password_confirmation': newPassword,
        }),
      ).timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa koneksi Anda.');
    } on TimeoutException {
      throw Exception('Koneksi timeout. Silakan coba lagi.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  // ========== EXISTING METHODS ==========

  // Fungsi untuk REGISTER
  Future<Map<String, dynamic>> register(String username, String email, String password, String role) async {
    try {
      final url = Uri.parse('$_baseUrl/register');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
          'password_confirmation': password,
          'role': role,
        }),
      ).timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa koneksi Anda.');
    } on TimeoutException {
      throw Exception('Koneksi timeout. Silakan coba lagi.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  // Fungsi untuk LOGIN
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final url = Uri.parse('$_baseUrl/login');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 30));

      final data = _handleResponse(response);
      
      // Save to SharedPreferences only if login successful
      if (data['status'] == 'success') {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('authToken', data['data']['token']);
        await prefs.setString('role', data['data']['account']['role']);
        
        if (data['data']['account']['role'] == 'pasien') {
          await prefs.setString('idPasien', data['data']['account']['pasien_id'].toString());
        } else if (data['data']['account']['role'] == 'dokter') {
          if (data['data']['account']['tenaga_medis_id'] != null) {
            await prefs.setString('idTenagaMedis', data['data']['account']['tenaga_medis_id'].toString());
          }
        }
      }
      
      return data;
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa koneksi Anda.');
    } on TimeoutException {
      throw Exception('Koneksi timeout. Silakan coba lagi.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  // Fungsi untuk mengambil jadwal tenaga medis
  Future<List<dynamic>> getJadwalTenagaMedis(String token) async {
    try {
      final url = Uri.parse('$_baseUrl/tenaga-medis/jadwal');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = _handleResponse(response);
      return data['data'] ?? [];
    } on SocketException {
      throw Exception('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw Exception('Koneksi timeout.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  Future<Map<String, dynamic>> postFormPasien({
    required String keluhan,
    required String penjamin,
    required String metodePembayaran,
    String? namaRsPerujuk,
    String? namaDokterPerujuk,
    required String token,  
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/book-schedule');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',  
        },
        body: jsonEncode({
          'keluhan': keluhan,
          'penjamin': penjamin,
          'metode_pembayaran': metodePembayaran,
          'nama_rs_perujuk': namaRsPerujuk,
          'nama_dokter_perujuk': namaDokterPerujuk,
        }),
      ).timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } on SocketException {
      throw Exception('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw Exception('Koneksi timeout.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  Future<Map<String, dynamic>> getEmrPasien(String token, int kunjunganId) async {
    try {
      final url = Uri.parse('$_baseUrl/initesyadariferdi/$kunjunganId'); 
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = _handleResponse(response);
      return data['data'] ?? {};
    } on SocketException {
      throw Exception('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw Exception('Koneksi timeout.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  Future<List<dynamic>> getAllEmrPasien(String token, int idPasien) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/emr-pasien/$idPasien'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      final decodedBody = _handleResponse(response);

      if (decodedBody is Map && decodedBody.containsKey('data')) {
        return (decodedBody['data'] is List) ? decodedBody['data'] as List<dynamic> : [];
      } else if (decodedBody is List) {
        return decodedBody as List<dynamic>;
      } else {
        return [];
      }
    } on SocketException {
      throw Exception('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw Exception('Koneksi timeout.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  // ========== METHOD UNTUK DOKTER ==========

  // Get doctor profile
  Future<Map<String, dynamic>> getDoctorProfile(String token) async {
    try {
      final url = Uri.parse('$_baseUrl/profile');
      
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      print('===== PROFILE API DEBUG =====');
      print('URL: $url');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('============================');

      final data = _handleResponse(response);
      return data['data'] ?? {};
    } on SocketException {
      throw Exception('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw Exception('Koneksi timeout.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  // Get dashboard stats for doctor
  Future<Map<String, dynamic>> getDokterDashboardStats(String token) async {
    try {
      final url = Uri.parse('$_baseUrl/dokter/dashboard-stats');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = _handleResponse(response);
      return data['data'] ?? {};
    } on SocketException {
      throw Exception('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw Exception('Koneksi timeout.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  // Get today's patients for doctor
  Future<List<dynamic>> getTodayPatients(String token) async {
    try {
      final url = Uri.parse('$_baseUrl/dokter/today-patients');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = _handleResponse(response);
      return data['data'] ?? [];
    } on SocketException {
      throw Exception('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw Exception('Koneksi timeout.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  // Update patient status
  Future<Map<String, dynamic>> updatePatientStatus(String token, int kunjunganId, String status) async {
    try {
      final url = Uri.parse('$_baseUrl/dokter/patient-status/$kunjunganId');
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'status': status,
        }),
      ).timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } on SocketException {
      throw Exception('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw Exception('Koneksi timeout.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  // Submit examination
  Future<Map<String, dynamic>> submitExamination({
    required String token,
    required int kunjunganId,
    required String prosedur,
    required String informasiKondisi,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/dokter/submit-examination/$kunjunganId');
      
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'prosedur': prosedur,
          'informasi_kondisi': informasiKondisi,
        }),
      ).timeout(const Duration(seconds: 30));

      print('Submit Examination Status: ${response.statusCode}');
      print('Submit Examination Body: ${response.body}');

      return _handleResponse(response);
    } on SocketException {
      throw Exception('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw Exception('Koneksi timeout.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  // Get list obat
  Future<List<dynamic>> getObatList(String token) async {
    try {
      final url = Uri.parse('$_baseUrl/dokter/obat-list');
      
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = _handleResponse(response);
      return data['data'] ?? [];
    } on SocketException {
      throw Exception('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw Exception('Koneksi timeout.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  // Create prescription
  Future<Map<String, dynamic>> createPrescription({
    required String token,
    required int kunjunganId,
    required List<Map<String, dynamic>> resep,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/dokter/create-prescription/$kunjunganId');
      
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'resep': resep,
        }),
      ).timeout(const Duration(seconds: 30));

      print('Create Prescription Status: ${response.statusCode}');
      print('Create Prescription Body: ${response.body}');

      return _handleResponse(response);
    } on SocketException {
      throw Exception('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw Exception('Koneksi timeout.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  // Get prescriptions
  Future<List<dynamic>> getPrescriptions(String token, int kunjunganId) async {
    try {
      final url = Uri.parse('$_baseUrl/dokter/prescriptions/$kunjunganId');
      
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = _handleResponse(response);
      return data['data'] ?? [];
    } on SocketException {
      throw Exception('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw Exception('Koneksi timeout.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  // Get patient history
  Future<List<dynamic>> getPatientHistory(String token, {String search = ''}) async {
    try {
      final url = Uri.parse('$_baseUrl/dokter/patient-history?search=$search');
      
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = _handleResponse(response);
      return data['data'] ?? [];
    } on SocketException {
      throw Exception('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw Exception('Koneksi timeout.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }
  Future<Map<String, dynamic>> sendUsernameOTP(String email) async {
  try {
    final url = Uri.parse('$_baseUrl/forgot-username/send-otp');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'email': email,
      }),
    ).timeout(const Duration(seconds: 30));

    return _handleResponse(response);
  } on SocketException {
    throw Exception('Tidak ada koneksi internet. Periksa koneksi Anda.');
  } on TimeoutException {
    throw Exception('Koneksi timeout. Silakan coba lagi.');
  } on http.ClientException {
    throw Exception('Gagal terhubung ke server.');
  }
}

/// Verifikasi kode OTP untuk username
Future<Map<String, dynamic>> verifyUsernameOTP(String email, String otp) async {
  try {
    final url = Uri.parse('$_baseUrl/forgot-username/verify-otp');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'otp': otp,
      }),
    ).timeout(const Duration(seconds: 30));

    return _handleResponse(response);
  } on SocketException {
    throw Exception('Tidak ada koneksi internet. Periksa koneksi Anda.');
  } on TimeoutException {
    throw Exception('Koneksi timeout. Silakan coba lagi.');
  } on http.ClientException {
    throw Exception('Gagal terhubung ke server.');
  }
}

/// Update username dengan OTP
Future<Map<String, dynamic>> updateUsername(String email, String otp, String newUsername) async {
  try {
    final url = Uri.parse('$_baseUrl/forgot-username/update');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'otp': otp,
        'username': newUsername,
      }),
    ).timeout(const Duration(seconds: 30));

    return _handleResponse(response);
  } on SocketException {
    throw Exception('Tidak ada koneksi internet. Periksa koneksi Anda.');
  } on TimeoutException {
    throw Exception('Koneksi timeout. Silakan coba lagi.');
  } on http.ClientException {
    throw Exception('Gagal terhubung ke server.');
  }
}
}
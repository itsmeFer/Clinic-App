import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ForgotUsernameScreen extends StatefulWidget {
  const ForgotUsernameScreen({super.key});

  @override
  State<ForgotUsernameScreen> createState() => _ForgotUsernameScreenState();
}

class _ForgotUsernameScreenState extends State<ForgotUsernameScreen>
    with TickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _newUsernameController = TextEditingController();
  
  bool _isLoading = false;
  bool _isCheckingUsername = false;
  
  int _currentStep = 0;
  
  final ApiService _apiService = ApiService();
  
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutBack,
    ));
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    ));
    
    _startAnimations();
  }

  void _startAnimations() {
    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      _slideController.forward();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newUsernameController.dispose();
    _slideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _nextStep() {
    setState(() {
      if (_currentStep < 2) {
        _currentStep++;
      }
    });
  }

  void _prevStep() {
    setState(() {
      if (_currentStep > 0) {
        _currentStep--;
      }
    });
  }

  Future<void> _sendOTP() async {
    if (_emailController.text.trim().isEmpty) {
      _showErrorDialog("Silakan masukkan email Anda");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await _apiService.sendUsernameOTP(_emailController.text.trim());

      if (response['status'] == "success") {
        _showSuccessDialog("Kode OTP telah dikirim ke email Anda");
        _nextStep();
      } else {
        _showErrorDialog(response['message'] ?? "Gagal mengirim OTP");
      }
    } catch (e) {
      _showErrorDialog(e.toString().replaceAll('Exception: ', ''));
    }

    setState(() => _isLoading = false);
  }

  Future<void> _verifyOTP() async {
    if (_otpController.text.trim().isEmpty) {
      _showErrorDialog("Silakan masukkan kode OTP");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await _apiService.verifyUsernameOTP(
        _emailController.text.trim(),
        _otpController.text.trim(),
      );

      if (response['status'] == "success") {
        _showSuccessDialog("Kode OTP valid");
        _nextStep();
      } else {
        _showErrorDialog(response['message'] ?? "Kode OTP tidak valid");
      }
    } catch (e) {
      _showErrorDialog(e.toString().replaceAll('Exception: ', ''));
    }

    setState(() => _isLoading = false);
  }

  Future<void> _checkUsernameAvailability() async {
    if (_newUsernameController.text.trim().isEmpty) {
      return;
    }

    setState(() => _isCheckingUsername = true);

    try {
      final response = await _apiService.checkAvailability(
        'username',
        _newUsernameController.text.trim(),
      );

      if (response['status'] == 'success' && !response['available']) {
        _showErrorDialog("Username sudah digunakan. Silakan pilih username lain.");
      }
    } catch (e) {
      // Jika ada error checking, tidak perlu menampilkan error
      // karena user masih bisa mencoba submit
    }

    setState(() => _isCheckingUsername = false);
  }

Future<void> _updateUsername() async {
  final newUsername = _newUsernameController.text.trim();

  if (newUsername.isEmpty) {
    _showErrorDialog("Silakan isi username baru");
    return;
  }

  if (newUsername.length < 3) {
    _showErrorDialog("Username minimal 3 karakter");
    return;
  }

  setState(() => _isLoading = true);

  try {
    // 🔍 Cek dulu apakah username sudah ada
    final checkResponse = await _apiService.checkAvailability('username', newUsername);

    if (checkResponse['status'] == 'success' && checkResponse['available'] == false) {
      setState(() => _isLoading = false);
      _showErrorDialog("Username sudah digunakan. Silakan pilih username lain.");
      return; // ⛔ STOP di sini, jangan lanjut update
    }

    // ✅ Jika username belum digunakan, lanjut update
    final response = await _apiService.updateUsername(
      _emailController.text.trim(),
      _otpController.text.trim(),
      newUsername,
    );

    if (response['status'] == "success") {
      _showSuccessDialogThenNavigate(
        "Username berhasil diperbarui! Username baru Anda: $newUsername",
      );
    } else {
      _showErrorDialog(response['message'] ?? "Gagal memperbarui username");
    }
  } catch (e) {
    _showErrorDialog(e.toString().replaceAll('Exception: ', ''));
  }

  setState(() => _isLoading = false);
}


  void _showSuccessDialogThenNavigate(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFFF7F9FC),
        title: Text(
          "Berhasil",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.green[700]),
        ),
        content: Text(
          message,
          style: GoogleFonts.poppins(color: Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: Text(
              "OK",
              style: GoogleFonts.poppins(color: const Color(0xFF2C7D67), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFFF7F9FC),
        title: Text(
          "Error",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.red[700]),
        ),
        content: Text(
          message,
          style: GoogleFonts.poppins(color: Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              "Tutup",
              style: GoogleFonts.poppins(color: const Color(0xFF2C7D67), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFFF7F9FC),
        title: Text(
          "Berhasil",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.green[700]),
        ),
        content: Text(
          message,
          style: GoogleFonts.poppins(color: Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              "OK",
              style: GoogleFonts.poppins(color: const Color(0xFF2C7D67), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaleFactor: MediaQuery.of(context).textScaleFactor.clamp(0.8, 1.3),
      ),
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF0F3F7), Color(0xFFE6EBF0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Container(
                        padding: const EdgeInsets.all(32.0),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              spreadRadius: 2,
                              blurRadius: 20,
                              offset: const Offset(0, 15),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                if (_currentStep > 0)
                                  IconButton(
                                    onPressed: _prevStep,
                                    icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF2C7D67)),
                                    padding: EdgeInsets.zero,
                                  ),
                                const Spacer(),
                                _buildProgressIndicator(),
                              ],
                            ),
                            const SizedBox(height: 20),
                            
                            SizedBox(
                              height: 240,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Positioned(
                                    top: 10,
                                    right: 20,
                                    child: Container(
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(0xFF2C7D67).withOpacity(0.1),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 30,
                                    left: 30,
                                    child: Container(
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(0xFF67B09F).withOpacity(0.15),
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.person_search,
                                    size: 120,
                                    color: const Color(0xFF2C7D67).withOpacity(0.6),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            
                            _buildStepContent(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Row(
      children: List.generate(3, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: index <= _currentStep 
                ? const Color(0xFF2C7D67) 
                : Colors.grey[300],
          ),
        );
      }),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildEmailStep();
      case 1:
        return _buildOTPStep();
      case 2:
        return _buildNewUsernameStep();
      default:
        return _buildEmailStep();
    }
  }

  Widget _buildEmailStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Lupa Username?',
          style: GoogleFonts.poppins(
            fontSize: 26,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF2C7D67),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Text(
          'Masukkan email Anda untuk mengatur username baru',
          style: GoogleFonts.poppins(
            fontSize: 15,
            color: Colors.grey[600],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 40),
        _buildTextField(
          controller: _emailController,
          hintText: 'Email Address',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 32),
        _isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF2C7D67)))
            : _buildGradientButton(
                onPressed: _sendOTP,
                label: 'Kirim Kode OTP',
              ),
        const SizedBox(height: 20),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Kembali ke Login',
              style: GoogleFonts.poppins(
                color: const Color(0xFF2C7D67),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOTPStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Verifikasi OTP',
          style: GoogleFonts.poppins(
            fontSize: 26,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF2C7D67),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Text(
          'Masukkan kode 6 digit yang dikirim ke email Anda',
          style: GoogleFonts.poppins(
            fontSize: 15,
            color: Colors.grey[600],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 40),
        _buildTextField(
          controller: _otpController,
          hintText: 'Kode OTP (6 digit)',
          icon: Icons.security_outlined,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 32),
        _isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF2C7D67)))
            : _buildGradientButton(
                onPressed: _verifyOTP,
                label: 'Verifikasi OTP',
              ),
        const SizedBox(height: 20),
        Center(
          child: TextButton(
            onPressed: _sendOTP,
            child: Text(
              'Kirim Ulang Kode',
              style: GoogleFonts.poppins(
                color: const Color(0xFF2C7D67),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNewUsernameStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Username Baru',
          style: GoogleFonts.poppins(
            fontSize: 26,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF2C7D67),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Text(
          'Buat username baru untuk akun Anda',
          style: GoogleFonts.poppins(
            fontSize: 15,
            color: Colors.grey[600],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 40),
        _buildTextField(
          controller: _newUsernameController,
          hintText: 'Username Baru',
          icon: Icons.person_outline,
          onChanged: (value) {
            // Check availability after user stops typing for 1 second
            Future.delayed(const Duration(milliseconds: 1000), () {
              if (_newUsernameController.text == value && value.length >= 3) {
                _checkUsernameAvailability();
              }
            });
          },
          suffixIcon: _isCheckingUsername 
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF2C7D67),
                  ),
                )
              : null,
        ),
        const SizedBox(height: 16),
        Text(
          '• Username minimal 3 karakter\n• Gunakan huruf, angka, dan underscore\n• Tidak boleh menggunakan spasi',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 32),
        _isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF2C7D67)))
            : _buildGradientButton(
                onPressed: _updateUsername,
                label: 'Perbarui Username',
              ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
    Function(String)? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade300, width: 1.5),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        onChanged: onChanged,
        style: GoogleFonts.poppins(color: Colors.black87),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: GoogleFonts.poppins(color: Colors.grey[500]),
          prefixIcon: Icon(icon, color: const Color(0xFF2C7D67)),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        ),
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
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2C7D67).withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
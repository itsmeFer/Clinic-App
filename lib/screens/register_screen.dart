import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:primahealthy/screens/login_screen.dart';
import 'package:primahealthy/services/api_service.dart';
import 'package:primahealthy/components/home_wrapper.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'package:flutter_svg/flutter_svg.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> 
    with TickerProviderStateMixin {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  
  // Error states
  String? _usernameError;
  String? _emailError;
  Timer? _usernameDebounce;
  Timer? _emailDebounce;

  late final AnimationController _lottieController;
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _lottieController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    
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
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _lottieController.dispose();
    _slideController.dispose();
    _fadeController.dispose();
    _usernameDebounce?.cancel();
    _emailDebounce?.cancel();
    super.dispose();
  }

  Future<void> _checkUsernameAvailability(String username) async {
    if (username.isEmpty) {
      setState(() => _usernameError = null);
      return;
    }

    if (username.length < 3) {
      setState(() => _usernameError = 'Username minimal 3 karakter');
      return;
    }

    try {
      final result = await _apiService.checkAvailability('username', username);
      setState(() {
        _usernameError = result['available'] == false 
            ? 'Username sudah digunakan' 
            : null;
      });
    } catch (e) {
      // Ignore errors untuk real-time validation
    }
  }

  Future<void> _checkEmailAvailability(String email) async {
  if (email.isEmpty) {
    setState(() => _emailError = null);
    return;
  }

  email = email.trim();

  try {
    final result = await _apiService.checkAvailability('email', email);
    setState(() {
      _emailError = result['available'] == false 
          ? 'Email sudah terdaftar' 
          : null;
    });
  } catch (e) {
    // Ignore errors untuk real-time validation
  }
}

  void _handleRegister() async {
  // Validasi basic - hanya cek empty
  if (_usernameController.text.isEmpty || 
      _emailController.text.isEmpty ||
      _passwordController.text.isEmpty ||
      _confirmPasswordController.text.isEmpty) {
    _showErrorDialog('Form Tidak Lengkap', 'Harap isi semua field');
    return;
  }

  // Cek hanya error dari server (username/email sudah digunakan)
  if (_usernameError != null || _emailError != null) {
    _showErrorDialog('Data Tidak Valid', 'Perbaiki kesalahan pada form');
    return;
  }

  final password = _passwordController.text;
  final confirmPassword = _confirmPasswordController.text;

  if (password != confirmPassword) {
    _showErrorDialog('Registrasi Gagal', 'Password dan Konfirmasi Password tidak cocok.');
    return;
  }

  if (password.length < 8) {
    _showErrorDialog('Password Terlalu Pendek', 'Password minimal 8 karakter');
    return;
  }

  setState(() {
    _isLoading = true;
  });

  final username = _usernameController.text.trim();
  final email = _emailController.text.trim();

  try {
    final responseData = await _apiService.register(username, email, password, 'pasien');

    setState(() {
      _isLoading = false;
    });

    if (responseData['status'] == 'success') {
      final account = responseData['data']['account'];
      final token = responseData['data']['token'];
      
      final pasienId = responseData['data']['pasien_id']?.toString() ?? '';

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('authToken', token);
      await prefs.setString('role', account['role']);
      
      if (pasienId.isNotEmpty) {
        await prefs.setString('idPasien', pasienId);
      }
      
      await prefs.setString('username', account['username']);
      await prefs.setString('email', account['email']);

      _showSuccessDialog('Registrasi Berhasil!', 'Selamat datang, ${account['username']}!');
    } else {
      String message = responseData['message'] ?? 'Registrasi gagal, coba lagi.';
      if (responseData.containsKey('errors')) {
        message = responseData['errors'].values.first.first;
      }
      _showErrorDialog('Registrasi Gagal', message);
    }
  } catch (e) {
    setState(() {
      _isLoading = false;
    });
    _showErrorDialog('Terjadi Kesalahan', 'Gagal terhubung ke server. Periksa koneksi internet Anda.');
  }
}

  void _showSuccessDialog(String title, String content) {
    showDialog(
      context: context,
      barrierDismissible: false, 
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFFF7F9FC),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset(
              'assets/animations/Complete.json',
              width: 150,
              height: 150,
              repeat: true,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 20, color: const Color(0xFF2C7D67)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              content,
              style: GoogleFonts.poppins(color: Colors.black54),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 6), () {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeWrapper()),
      );
    });
  }

  void _showErrorDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFFF7F9FC),
        title: Text(
          title,
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.red[700]),
        ),
        content: Text(
          content,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                          // Back button
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => Navigator.of(context).pop(),
                                icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF2C7D67)),
                                padding: EdgeInsets.zero,
                              ),
                              const Spacer(),
                            ],
                          ),
                          const SizedBox(height: 10),
                          
                          // Animation area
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
                                Positioned(
                                  top: 20,
                                  right: 10,
                                  child: SvgPicture.asset(
                                    'assets/vector/register.svg',
                                    width: 200,
                                    height: 180,
                                    colorFilter: ColorFilter.mode(
                                      const Color(0xFF2C7D67).withOpacity(0.2),
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                ),
                                Lottie.asset(
                                  'assets/animations/Register.json',
                                  controller: _lottieController,
                                  onLoaded: (composition) {
                                    _lottieController.duration = composition.duration;
                                    _lottieController.repeat();
                                  },
                                  height: 240,
                                  width: 240,
                                  fit: BoxFit.contain,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          
                          // Title and subtitle
                          Text(
                            'Daftar Akun Baru',
                            style: GoogleFonts.poppins(
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF2C7D67),
                            ),
                            textAlign: TextAlign.start,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Buat akun Anda untuk melanjutkan',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.grey[600],
                            ),
                            textAlign: TextAlign.start,
                          ),
                          const SizedBox(height: 40),
                          
                          // Form fields
                          _buildTextField(
                            controller: _usernameController,
                            hintText: 'Nama Pengguna',
                            icon: Icons.person_outline,
                            errorText: _usernameError,
                            onChanged: (value) {
                              _usernameDebounce?.cancel();
                              _usernameDebounce = Timer(const Duration(milliseconds: 500), () {
                                _checkUsernameAvailability(value);
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _emailController,
                            hintText: 'Email',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            errorText: _emailError,
                            onChanged: (value) {
                              _emailDebounce?.cancel();
                              _emailDebounce = Timer(const Duration(milliseconds: 500), () {
                                _checkEmailAvailability(value);
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _passwordController,
                            hintText: 'Password',
                            icon: Icons.lock_outline,
                            obscureText: !_isPasswordVisible,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                color: Colors.grey[600],
                              ),
                              onPressed: () {
                                setState(() {
                                  _isPasswordVisible = !_isPasswordVisible;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _confirmPasswordController,
                            hintText: 'Konfirmasi Password',
                            icon: Icons.lock_outline,
                            obscureText: !_isConfirmPasswordVisible,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                color: Colors.grey[600],
                              ),
                              onPressed: () {
                                setState(() {
                                  _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 32),
                          
                          // Register button
                          _isLoading
                              ? const Center(child: CircularProgressIndicator(color: Color(0xFF2C7D67)))
                              : _buildGradientButton(
                                  onPressed: _handleRegister,
                                  label: 'Daftar',
                                ),
                          const SizedBox(height: 20),
                          
                          // Login link
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Sudah punya akun?',
                                style: GoogleFonts.poppins(color: Colors.grey[600]),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (context) => const LoginScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Login',
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFF2C7D67),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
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
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
    String? errorText,
    Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: errorText != null ? Colors.red : Colors.grey.shade300,
              width: 1.5,
            ),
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
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 4),
            child: Text(
              errorText,
              style: GoogleFonts.poppins(
                color: Colors.red[700],
                fontSize: 12,
              ),
            ),
          ),
      ],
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}
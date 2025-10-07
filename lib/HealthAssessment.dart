import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class HealthAssessment extends StatefulWidget {
  const HealthAssessment({super.key});

  @override
  State<HealthAssessment> createState() => _HealthAssessmentState();
}

class _HealthAssessmentState extends State<HealthAssessment> {
  @override
  Widget build(BuildContext context) {
    // ambil ukuran layar
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Center(
        child: SingleChildScrollView( // biar aman di layar kecil
          padding: EdgeInsets.symmetric(horizontal: width * 0.08),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animasi Lottie responsif
              Lottie.asset(
                'assets/animations/ComingSoon.json',
                width: width * 0.6, // 60% dari lebar layar
                height: height * 0.3, // 30% dari tinggi layar
                fit: BoxFit.contain,
              ),
              SizedBox(height: height * 0.03),

              // Judul
              Text(
                'Fitur Segera Hadir 🚀',
                style: TextStyle(
                  fontSize: width * 0.055, // relatif ke lebar layar
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey[900],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: height * 0.01),

              // Subteks
              Text(
                'Kami sedang menyiapkan sesuatu yang menarik\nTunggu update berikutnya ya!',
                style: TextStyle(
                  fontSize: width * 0.04,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: height * 0.04),

              // Tombol responsif
              SizedBox(
                width: width * 0.5,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: width * 0.05,
                      vertical: height * 0.018,
                    ),
                  ),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  label: Text(
                    "Kembali",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: width * 0.045,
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
}

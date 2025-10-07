// lib/components/animated_search_field.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AnimatedSearchField extends StatefulWidget {
  const AnimatedSearchField({super.key});

  @override
  State<AnimatedSearchField> createState() => _AnimatedSearchFieldState();
}

class _AnimatedSearchFieldState extends State<AnimatedSearchField>
    with TickerProviderStateMixin {
  final List<String> _placeholderTexts = [
    'Cari spesialis, dokter...',
    'Cari klinik, rumah sakit...',
    'Cari jadwal konsultasi...',
  ];

  late final AnimationController _textController;
  late Animation<int> _textAnimation;
  int _currentTextIndex = 0;

  @override
  void initState() {
    super.initState();
    _initTypingAnimation();
  }

  void _initTypingAnimation() {
  _textController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2500),
  );
  _textAnimation = IntTween(
    begin: 0,
    end: _placeholderTexts[_currentTextIndex].length,
  ).animate(_textController);

  _textController.addStatusListener((status) {
    if (status == AnimationStatus.completed) {
      // Tunggu sebentar, lalu langsung ganti ke teks berikut
      Future.delayed(const Duration(milliseconds: 2000), () {
        if (mounted) {
          setState(() {
            _currentTextIndex =
                (_currentTextIndex + 1) % _placeholderTexts.length;
            _textAnimation = IntTween(
              begin: 0,
              end: _placeholderTexts[_currentTextIndex].length,
            ).animate(_textController);
          });
          _textController.forward(from: 0.0); // langsung ngetik teks berikut
        }
      });
    }
  });

  _textController.forward();
}


  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Color(0xFF2C7D67)),
          const SizedBox(width: 8),
          Expanded(
            child: SizedBox(
              height: 50,
              child: Align(
                alignment: Alignment.centerLeft,
                child: AnimatedBuilder(
                  animation: _textAnimation,
                  builder: (context, child) {
                    final String currentText =
                        _placeholderTexts[_currentTextIndex];
                    final String displayedText =
                        currentText.substring(0, _textAnimation.value);
                    return Text(
                      displayedText,
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF5A6F7B),
                        fontSize: 16,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

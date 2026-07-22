import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'presentation_provider.dart';

class PresentationScreen extends StatefulWidget {
  const PresentationScreen({super.key});

  @override
  State<PresentationScreen> createState() => _PresentationScreenState();
}

class _PresentationScreenState extends State<PresentationScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Start at the currently selected slide in the editor, or slide 0
    final provider = context.read<PresentationProvider>();
    final currentId = provider.selectedSlideId;
    if (currentId != null) {
      final idx = provider.slides.indexWhere((s) => s.id == currentId);
      if (idx != -1) {
        _currentIndex = idx;
      }
    }
  }

  void _nextSlide() {
    final provider = context.read<PresentationProvider>();
    if (_currentIndex < provider.slides.length - 1) {
      setState(() {
        _currentIndex++;
      });
    }
  }

  void _prevSlide() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PresentationProvider>();
    final slides = provider.slides;

    if (slides.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Presentation')),
        body: const Center(child: Text('No slides to present.')),
      );
    }

    final slide = slides[_currentIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: GestureDetector(
          onTap: _nextSlide,
          onHorizontalDragEnd: (details) {
            if (details.primaryVelocity! < 0) {
              _nextSlide();
            } else if (details.primaryVelocity! > 0) {
              _prevSlide();
            }
          },
          child: Stack(
            children: [
              Center(
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Container(
                    color: Colors.white,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Stack(
                          children: slide.elements.map((el) {
                            return Positioned(
                              left: el.x * constraints.maxWidth,
                              top: el.y * constraints.maxHeight,
                              child: Text(
                                el.text,
                                style: TextStyle(
                                  fontSize: el.fontSize,
                                  color: el.color,
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ),
                ),
              ),
              // Navigation controls overlay
              Positioned(
                bottom: 16,
                left: 16,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white54),
                  onPressed: _currentIndex > 0 ? _prevSlide : null,
                ),
              ),
              Positioned(
                bottom: 16,
                right: 16,
                child: IconButton(
                  icon: const Icon(Icons.arrow_forward, color: Colors.white54),
                  onPressed: _currentIndex < slides.length - 1 ? _nextSlide : null,
                ),
              ),
              Positioned(
                top: 16,
                left: 16,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white54),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

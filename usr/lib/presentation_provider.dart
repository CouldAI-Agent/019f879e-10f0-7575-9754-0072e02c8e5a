import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'models.dart';

class PresentationProvider extends ChangeNotifier {
  List<Slide> slides = [Slide(id: 'slide-1')];
  int currentSlideIndex = 0;
  String? selectedElementId;

  Slide get currentSlide => slides[currentSlideIndex];

  void addSlide() {
    slides.add(Slide(id: 'slide-${DateTime.now().millisecondsSinceEpoch}'));
    currentSlideIndex = slides.length - 1;
    selectedElementId = null;
    notifyListeners();
  }

  void selectSlide(int index) {
    if (index >= 0 && index < slides.length) {
      currentSlideIndex = index;
      selectedElementId = null;
      notifyListeners();
    }
  }

  void deleteSlide(int index) {
    if (slides.length > 1) {
      slides.removeAt(index);
      if (currentSlideIndex >= slides.length) {
        currentSlideIndex = slides.length - 1;
      }
      selectedElementId = null;
      notifyListeners();
    }
  }

  void addTextElement() {
    currentSlide.elements.add(SlideElement(
      id: 'element-${DateTime.now().millisecondsSinceEpoch}',
    ));
    notifyListeners();
  }

  void updateElementPosition(String elementId, Offset delta) {
    final element = currentSlide.elements.firstWhere((e) => e.id == elementId);
    element.position += delta;
    notifyListeners();
  }
  
  void updateElementText(String elementId, String newText) {
    final element = currentSlide.elements.firstWhere((e) => e.id == elementId);
    element.text = newText;
    notifyListeners();
  }

  void selectElement(String? elementId) {
    selectedElementId = elementId;
    notifyListeners();
  }
  
  void deleteSelectedElement() {
    if (selectedElementId != null) {
      currentSlide.elements.removeWhere((e) => e.id == selectedElementId);
      selectedElementId = null;
      notifyListeners();
    }
  }
}

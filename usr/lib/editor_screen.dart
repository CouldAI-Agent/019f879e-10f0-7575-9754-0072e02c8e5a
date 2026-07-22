import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'presentation_provider.dart';
import 'models.dart';
import 'presentation_screen.dart';

class EditorScreen extends StatelessWidget {
  const EditorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Slide Editor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_arrow),
            tooltip: 'Present',
            onPressed: () {
              Navigator.pushNamed(context, '/present');
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 600) {
            // Mobile layout
            return Column(
              children: [
                const Expanded(
                  flex: 3,
                  child: SlideCanvas(),
                ),
                const Divider(height: 1),
                Expanded(
                  flex: 1,
                  child: Container(
                    color: Colors.grey[100],
                    child: const SlideList(isHorizontal: true),
                  ),
                ),
              ],
            );
          } else {
            // Desktop layout
            return Row(
              children: [
                SizedBox(
                  width: 200,
                  child: Container(
                    color: Colors.grey[100],
                    child: const SlideList(isHorizontal: false),
                  ),
                ),
                const VerticalDivider(width: 1),
                const Expanded(
                  child: SlideCanvas(),
                ),
              ],
            );
          }
        },
      ),
    );
  }
}

class SlideList extends StatelessWidget {
  final bool isHorizontal;
  const SlideList({super.key, required this.isHorizontal});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PresentationProvider>();
    final slides = provider.slides;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: ElevatedButton.icon(
            onPressed: () {
              provider.addSlide();
            },
            icon: const Icon(Icons.add),
            label: const Text('New Slide'),
          ),
        ),
        Expanded(
          child: ListView.builder(
            scrollDirection: isHorizontal ? Axis.horizontal : Axis.vertical,
            itemCount: slides.length,
            itemBuilder: (context, index) {
              final slide = slides[index];
              final isSelected = slide.id == provider.selectedSlideId;
              return InkWell(
                onTap: () {
                  provider.selectSlide(slide.id);
                },
                child: Container(
                  width: isHorizontal ? 120 : null,
                  height: isHorizontal ? null : 100,
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isSelected ? Colors.blue : Colors.grey,
                      width: isSelected ? 2 : 1,
                    ),
                    color: Colors.white,
                  ),
                  child: Center(
                    child: Text('Slide ${index + 1}'),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class SlideCanvas extends StatelessWidget {
  const SlideCanvas({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PresentationProvider>();
    final slide = provider.selectedSlide;

    if (slide == null) {
      return const Center(child: Text('No slide selected'));
    }

    return Column(
      children: [
        // Toolbar
        Container(
          padding: const EdgeInsets.all(8),
          color: Colors.grey[200],
          child: Row(
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  provider.addTextElementToCurrentSlide('New Text');
                },
                icon: const Icon(Icons.text_fields),
                label: const Text('Add Text'),
              ),
              const SizedBox(width: 8),
              if (provider.selectedElementId != null) ...[
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    provider.deleteSelectedElement();
                  },
                ),
              ]
            ],
          ),
        ),
        const Divider(height: 1),
        // Canvas area
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      spreadRadius: 2,
                    )
                  ],
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      children: slide.elements.map((el) {
                        final isSelected = el.id == provider.selectedElementId;
                        return Positioned(
                          left: el.x * constraints.maxWidth,
                          top: el.y * constraints.maxHeight,
                          child: GestureDetector(
                            onTap: () {
                              provider.selectElement(el.id);
                            },
                            onPanUpdate: (details) {
                              provider.selectElement(el.id);
                              final newX = el.x + details.delta.dx / constraints.maxWidth;
                              final newY = el.y + details.delta.dy / constraints.maxHeight;
                              provider.updateElementPosition(el.id, newX, newY);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isSelected ? Colors.blue : Colors.transparent,
                                  width: 2,
                                  style: BorderStyle.solid,
                                ),
                              ),
                              child: Text(
                                el.text,
                                style: TextStyle(
                                  fontSize: el.fontSize,
                                  color: el.color,
                                ),
                              ),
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
        ),
      ],
    );
  }
}

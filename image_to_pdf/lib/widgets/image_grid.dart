import 'dart:io';
import 'package:flutter/material.dart';

class ImageGrid extends StatelessWidget {
  final List<File> images;
  final void Function(int index) onRemove;
  final void Function(int oldIndex, int newIndex) onReorder;

  const ImageGrid({
    super.key,
    required this.images,
    required this.onRemove,
    required this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    return ReorderableListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      onReorder: onReorder,
      buildDefaultDragHandles: false,
      children: [
        SizedBox(
          key: const ValueKey('grid_wrapper'),
          width: double.infinity,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(images.length, (index) {
              final tileSize =
                  (MediaQuery.of(context).size.width - 24 - 16) / 3;
              return ReorderableDragStartListener(
                index: index,
                key: ValueKey(images[index].path + index.toString()),
                child: SizedBox(
                  width: tileSize,
                  height: tileSize,
                  child: _ImageTile(
                    image: images[index],
                    index: index,
                    onRemove: () => onRemove(index),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _ImageTile extends StatelessWidget {
  final File image;
  final int index;
  final VoidCallback onRemove;

  const _ImageTile({
    required this.image,
    required this.index,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Image
          Image.file(image, fit: BoxFit.cover, cacheWidth: 300),

          // Gradient overlay
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.45),
                  Colors.transparent,
                  Colors.black.withOpacity(0.3),
                ],
                stops: const [0.0, 0.4, 1.0],
              ),
            ),
          ),

          // Border
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withOpacity(0.08),
                width: 1,
              ),
            ),
          ),

          // Page number badge
          Positioned(
            top: 7,
            right: 7,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7C6FFF), Color(0xFF4FC3F7)],
                ),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7C6FFF).withOpacity(0.4),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),

          // Remove button
          Positioned(
            top: 5,
            left: 5,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(
                  color: Color(0xFFFF5252),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: const Icon(Icons.close_rounded,
                    color: Colors.white, size: 15),
              ),
            ),
          ),

          // Drag handle
          Positioned(
            bottom: 6,
            right: 6,
            child: Icon(
              Icons.drag_indicator_rounded,
              color: Colors.white.withOpacity(0.6),
              size: 16,
            ),
          ),
        ],
      ),
    );
  }
}

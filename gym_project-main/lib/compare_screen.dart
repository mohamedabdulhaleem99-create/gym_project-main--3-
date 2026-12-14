import 'dart:io';

import 'package:flutter/material.dart';

import 'photo_db.dart';

class PhotoImage extends StatelessWidget {
  final String path;
  final BoxFit fit;

  const PhotoImage(
    this.path, {
    super.key,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (path.startsWith('http')) {
      return Image.network(path, fit: fit);
    }
    return Image.file(File(path), fit: fit);
  }
}

class CompareScreen extends StatelessWidget {
  final ProgressPhoto before;
  final ProgressPhoto after;

  const CompareScreen({
    super.key,
    required this.before,
    required this.after,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress Comparison'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 800;
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isWide ? 900 : double.infinity,
              ),
              child: Padding(
                padding: EdgeInsets.all(isWide ? 24 : 8),
                child: Row(
                  children: [
                    Expanded(
                      child: CompareSide(
                        label: 'Before',
                        photo: before,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: CompareSide(
                        label: 'After',
                        photo: after,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class CompareSide extends StatelessWidget {
  final String label;
  final ProgressPhoto photo;

  const CompareSide({
    super.key,
    required this.label,
    required this.photo,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: textTheme.titleLarge),
        Text(photo.dateLabel, style: textTheme.bodySmall),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: 3 / 4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: PhotoImage(photo.path),
          ),
        ),
      ],
    );
  }
}

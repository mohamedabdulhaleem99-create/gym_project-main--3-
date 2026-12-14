import 'package:flutter/material.dart';

import 'camera_screen.dart';
import 'compare_screen.dart';
import 'photo_db.dart';

class ProgressPhotoScreen extends StatefulWidget {
  const ProgressPhotoScreen({super.key});

  @override
  State<ProgressPhotoScreen> createState() => _ProgressPhotoScreenState();
}

class _ProgressPhotoScreenState extends State<ProgressPhotoScreen> {
  List<ProgressPhoto> photos = [];

  @override
  void initState() {
    super.initState();
    loadPhotos();
  }

  Future<void> loadPhotos() async {
    final result = await PhotoDb.all();
    if (mounted) {
      setState(() => photos = result);
    }
  }

  Future<void> openCamera() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CameraScreen()),
    );
    loadPhotos();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 800;
        final columns = (constraints.maxWidth / 180).floor().clamp(2, 6);

        final grid = photos.isEmpty
            ? const Center(
                child: Text(
                  'No photos yet. Tap the camera button to get started!',
                  textAlign: TextAlign.center,
                ),
              )
            : GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 3 / 4,
                ),
                itemCount: photos.length,
                itemBuilder: (_, index) {
                  return PhotoTile(
                    photo: photos[index],
                    onTap: () {
                      if (photos.length < 2 || index == 0) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CompareScreen(
                            before: photos[index],
                            after: photos.first,
                          ),
                        ),
                      );
                    },
                  );
                },
              );

        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                SizedBox(
                  width: 280,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LiftIQ',
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                        const SizedBox(height: 8),
                        Text('Progress Photos: ${photos.length}'),
                        const Spacer(),
                        FilledButton.icon(
                          onPressed: openCamera,
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Take a Photo'),
                        ),
                      ],
                    ),
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: grid),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Progress Photos')),
          body: grid,
          floatingActionButton: FloatingActionButton(
            onPressed: openCamera,
            child: const Icon(Icons.camera_alt),
          ),
        );
      },
    );
  }
}

class PhotoTile extends StatelessWidget {
  final ProgressPhoto photo;
  final VoidCallback onTap;

  const PhotoTile({super.key, required this.photo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PhotoImage(photo.path),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                color: scheme.surface.withValues(alpha: 0.8),
                padding: const EdgeInsets.all(6),
                child: Text(
                  photo.dateLabel,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurface, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

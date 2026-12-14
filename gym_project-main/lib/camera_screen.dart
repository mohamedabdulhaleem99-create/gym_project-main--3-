import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'compare_screen.dart';
import 'photo_db.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? controller;
  StreamSubscription<AccelerometerEvent>? subscription;
  ProgressPhoto? lastPhoto;
  bool isLevel = false;
  bool isBusy = false;
  String? error;

  static const double maxSideTilt = 0.8;
  static const double maxFrontTilt = 1.2;

  @override
  void initState() {
    super.initState();
    initializeCamera();
  }

  Future<void> initializeCamera() async {
    CameraController? cameraController;
    try {
      final available = await availableCameras();
      if (available.isEmpty) {
        if (mounted) {
          setState(() => error = 'No camera available on this device.');
        }
        return;
      }

      cameraController = CameraController(
        available.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await cameraController.initialize();

      List<ProgressPhoto> photos = [];
      try {
        photos = await PhotoDb.all();
      } catch (_) {
        // A database problem must not prevent the camera from opening.
        photos = [];
      }
      subscription = accelerometerEventStream().listen((event) {
        final level =
            event.x.abs() < maxSideTilt && event.y.abs() < maxFrontTilt;
        if (level != isLevel && mounted) {
          setState(() => isLevel = level);
        }
      });

      if (!mounted) {
        await cameraController.dispose();
        return;
      }

      setState(() {
        controller = cameraController;
        lastPhoto = photos.isNotEmpty ? photos.first : null;
      });
    } catch (e) {
      await cameraController?.dispose();
      if (mounted) {
        setState(() => error = 'Unable to start camera: $e');
      }
    }
  }

  @override
  void dispose() {
    subscription?.cancel();
    controller?.dispose();
    super.dispose();
  }

  Future<void> capturePhoto() async {
    final camera = controller;
    if (camera == null || isBusy) return;

    setState(() => isBusy = true);
    try {
      final shot = await camera.takePicture();
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'progress_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedFile = await File(shot.path)
          .copy(p.join(directory.path, fileName));

      final path = await uploadToCloud(savedFile);
      final photo = ProgressPhoto(path: path, date: DateTime.now());
      await PhotoDb.insert(photo);

      if (!mounted) return;
      if (lastPhoto == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'First photo saved! Take another photo later to compare your progress.',
            ),
          ),
        );
        Navigator.pop(context);
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => CompareScreen(before: lastPhoto!, after: photo),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Something went wrong: $e')));
        setState(() => isBusy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final camera = controller;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('Progress Photo')),
      body: SafeArea(
        child: error != null
            ? Center(
                child: Text(
                  error!,
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              )
            : camera == null || !camera.value.isInitialized
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  TiltBanner(isLevel: isLevel),
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: camera.value.aspectRatio,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CameraPreview(camera),
                            if (lastPhoto != null)
                              IgnorePointer(
                                child: Opacity(
                                  opacity: 0.3,
                                  child: PhotoImage(lastPhoto!.path),
                                ),
                              ),
                            GuidePainterWidget(isLevel: isLevel),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: CaptureButton(
                      enabled: isLevel && !isBusy,
                      busy: isBusy,
                      onPressed: capturePhoto,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class TiltBanner extends StatelessWidget {
  final bool isLevel;

  const TiltBanner({super.key, required this.isLevel});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: isLevel ? Colors.green.shade700 : Colors.red.shade700,
      child: Text(
        isLevel
            ? 'Phone is level - Ready to take a photo!'
            : 'Phone is tilted - Adjust your position.',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class CaptureButton extends StatelessWidget {
  final bool enabled;
  final bool busy;
  final VoidCallback onPressed;

  const CaptureButton({
    super.key,
    required this.enabled,
    required this.busy,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: enabled ? onPressed : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: enabled ? scheme.primary : Colors.grey.shade700,
          border: Border.all(color: Colors.white, width: 4),
        ),
        child: busy
            ? const Padding(
                padding: EdgeInsets.all(22),
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.camera_alt, color: Colors.white, size: 30),
      ),
    );
  }
}

class GuidePainterWidget extends StatelessWidget {
  final bool isLevel;

  const GuidePainterWidget({super.key, required this.isLevel});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: GuidePainter(isLevel));
  }
}

class GuidePainter extends CustomPainter {
  final bool isLevel;

  GuidePainter(this.isLevel);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (isLevel ? Colors.greenAccent : Colors.white).withValues(
        alpha: 0.8,
      )
      ..strokeWidth = 1.5;

    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      paint,
    );

    final marks = <double, String>{
      0.10: 'Head',
      0.28: 'Shoulders',
      0.55: 'Waist',
      0.92: 'Legs',
    };

    marks.forEach((ratio, label) {
      final y = size.height * ratio;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);

      final textPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            shadows: [Shadow(blurRadius: 4, color: Colors.black)],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(canvas, Offset(8, y - textPainter.height - 2));
    });
  }

  @override
  bool shouldRepaint(GuidePainter oldDelegate) {
    return oldDelegate.isLevel != isLevel;
  }
}

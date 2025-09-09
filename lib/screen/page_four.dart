import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:tflite/tflite.dart';

class PageFour extends StatefulWidget {
  const PageFour({super.key});

  @override
  State<PageFour> createState() => _PageFourState();
}

class _PageFourState extends State<PageFour> {
  CameraController? _cameraController;
  Future<void>? _initializeControllerFuture;
  String translatedText = 'Waiting for sign...';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _loadModel();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
    );

    _cameraController = CameraController(frontCamera, ResolutionPreset.medium);
    _initializeControllerFuture = _cameraController!.initialize();
    await _initializeControllerFuture;

    // Start processing every 2 seconds after camera initializes
    _timer = Timer.periodic(Duration(seconds: 2), (_) => _captureAndClassify());
    setState(() {});
  }

  Future<void> _loadModel() async {
    await Tflite.loadModel(
      model: 'assets/model.tflite',
      labels: 'assets/labels.txt',
    );
  }

  Future<void> _captureAndClassify() async {
    if (!_cameraController!.value.isInitialized ||
        _cameraController!.value.isTakingPicture) {
      return;
    }

    try {
      final image = await _cameraController!.takePicture();
      await _runModelOnImage(File(image.path));
    } catch (e) {
      print('Error capturing/classifying: $e');
    }
  }

  Future<void> _runModelOnImage(File imageFile) async {
    final recognitions = await Tflite.runModelOnImage(
      path: imageFile.path,
      imageMean: 127.5,
      imageStd: 127.5,
      numResults: 1,
      threshold: 0.5,
    );

    if (recognitions != null && recognitions.isNotEmpty) {
      setState(() {
        translatedText = recognitions[0]['label'];
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cameraController?.dispose();
    Tflite.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.lightBlue,
        foregroundColor: Colors.white,
        title: const Text('Tagasalin'),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 1,
            child:
                _initializeControllerFuture == null
                    ? const Center(child: CircularProgressIndicator())
                    : FutureBuilder<void>(
                      future: _initializeControllerFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done) {
                          return SizedBox.expand(
                            child: FittedBox(
                              fit: BoxFit.cover,
                              child: SizedBox(
                                width:
                                    _cameraController!
                                        .value
                                        .previewSize!
                                        .height,
                                height:
                                    _cameraController!.value.previewSize!.width,
                                child: CameraPreview(_cameraController!),
                              ),
                            ),
                          );
                        } else if (snapshot.hasError) {
                          return const Center(child: Text("Camera error"));
                        } else {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                      },
                    ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.white,
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              child: Text(
                translatedText,
                style: const TextStyle(fontSize: 24),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

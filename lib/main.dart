import 'dart:async';
import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'face_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cameras = await availableCameras();
  final firstCamera = cameras.first;

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => FaceProvider())],
      child: MyApp(camera: firstCamera),
    ),
  );
}

class MyApp extends StatelessWidget {
  final CameraDescription camera;
  const MyApp({super.key, required this.camera});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Face Stream Recognition',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: CameraScreen(camera: camera),
    );
  }
}

class CameraScreen extends StatefulWidget {
  final CameraDescription camera;
  const CameraScreen({super.key, required this.camera});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  Timer? _timer;
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = CameraController(widget.camera, ResolutionPreset.medium);
    _initializeControllerFuture = _controller.initialize();

    _initializeControllerFuture.then((_) {
      _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
        _captureAndSend(context);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<String?> _takeBase64Image() async {
    if (!_controller.value.isInitialized || _controller.value.isTakingPicture) {
      return null;
    }

    final picture = await _controller.takePicture();
    final bytes = await picture.readAsBytes();
    return base64Encode(bytes);
  }

  Future<void> _captureAndSend(BuildContext context) async {
    final base64Image = await _takeBase64Image();
    if (base64Image == null) return;

    await Provider.of<FaceProvider>(
      context,
      listen: false,
    ).sendFrame(base64Image);
  }

  Future<void> _registerFace(BuildContext context) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final base64Image = await _takeBase64Image();
    if (base64Image == null) return;

    final result = await Provider.of<FaceProvider>(
      context,
      listen: false,
    ).registerFace(name, base64Image);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(result["message"] ?? "Error")));

    // clear field setelah berhasil
    _nameController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final faceProvider = Provider.of<FaceProvider>(context);

    final isUnknown = faceProvider.apiMessage == "Wajah tidak dikenal.";

    return Scaffold(
      appBar: AppBar(title: const Text("Face Stream Recognition")),
      body: Column(
        children: [
          FutureBuilder<void>(
            future: _initializeControllerFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                return AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: CameraPreview(_controller),
                );
              } else {
                return const Center(child: CircularProgressIndicator());
              }
            },
          ),
          const SizedBox(height: 20),
          faceProvider.isLoading
              ? const CircularProgressIndicator()
              : Text(
                  faceProvider.apiMessage ?? "❌ Belum ada wajah terdeteksi",
                  style: const TextStyle(fontSize: 18),
                ),
          const SizedBox(height: 20),

          // kalau wajah tidak dikenal → tampilkan form daftar
          if (isUnknown) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "Nama untuk daftar wajah",
                ),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => _registerFace(context),
              child: const Text("Daftarkan Wajah"),
            ),
          ],
        ],
      ),
    );
  }
}

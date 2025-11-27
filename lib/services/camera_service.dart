import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class CameraService extends ChangeNotifier {
  CameraController? _controller;
  bool _isInitialized = false;
  bool _isRecording = false;
  List<CameraDescription> _cameras = [];

  CameraController? get controller => _controller;
  bool get isInitialized => _isInitialized;
  bool get isRecording => _isRecording;
  List<CameraDescription> get cameras => _cameras;

  Future<void> initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) return;

      _controller = CameraController(
        _cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _controller!.initialize();
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing camera: $e');
      // For web compatibility, set as initialized even if camera fails
      if (kIsWeb) {
        _isInitialized = true;
        notifyListeners();
      }
    }
  }

  Future<File?> takePicture() async {
    if (!_isInitialized || _controller == null) return null;

    try {
      final XFile image = await _controller!.takePicture();
      return File(image.path);
    } catch (e) {
      debugPrint('Error taking picture: $e');
      return null;
    }
  }

  Future<String?> startVideoRecording() async {
    if (!_isInitialized || _controller == null) return null;

    try {
      final directory = await getTemporaryDirectory();
      final videoPath = '${directory.path}/${DateTime.now().millisecondsSinceEpoch}.mp4';

      await _controller!.startVideoRecording();
      _isRecording = true;
      notifyListeners();

      return videoPath;
    } catch (e) {
      debugPrint('Error starting video recording: $e');
      return null;
    }
  }

  Future<File?> stopVideoRecording() async {
    if (!_isInitialized || _controller == null || !_isRecording) return null;

    try {
      final XFile video = await _controller!.stopVideoRecording();
      _isRecording = false;
      notifyListeners();

      return File(video.path);
    } catch (e) {
      debugPrint('Error stopping video recording: $e');
      _isRecording = false;
      notifyListeners();
      return null;
    }
  }

  void disposeCamera() {
    _controller?.dispose();
    _controller = null;
    _isInitialized = false;
    _isRecording = false;
    notifyListeners();
  }
}

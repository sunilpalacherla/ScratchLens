import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class AudioService extends ChangeNotifier {
  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  String? _currentRecordingPath;

  bool get isRecording => _isRecording;
  String? get currentRecordingPath => _currentRecordingPath;

  Future<bool> requestPermission() async {
    return await _recorder.hasPermission();
  }

  Future<String?> startRecording() async {
    try {
      if (!await requestPermission()) {
        return null;
      }

      final directory = await getTemporaryDirectory();
      final audioPath = '${directory.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';

      const config = RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
      );

      await _recorder.start(config, path: audioPath);
      _isRecording = true;
      _currentRecordingPath = audioPath;
      notifyListeners();

      return audioPath;
    } catch (e) {
      debugPrint('Error starting recording: $e');
      return null;
    }
  }

  Future<File?> stopRecording() async {
    try {
      if (kIsWeb) {
        // On web, return null - will use mock data
        _isRecording = false;
        _currentRecordingPath = null;
        notifyListeners();
        return null;
      }

      final path = await _recorder.stop();
      _isRecording = false;
      _currentRecordingPath = null;

      if (path != null) {
        final file = File(path);
        if (await file.exists()) {
          notifyListeners();
          return file;
        }
      }

      notifyListeners();
      return null;
    } catch (e) {
      debugPrint('Error stopping recording: $e');
      _isRecording = false;
      _currentRecordingPath = null;
      notifyListeners();
      return null;
    }
  }

  void dispose() {
    _recorder.dispose();
  }
}

import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../services/camera_service.dart';
import '../services/audio_service.dart';
import '../services/ai_service.dart';
import '../widgets/scratch_card.dart';
import 'reveal_screen.dart';

// Conditionally import camera for non-web platforms
import 'package:camera/camera.dart' if (dart.library.html) 'package:camera/camera.dart' as camera;

class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  int _countdown = 5;
  Timer? _countdownTimer;
  bool _isRecording = false;
  bool _isProcessing = false;

  File? _capturedImage;
  File? _audioFile;
  String? _transcription;
  String? _imageDescription;
  String? _generatedImageUrl;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _startRecordingSequence();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cameraService = context.watch<CameraService>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Camera preview (only on mobile platforms and when actively recording)
              if (!kIsWeb && 
                  _isRecording && 
                  !_isProcessing && 
                  _generatedImageUrl == null &&
                  cameraService.isInitialized && 
                  cameraService.controller != null)
                Positioned.fill(
                  child: camera.CameraPreview(cameraService.controller!),
                ),

              // Web fallback
              if (kIsWeb)
                Positioned.fill(
                  child: Container(
                    color: Colors.black,
                    child: const Center(
                      child: Icon(
                        Icons.camera_alt,
                        size: 80,
                        color: Colors.white54,
                      ),
                    ),
                  ),
                ),

              // Overlay content
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.3),
                  child: _buildContent(),
                ),
              ),

              // Processing overlay (mini)
              if (_isProcessing)
                Positioned(
                  bottom: 100,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          SizedBox(width: 16),
                          Text(
                            'AI Processing...',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_generatedImageUrl != null) {
      return _buildRevealPreview();
    }

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          // Recording indicator
          if (_isRecording)
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _pulseAnimation.value,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.red.withOpacity(0.8),
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: const Icon(
                      Icons.mic,
                      color: Colors.white,
                      size: 60,
                    ),
                  ),
                );
              },
            ),

          const SizedBox(height: 40),

          // Status text
          Text(
            _getStatusText(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 16),

          // Subtitle
          Text(
            _getSubtitleText(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              color: Colors.white.withOpacity(0.9),
            ),
          ),

          const Spacer(),

          // Progress indicators
          if (_isRecording || _isProcessing)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  if (_transcription != null)
                    _buildProgressItem('🎵 Audio transcribed', _transcription!),
                  if (_imageDescription != null)
                    _buildProgressItem('👁️ Scene analyzed', _imageDescription!),
                  if (_generatedImageUrl != null)
                    _buildProgressItem('🎨 Image generated', 'AI magic complete!'),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRevealPreview() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Your AI Creation is Ready!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          const SizedBox(height: 16),
          // Show captured insights before scratching
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                if (_transcription != null)
                  Text(
                    '🎤 "${_transcription}"',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontStyle: FontStyle.italic),
                  ),
                const SizedBox(height: 8),
                const Text(
                  'Scratch to reveal the image!',
                  style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ScratchCard(
            imageUrl: _generatedImageUrl!,
            onScratchComplete: () {
              _navigateToRevealScreen();
            },
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: _navigateToRevealScreen,
                icon: const Icon(Icons.skip_next),
                label: const Text('Skip Scratch'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: _startOver,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingOverlay() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF667EEA)),
            ),
            const SizedBox(height: 24),
            Text(
              'AI is working its magic...',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF667EEA),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Combining what you heard and saw',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.8),
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusText() {
    if (_isProcessing) return 'AI Processing...';
    if (_isRecording) return '$_countdown';
    return 'Get Ready!';
  }

  String _getSubtitleText() {
    if (_isProcessing) return 'Creating your magical image';
    if (_isRecording) return 'Listening to the world around you...';
    return 'The AI will capture both sound and sight';
  }

  void _startRecordingSequence() async {
    final cameraService = context.read<CameraService>();
    final audioService = context.read<AudioService>();
    final aiService = context.read<AIService>();

    setState(() => _isRecording = true);

    // Start live transcription (this replaces simple audio recording for the MVP)
    // We capture speech live during the countdown
    if (!kIsWeb) {
      // Start listening immediately
      aiService.listenAndTranscribe(Duration(seconds: _countdown)).then((text) {
        if (mounted) {
          setState(() {
            _transcription = text;
          });
        }
      });
      
      // Also record audio file for completeness (optional, but good for "capture")
      try {
        await audioService.startRecording();
      } catch (e) {
        debugPrint('Error starting audio recording: $e');
      }
    }

    // Start countdown
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _countdown--);
      if (_countdown <= 0) {
        timer.cancel();
        _captureAndProcess();
      }
    });
  }

  Future<void> _captureAndProcess() async {
    final cameraService = context.read<CameraService>();
    final audioService = context.read<AudioService>();
    final aiService = context.read<AIService>();

    try {
      setState(() => _isProcessing = true);

      // On web, camera/audio might not work, so we'll use mock data
      if (kIsWeb) {
        // Simulate processing delay
        await Future.delayed(const Duration(seconds: 1));
        
        // Use mock data for web
        _transcription = "ambient sounds and background noise";
        _imageDescription = "a beautiful scene captured by the camera";
        
        setState(() {});
        
        // Generate image
        final prompt = aiService.createImagePrompt(_imageDescription!, _transcription!);
        _generatedImageUrl = await aiService.generateImage(
          sceneDescription: _imageDescription!,
          audioTranscription: _transcription!,
        );

        setState(() {
          _isProcessing = false;
          _isRecording = false;
        });
        return;
      }

      // For mobile platforms, try to capture real audio and image
      File? audioFile;
      File? capturedImage;

      try {
        // Stop recording and capture image simultaneously
        final audioFuture = audioService.stopRecording();
        final imageFuture = cameraService.takePicture();

        final results = await Future.wait([audioFuture, imageFuture]);

        audioFile = results[0] as File?;
        capturedImage = results[1] as File?;
      } catch (e) {
        debugPrint('Error capturing: $e');
      } finally {
        // Ensure audio recording is stopped
        if (audioService.isRecording) {
          await audioService.stopRecording();
        }
      }

      // If capture failed, use mock data but still continue
      if (audioFile == null || capturedImage == null) {
        debugPrint('Capture failed, using mock data');
        if (_transcription == null) _transcription = "⚠️ Capture failed (Microphone/Camera issue). Using mock: ambient sounds";
        _imageDescription = "a beautiful scene captured by the camera";
      } else {
        _audioFile = audioFile;
        _capturedImage = capturedImage;

        // Process with AI
        // Note: _transcription might already be set by live listening
        final descriptionFuture = aiService.describeImage(_capturedImage!);
        
        // Only transcribe file if we didn't get live speech
        if (_transcription == null || _transcription == "No speech detected") {
           final transcriptionFuture = aiService.transcribeAudio(_audioFile!);
           final aiResults = await Future.wait([transcriptionFuture, descriptionFuture]);
           _transcription = aiResults[0];
           _imageDescription = aiResults[1];
        } else {
           _imageDescription = await descriptionFuture;
        }
      }

      // Force UI update to show progress
      setState(() {});

      // Generate image
      final prompt = aiService.createImagePrompt(_imageDescription!, _transcription!);
      _generatedImageUrl = await aiService.generateImage(
        sceneDescription: _imageDescription!,
        audioTranscription: _transcription!,
      );

      setState(() {
        _isProcessing = false;
        _isRecording = false;
      });

    } catch (e) {
      debugPrint('Error in capture sequence: $e');
      setState(() {
        _isProcessing = false;
        _isRecording = false;
      });
      _showError('Something went wrong. Please try again.');
    }
  }

  void _navigateToRevealScreen() {
    // Clean up camera and audio before navigating
    final cameraService = context.read<CameraService>();
    final audioService = context.read<AudioService>();
    
    cameraService.disposeCamera();
    if (audioService.isRecording) {
      audioService.stopRecording();
    }
    
    if (_generatedImageUrl != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => RevealScreen(
            imageUrl: _generatedImageUrl!,
            transcription: _transcription,
            imageDescription: _imageDescription,
          ),
        ),
      );
    }
  }

  void _startOver() {
    // Clean up camera and audio before going back
    final cameraService = context.read<CameraService>();
    final audioService = context.read<AudioService>();
    
    cameraService.disposeCamera();
    if (audioService.isRecording) {
      audioService.stopRecording();
    }
    
    Navigator.of(context).pop();
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Oops!'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // Go back to home
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

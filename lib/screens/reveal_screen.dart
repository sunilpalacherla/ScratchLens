import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../widgets/scratch_card.dart';

class RevealScreen extends StatefulWidget {
  final String imageUrl;
  final String? transcription;
  final String? imageDescription;

  const RevealScreen({
    super.key,
    required this.imageUrl,
    this.transcription,
    this.imageDescription,
  });

  @override
  State<RevealScreen> createState() => _RevealScreenState();
}

class _RevealScreenState extends State<RevealScreen> {
  final GlobalKey _repaintBoundaryKey = GlobalKey();
  bool _isScratched = false;

  @override
  Widget build(BuildContext context) {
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
          child: RepaintBoundary(
            key: _repaintBoundaryKey,
            child: Container(
              color: Colors.transparent,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close, color: Colors.white),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.2),
                          ),
                        ),
                        const Text(
                          'ScratchLens',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(
                          onPressed: _shareResult,
                          icon: const Icon(Icons.share, color: Colors.white),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.2),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Main content
                    Text(
                      _isScratched ? '🎉 Revealed! 🎉' : 'Your AI Creation',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Scratch card
                    Center(
                      child: ScratchCard(
                        imageUrl: widget.imageUrl,
                        width: MediaQuery.of(context).size.width * 0.8,
                        height: MediaQuery.of(context).size.width * 0.8,
                        onScratchComplete: () {
                          setState(() => _isScratched = true);
                        },
                      ),
                    ),

                    const SizedBox(height: 24),

                    // AI insights
                    if (widget.transcription != null || widget.imageDescription != null)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'What the AI Heard & Saw',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (widget.transcription != null)
                              _buildInsightItem(
                                '🎵 Sounds',
                                widget.transcription!,
                                Icons.mic,
                              ),
                            if (widget.imageDescription != null)
                              _buildInsightItem(
                                '👁️ Scene',
                                widget.imageDescription!,
                                Icons.visibility,
                              ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 24),

                    // Action buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _shareResult,
                            icon: const Icon(Icons.share),
                            label: const Text('Share'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _createAnother,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Create Another'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Footer text
                    Text(
                      'Made with AI magic ✨',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInsightItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.white.withOpacity(0.8),
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _shareResult() async {
    try {
      // Try to capture screenshot using RepaintBoundary
      final context = _repaintBoundaryKey.currentContext;
      if (context != null) {
        final RenderObject? renderObject = context.findRenderObject();
        if (renderObject is RenderRepaintBoundary) {
          final ui.Image image = await renderObject.toImage(pixelRatio: 3.0);
          final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
          
          if (byteData != null) {
            final Uint8List pngBytes = byteData.buffer.asUint8List();
            
            // For web, use text-only sharing
            if (kIsWeb) {
              final text = 'Check out this magical AI creation from ScratchLens! 🎨✨\n\n'
                  'What the AI heard: ${widget.transcription ?? "ambient sounds"}\n'
                  'What the AI saw: ${widget.imageDescription ?? "an interesting scene"}\n\n'
                  '#ScratchLens #AIArt';
              await Share.share(text);
              return;
            } else {
              // For mobile, save file and share
              final tempDir = await getTemporaryDirectory();
              final file = await File('${tempDir.path}/scratchlens_share.png').create();
              await file.writeAsBytes(pngBytes);

              final text = 'Check out this magical AI creation from ScratchLens! 🎨✨\n\n'
                  'What the AI heard: ${widget.transcription ?? "ambient sounds"}\n'
                  'What the AI saw: ${widget.imageDescription ?? "an interesting scene"}\n\n'
                  '#ScratchLens #AIArt';

              await Share.shareXFiles(
                [XFile(file.path)],
                text: text,
              );
              return;
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error sharing screenshot: $e');
    }
    
    // Fallback to text-only share
    final text = 'Check out my AI creation from ScratchLens! 🎨✨\n\n'
        'What the AI heard: ${widget.transcription ?? "ambient sounds"}\n'
        'What the AI saw: ${widget.imageDescription ?? "an interesting scene"}\n\n'
        '#ScratchLens #AIArt';

    await Share.share(text);
  }

  void _createAnother() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}

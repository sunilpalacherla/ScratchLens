import 'package:flutter/material.dart';
import 'package:scratcher/scratcher.dart';

class ScratchCard extends StatefulWidget {
  final String imageUrl;
  final VoidCallback? onScratchComplete;
  final double width;
  final double height;

  const ScratchCard({
    super.key,
    required this.imageUrl,
    this.onScratchComplete,
    this.width = 300,
    this.height = 400,
  });

  @override
  State<ScratchCard> createState() => _ScratchCardState();
}

class _ScratchCardState extends State<ScratchCard> {
  bool _isRevealed = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Scratcher(
          brushSize: 30,
          threshold: 50,
          color: Colors.grey.shade400,
          onChange: (value) {
            debugPrint("Scratch progress: $value%");
          },
          onThreshold: () {
            setState(() {
              _isRevealed = true;
            });
            widget.onScratchComplete?.call();
          },
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(widget.imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:microview/data/models/bit.dart';

class BitCardWidget extends StatelessWidget {
  final Bit bit;
  const BitCardWidget({super.key, required this.bit});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Image.network(bit.imagePath, fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.image, size: 100, color: Colors.grey),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 40.0),
            child: Text(bit.nameVi, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
          ),
        ],
      ),
    );
  }
}

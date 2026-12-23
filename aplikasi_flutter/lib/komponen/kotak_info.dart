import 'package:flutter/material.dart';

class KotakInfo extends StatelessWidget {
  const KotakInfo({
    super.key,
    required this.judul,
    required this.isi,
    this.ikon,
  });

  final String judul;
  final String isi;
  final IconData? ikon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3DFD2)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFE4EEE7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(ikon ?? Icons.science_outlined, color: const Color(0xFF164D43), size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF6D776F),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isi,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF193C35)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

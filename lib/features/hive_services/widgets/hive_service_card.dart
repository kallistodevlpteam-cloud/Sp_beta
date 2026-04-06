import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class HiveServiceCard extends StatelessWidget {
  final String title;
  final String description;
  final String? svgPath;
  final IconData? fallbackIcon;
  final VoidCallback onStartTask;

  const HiveServiceCard({
    super.key,
    required this.title,
    required this.description,
    this.svgPath,
    this.fallbackIcon,
    required this.onStartTask,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFCF9FF), // Very light purple background as in image
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F0FF)), // Subtle border
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F0FF), // Light purple icon background
              borderRadius: BorderRadius.circular(8),
            ),
            child: svgPath != null
                ? SvgPicture.asset(
                    svgPath!,
                    width: 24,
                    height: 24,
                    colorFilter: const ColorFilter.mode(
                      Color(0xFF57026C), // Deep purple icon color
                      BlendMode.srcIn,
                    ),
                  )
                : Icon(
                    fallbackIcon ?? Icons.work_outline,
                    color: const Color(0xFF57026C),
                    size: 24,
                  ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              fontFamily: 'Manrope',
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280), // Grey text
              fontFamily: 'Manrope',
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          InkWell(
            onTap: onStartTask,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Start Task',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF57026C), // Deep purple color
                    fontFamily: 'Manrope',
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: Color(0xFF57026C),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

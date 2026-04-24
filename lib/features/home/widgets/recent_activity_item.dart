import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class RecentActivityItem extends StatelessWidget {
  final IconData? icon;
  final String? svgPath;
  final String text;
  final String time;

  const RecentActivityItem({
    super.key,
    this.icon,
    this.svgPath,
    required this.text,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (svgPath != null)
            SvgPicture.asset(
              svgPath!,
              width: 24,
              height: 24,
              colorFilter: const ColorFilter.mode(Color(0xFF4A5565), BlendMode.srcIn),
            )
          else if (icon != null)
            Icon(icon, color: const Color(0xFF4A5565), size: 24),
            
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                    fontFamily: 'Manrope',
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF8B8B8B),
                    fontFamily: 'Manrope',
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF8B8B8B), size: 18),
        ],
      ),
    );
  }
}

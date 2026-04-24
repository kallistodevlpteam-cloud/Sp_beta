import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

class HiveServicesSection extends StatelessWidget {
  const HiveServicesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Hive Services',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                  fontFamily: 'Manrope',
                ),
              ),
              TextButton(
                onPressed: () {
                  context.push('/hive-services');
                },
                child: const Text(
                  'View All',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF7B61FF),
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Manrope',
                  ),
                ),
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(left: 20, right: 20, bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ServiceItem(
                svgPath: 'assets/images/icons/mep.svg',
                label: 'MEP Drawings',
                color: const Color(0xFFF6EEFF), 
                iconColor: const Color(0xFF57026C),
              ),
              const SizedBox(width: 16),
              _ServiceItem(
                svgPath: 'assets/images/icons/boq.svg',
                label: 'BOQ Preparation',
                color: const Color(0xFFF6EEFF),
                iconColor: const Color(0xFF57026C),
              ),
              const SizedBox(width: 16),
              _ServiceItem(
                svgPath: 'assets/images/icons/shop.svg',
                label: 'Shop drawings',
                color: const Color(0xFFF6EEFF),
                iconColor: const Color(0xFF57026C),
              ),
              const SizedBox(width: 16),
              _ServiceItem(
                svgPath: 'assets/images/icons/draw.svg',
                label: 'Working Drawings',
                color: const Color(0xFFF6EEFF),
                iconColor: const Color(0xFF57026C),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ServiceItem extends StatelessWidget {
  final IconData? icon;
  final String? svgPath;
  final String label;
  final Color color;
  final Color iconColor;
  final VoidCallback? onTap;

  const _ServiceItem({
    this.icon,
    this.svgPath,
    required this.label,
    required this.color,
    required this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () {},
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: icon != null
                  ? Icon(icon, color: iconColor, size: 28)
                  : svgPath != null
                      ? SvgPicture.asset(
                          svgPath!,
                          colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                          width: 28,
                          height: 28,
                        )
                      : const SizedBox(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: 80,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.black,
                fontFamily: 'Manrope',
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

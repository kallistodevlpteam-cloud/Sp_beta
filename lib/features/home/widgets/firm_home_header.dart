import 'package:flutter/material.dart';
import '../../../core/widgets/app_top_bar.dart';

class FirmHomeHeader extends StatelessWidget {
  final String firmName;
  final String location;
  final String? profileImageUrl;
  final bool isDesktop;

  const FirmHomeHeader({
    super.key,
    required this.firmName,
    required this.location,
    this.profileImageUrl,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTopBar(
            location: location,
            profileImageUrl: profileImageUrl,
            isDesktop: true,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good Morning $firmName!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Manrope',
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Welcome to the Firm Portal',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTopBar(
          location: location,
          profileImageUrl: profileImageUrl,
          isDesktop: false,
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good Morning $firmName!',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Manrope',
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Welcome to the Firm Portal',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

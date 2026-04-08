import 'package:flutter/material.dart';
import '../../../core/widgets/app_top_bar.dart';

class HomeHeader extends StatelessWidget {
  final String userName;
  final String location;
  final String? profileImageUrl;
  final bool isDesktop;
  final Widget? trailingWidget;

  const HomeHeader({
    super.key,
    required this.userName,
    required this.location,
    this.profileImageUrl,
    this.isDesktop = false,
    this.trailingWidget,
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
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good Morning $userName!',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Manrope',
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Welcome back to Kallisto',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                if (trailingWidget != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: trailingWidget!,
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Good Morning $userName!',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Manrope',
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Welcome back to Kallisto',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailingWidget != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: trailingWidget!,
                ),
            ],
          ),
        ),
      ],
    );
  }
}


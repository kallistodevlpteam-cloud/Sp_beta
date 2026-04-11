import 'package:flutter/material.dart';

class SuccessDialog extends StatelessWidget {
  final String orderId;
  final VoidCallback onViewOrder;
  final VoidCallback onGoHome;

  const SuccessDialog({
    super.key,
    required this.orderId,
    required this.onViewOrder,
    required this.onGoHome,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        width: 420,
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Verified Badge Icon
            const Icon(
              Icons.verified,
              color: Color(0xFF421D5E),
              size: 80,
            ),
            const SizedBox(height: 32),
            const Text(
              'Order Created Successfully!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1E1E1E),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Order ID: $orderId',
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Your order has been created and sent for processing. You can track it in "My Orders".',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 13,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: onViewOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF1F5F9),
                  foregroundColor: const Color(0xFF1E1E1E),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('View Order', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: onGoHome,
              child: const Text(
                'Go to hub',
                style: TextStyle(
                  color: Color(0xFF421D5E),
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void show(
    BuildContext context, {
    required String orderId,
    required VoidCallback onViewOrder,
    required VoidCallback onGoHome,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => SuccessDialog(
        orderId: orderId,
        onViewOrder: onViewOrder,
        onGoHome: onGoHome,
      ),
    );
  }
}

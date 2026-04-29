import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRScannerOverlay extends StatefulWidget {
  const QRScannerOverlay({super.key});

  @override
  State<QRScannerOverlay> createState() => _QRScannerOverlayState();
}

class _QRScannerOverlayState extends State<QRScannerOverlay> {
  final MobileScannerController controller = MobileScannerController();
  bool _hasScanned = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned) return;

    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      final String? code = barcode.rawValue;
      if (code != null) {
        // Try to parse 6 digits or extract from mymenti.app URL
        String? sessionCode;
        
        if (RegExp(r'^\d{6}$').hasMatch(code)) {
          sessionCode = code;
        } else if (code.contains('mymenti.app/join/')) {
          final parts = code.split('mymenti.app/join/');
          if (parts.length > 1) {
            final potentialCode = parts[1].substring(0, 6);
            if (RegExp(r'^\d{6}$').hasMatch(potentialCode)) {
              sessionCode = potentialCode;
            }
          }
        }

        if (sessionCode != null) {
          _hasScanned = true;
          Navigator.pop(context, sessionCode);
          break;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: controller,
            onDetect: _onDetect,
          ),
          // Scanner Overlay Mask
          _buildOverlay(context),
          // Top Controls
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const Text(
                  'SCAN QR CODE',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: ValueListenableBuilder(
                    valueListenable: controller.torchState,
                    builder: (context, state, child) {
                      return IconButton(
                        icon: Icon(
                          state == TorchState.on ? Icons.flash_on : Icons.flash_off,
                          color: Colors.white,
                        ),
                        onPressed: () => controller.toggleTorch(),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          // Bottom Hint
          const Positioned(
            bottom: 60,
            left: 40,
            right: 40,
            child: Text(
              'Align the QR code within the frame to join the session',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverlay(BuildContext context) {
    final size = MediaQuery.of(context).size.width * 0.7;
    return Stack(
      children: [
        ColorFiltered(
          overlayRect: Rect.fromCenter(
            center: Offset(MediaQuery.of(context).size.width / 2, MediaQuery.of(context).size.height / 2),
            width: size,
            height: size,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.black54,
            ),
          ),
        ),
        Center(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 2),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ],
    );
  }
}

class ColorFiltered extends StatelessWidget {
  final Rect overlayRect;
  final Widget child;

  const ColorFiltered({super.key, required this.overlayRect, required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: InvertedRectClipper(overlayRect),
      child: child,
    );
  }
}

class InvertedRectClipper extends CustomClipper<Path> {
  final Rect rect;

  InvertedRectClipper(this.rect);

  @override
  Path getClip(Size size) {
    return Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(20)))
      ..fillType = PathFillType.evenOdd;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => true;
}

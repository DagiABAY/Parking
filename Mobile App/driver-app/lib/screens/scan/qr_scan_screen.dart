import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/theme/app_colors.dart';

/// Scans a parking lot QR code and pops the route with the decoded
/// parkingLotId (a String), or null if the user backs out.
///
/// Accepts either a JSON payload like `{"parkingLotId": "..."}` or a
/// raw UUID string as the QR content.
class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _extractParkingLotId(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map && decoded['parkingLotId'] is String) {
        final id = decoded['parkingLotId'] as String;
        return id.isEmpty ? null : id;
      }
    } catch (_) {
      // Not JSON - fall through and treat the raw value as the id itself.
    }

    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  void _handleDetection(BarcodeCapture capture) {
    if (_handled || capture.barcodes.isEmpty) return;

    final raw = capture.barcodes.first.rawValue;
    if (raw == null) return;

    final parkingLotId = _extractParkingLotId(raw);
    if (parkingLotId == null) return;

    _handled = true;
    Navigator.of(context).pop(parkingLotId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Text('Scan Parking QR'),
        actions: [
          IconButton(
            icon: ValueListenableBuilder<MobileScannerState>(
              valueListenable: _controller,
              builder: (context, state, _) {
                return Icon(
                  state.torchState == TorchState.on
                      ? Icons.flash_on_rounded
                      : Icons.flash_off_rounded,
                );
              },
            ),
            onPressed: () => _controller.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _handleDetection,
          ),
          _buildOverlay(),
        ],
      ),
    );
  }

  Widget _buildOverlay() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 240,
            width: 240,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 3),
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(.55),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Point your camera at the parking lot QR code',
              style: TextStyle(color: Colors.white, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
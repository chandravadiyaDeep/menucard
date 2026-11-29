import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../app.dart';
import '../models/scan_record.dart';
import '../services/history_store.dart';
import '../widgets/scan_frame_painter.dart';
import 'history_page.dart';
import 'scan_result_page.dart';

class ScannerHomePage extends StatefulWidget {
  const ScannerHomePage({super.key});

  @override
  State<ScannerHomePage> createState() => _ScannerHomePageState();
}

class _ScannerHomePageState extends State<ScannerHomePage> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [
      BarcodeFormat.qrCode,
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.code93,
      BarcodeFormat.codabar,
      BarcodeFormat.itf14,
      BarcodeFormat.dataMatrix,
      BarcodeFormat.pdf417,
      BarcodeFormat.aztec,
    ],
  );
  final HistoryStore _historyStore = HistoryStore();

  bool _handlingScan = false;
  bool _torchOn = false;

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handlingScan) return;

    Barcode? detected;
    for (final barcode in capture.barcodes) {
      if (barcode.rawValue != null && barcode.rawValue!.trim().isNotEmpty) {
        detected = barcode;
        break;
      }
    }

    if (detected == null) return;

    _handlingScan = true;
    try {
      await _controller.stop();

      final record = ScanRecord.create(
        rawValue: detected.rawValue!.trim(),
        format: detected.format.name,
      );
      final isWifiPayload = record.rawValue.toUpperCase().startsWith('WIFI:');
      var savedToHistory = false;

      // Wi-Fi QR codes may contain passwords, so never persist them in history.
      if (!isWifiPayload) {
        try {
          await _historyStore.save(record);
          savedToHistory = true;
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('The scan was read, but could not be saved.'),
              ),
            );
          }
        }
      }

      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ScanResultPage(
            record: record,
            savedToHistory: savedToHistory,
          ),
        ),
      );
    } finally {
      _handlingScan = false;
      if (mounted) {
        try {
          await _controller.start();
        } catch (_) {
          // Camera permission or lifecycle changes can prevent a restart.
        }
      }
    }
  }

  Future<void> _toggleTorch() async {
    await _controller.toggleTorch();
    if (!mounted) return;
    setState(() => _torchOn = !_torchOn);
  }

  Future<void> _switchCamera() async {
    await _controller.switchCamera();
  }

  Future<void> _openHistory() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const HistoryPage()),
    );
  }

  @override
  void dispose() {
    unawaited(_controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ScanWiseApp.ink,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            fit: BoxFit.cover,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xCC080D18),
                  Colors.transparent,
                  Colors.transparent,
                  Color(0xF2080D18),
                ],
                stops: [0, 0.24, 0.55, 1],
              ),
            ),
          ),
          const CustomPaint(painter: ScanFramePainter()),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: ScanWiseApp.cyan.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: ScanWiseApp.cyan.withValues(alpha: 0.25),
                          ),
                        ),
                        child: const Icon(
                          Icons.center_focus_strong_rounded,
                          color: ScanWiseApp.cyan,
                        ),
                      ),
                      const SizedBox(width: 11),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SCANWISE',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2.1,
                              fontSize: 15,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Understand what you scan',
                            style: TextStyle(
                              color: ScanWiseApp.muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      _RoundAction(
                        icon: Icons.history_rounded,
                        tooltip: 'Scan history',
                        onTap: _openHistory,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                const Text(
                  'POINT. SCAN. UNDERSTAND.',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.0,
                    fontSize: 12,
                    shadows: [Shadow(color: Colors.black54, blurRadius: 12)],
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Align a QR code or barcode inside the frame',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    shadows: [Shadow(color: Colors.black54, blurRadius: 10)],
                  ),
                ),
                const SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 0, 28, 22),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                    decoration: BoxDecoration(
                      color: const Color(0xE910192A),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black38,
                          blurRadius: 28,
                          offset: Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: ScanWiseApp.cyan.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.bolt_rounded,
                            color: ScanWiseApp.cyan,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ready to scan',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'QR · EAN · UPC · CODE 128',
                                style: TextStyle(
                                  color: ScanWiseApp.muted,
                                  fontSize: 10,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _RoundAction(
                          icon: _torchOn
                              ? Icons.flash_on_rounded
                              : Icons.flash_off_rounded,
                          tooltip: 'Toggle flashlight',
                          onTap: _toggleTorch,
                          active: _torchOn,
                        ),
                        const SizedBox(width: 9),
                        _RoundAction(
                          icon: Icons.cameraswitch_rounded,
                          tooltip: 'Switch camera',
                          onTap: _switchCamera,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active
            ? ScanWiseApp.cyan.withValues(alpha: 0.22)
            : Colors.white.withValues(alpha: 0.10),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(
              icon,
              color: active ? ScanWiseApp.cyan : Colors.white,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

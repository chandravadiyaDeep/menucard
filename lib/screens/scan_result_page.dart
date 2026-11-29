import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app.dart';
import '../models/scan_record.dart';
import '../services/open_food_facts_service.dart';
import '../services/payload_classifier.dart';
import '../widgets/ai_chat_sheet.dart';

class ScanResultPage extends StatefulWidget {
  const ScanResultPage({
    required this.record,
    this.savedToHistory = true,
    super.key,
  });

  final ScanRecord record;
  final bool savedToHistory;

  @override
  State<ScanResultPage> createState() => _ScanResultPageState();
}

class _ScanResultPageState extends State<ScanResultPage> {
  final FlutterTts _tts = FlutterTts();
  late final ScanClassification _classification;
  Future<ProductLookupResult>? _productLookup;

  @override
  void initState() {
    super.initState();
    _classification = PayloadClassifier.classify(
      rawValue: widget.record.rawValue,
      format: widget.record.format,
    );
    // Product lookups are opt-in because the barcode is sent to an external catalogue.
    _productLookup = null;
    unawaited(_tts.setLanguage('en-US'));
    unawaited(_tts.setSpeechRate(0.48));
  }

  void _startProductLookup() {
    setState(() {
      _productLookup = OpenFoodFactsService().lookup(widget.record.rawValue);
    });
  }

  Future<void> _copyValue() async {
    await Clipboard.setData(ClipboardData(text: widget.record.rawValue));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Original scan value copied')));
  }

  Future<void> _shareValue() async {
    await SharePlus.instance.share(
      ShareParams(
        text:
            'ScanWise scan\nType: ${_classification.typeLabel}\n'
            '${_classification.displayValue}',
      ),
    );
  }

  Future<void> _openWebsite() async {
    final uri = _classification.safeUri;
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) return;

    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open this website')),
      );
    }
  }

  void _openAiAssistant() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0D1524),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => AiChatSheet(
        scanType: _classification.typeLabel,
        scanContent: _classification.displayValue,
      ),
    );
  }

  Future<void> _speak() async {
    // Speak the redacted preview rather than exposing Wi-Fi passwords aloud.
    final text =
        '${_classification.title}. ${_classification.summary}. '
        '${_classification.displayValue}';
    await _tts.stop();
    await _tts.speak(text);
  }

  @override
  void dispose() {
    unawaited(_tts.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final classification = _classification;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to scanner',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Scan details'),
        actions: [
          IconButton(
            tooltip: 'Share scan',
            onPressed: _shareValue,
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF17364A),
                  Color(0xFF111A2B),
                  Color(0xFF101827),
                ],
              ),
              border: Border.all(
                color: ScanWiseApp.cyan.withValues(alpha: 0.22),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      color: ScanWiseApp.cyan,
                      size: 17,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      classification.typeLabel,
                      style: const TextStyle(
                        color: ScanWiseApp.cyan,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  classification.title,
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontSize: 27),
                ),
                const SizedBox(height: 9),
                Text(
                  classification.summary,
                  style: const TextStyle(color: Color(0xFFB7C7D8), height: 1.5),
                ),
                const SizedBox(height: 22),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: SelectableText(
                    classification.displayValue,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),
                if (classification.type == ScanContentType.wifi) ...[
                  const SizedBox(height: 9),
                  const Text(
                    'The original value, including any password, is available only through an explicit copy or share action.',
                    style: TextStyle(color: ScanWiseApp.muted, fontSize: 11),
                  ),
                ],
                const SizedBox(height: 13),
                Text(
                  'FORMAT  ·  ${widget.record.format.toUpperCase()}',
                  style: const TextStyle(
                    color: ScanWiseApp.muted,
                    fontSize: 10,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (classification.isProductBarcode)
            _ProductDetails(
              future: _productLookup,
              onLookup: _startProductLookup,
            ),
          const SizedBox(height: 18),
          _AskAiCard(onPressed: _openAiAssistant),
          const SizedBox(height: 18),
          if (classification.isWebLink)
            _PrimaryAction(
              icon: Icons.open_in_new_rounded,
              label: 'Review and open website',
              onPressed: _openWebsite,
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _SecondaryAction(
                  icon: Icons.copy_rounded,
                  label: 'Copy original',
                  onPressed: _copyValue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SecondaryAction(
                  icon: Icons.volume_up_rounded,
                  label: 'Read aloud',
                  onPressed: _speak,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          if (!widget.savedToHistory)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'This scan was not saved to history to protect sensitive content or because local storage was unavailable.',
                style: TextStyle(color: ScanWiseApp.muted, fontSize: 11),
              ),
            ),
          const _TrustNote(),
        ],
      ),
    );
  }
}

class _ProductDetails extends StatelessWidget {
  const _ProductDetails({required this.future, required this.onLookup});

  final Future<ProductLookupResult>? future;
  final VoidCallback onLookup;

  @override
  Widget build(BuildContext context) {
    if (future == null) {
      return _InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'OPTIONAL FOOD CATALOGUE LOOKUP',
              style: TextStyle(
                color: ScanWiseApp.cyan,
                fontSize: 10,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              'The barcode only contains an identifier. If you continue, ScanWise will send that barcode number to Open Food Facts to look for a food product. Your camera image and other scan content are not sent.',
              style: TextStyle(color: Colors.white70, height: 1.45),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: onLookup,
              icon: const Icon(Icons.search_rounded, size: 18),
              label: const Text('Look up food product'),
              style: OutlinedButton.styleFrom(
                foregroundColor: ScanWiseApp.cyan,
                side: BorderSide(
                  color: ScanWiseApp.cyan.withValues(alpha: 0.35),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return FutureBuilder<ProductLookupResult>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _InfoCard(
            child: Row(
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Checking the Open Food Facts catalogue…',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ),
          );
        }

        final result = snapshot.data;
        if (result == null || !result.found) {
          return _InfoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PRODUCT LOOKUP',
                  style: TextStyle(
                    color: ScanWiseApp.cyan,
                    fontSize: 10,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  result?.message ?? 'Product details could not be loaded.',
                  style: const TextStyle(color: Colors.white70, height: 1.45),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Source checked: Open Food Facts. This catalogue focuses on food products and does not cover every barcode.',
                  style: TextStyle(color: ScanWiseApp.muted, fontSize: 11),
                ),
              ],
            ),
          );
        }

        return _InfoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PRODUCT INFORMATION',
                style: TextStyle(
                  color: ScanWiseApp.cyan,
                  fontSize: 10,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                result.name ?? 'Unnamed food product',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (result.brand != null)
                _DetailLine(label: 'Brand', value: result.brand!),
              if (result.quantity != null)
                _DetailLine(label: 'Pack size', value: result.quantity!),
              if (result.categories != null)
                _DetailLine(label: 'Categories', value: result.categories!),
              if (result.ingredients != null)
                _DetailLine(label: 'Ingredients', value: result.ingredients!),
              const SizedBox(height: 12),
              const Text(
                'Source: Open Food Facts · community-contributed catalogue data. Check the package for authoritative product information.',
                style: TextStyle(
                  color: ScanWiseApp.muted,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: ScanWiseApp.muted,
              fontSize: 9,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(color: Colors.white, height: 1.4)),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF111A2B),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: child,
    );
  }
}

class _PrimaryAction extends StatelessWidget {
  const _PrimaryAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: ScanWiseApp.cyan,
        foregroundColor: ScanWiseApp.ink,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

class _SecondaryAction extends StatelessWidget {
  const _SecondaryAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }
}

class _TrustNote extends StatelessWidget {
  const _TrustNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, color: ScanWiseApp.cyan, size: 19),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'A successful scan only confirms that a code was decoded. It does not prove that a website, product, or claim is safe or authentic.',
              style: TextStyle(
                color: ScanWiseApp.muted,
                fontSize: 11,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AskAiCard extends StatelessWidget {
  const _AskAiCard({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF13283A),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(17),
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
                  Icons.auto_awesome_rounded,
                  color: ScanWiseApp.cyan,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ask AI about this scan',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Get a contextual explanation from your configured AI service',
                      style: TextStyle(
                        color: ScanWiseApp.muted,
                        fontSize: 10,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: ScanWiseApp.cyan,
                size: 15,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

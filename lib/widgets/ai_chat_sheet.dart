import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../services/ai_assistant_service.dart';

class AiChatSheet extends StatefulWidget {
  const AiChatSheet({
    required this.scanType,
    required this.scanContent,
    super.key,
  });

  final String scanType;
  final String scanContent;

  @override
  State<AiChatSheet> createState() => _AiChatSheetState();
}

class _AiChatSheetState extends State<AiChatSheet> {
  final TextEditingController _questionController = TextEditingController();
  final AiAssistantService _assistant = AiAssistantService();

  bool _loading = false;
  String? _answer;
  String? _error;

  Future<void> _ask() async {
    final question = _questionController.text.trim();
    if (question.isEmpty || _loading) return;

    setState(() {
      _loading = true;
      _answer = null;
      _error = null;
    });

    try {
      final answer = await _assistant.ask(
        scanType: widget.scanType,
        scanContent: widget.scanContent,
        question: question,
      );
      if (mounted) setState(() => _answer = answer);
    } on AiAssistantException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 18,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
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
                          'Ask ScanWise',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Questions about this scan',
                          style: TextStyle(
                            color: ScanWiseApp.muted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.045),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      color: ScanWiseApp.cyan,
                      size: 17,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        AiAssistantService.isConfigured
                            ? 'When you ask, the scan preview and your question are sent to the AI server configured in this build. Do not send sensitive information.'
                            : 'AI is not connected in this build yet. The app will not send your scan anywhere. Configure a local backend to enable questions.',
                        style: const TextStyle(
                          color: ScanWiseApp.muted,
                          fontSize: 11,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _questionController,
                minLines: 2,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _ask(),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'What does this code mean?',
                  hintStyle: const TextStyle(color: ScanWiseApp.muted),
                  filled: true,
                  fillColor: const Color(0xFF111A2B),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _loading ? null : _ask,
                  icon: _loading
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded, size: 18),
                  label: Text(_loading ? 'Thinking…' : 'Ask question'),
                  style: FilledButton.styleFrom(
                    backgroundColor: ScanWiseApp.cyan,
                    foregroundColor: ScanWiseApp.ink,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                _ResponsePanel(
                  icon: Icons.info_outline_rounded,
                  color: const Color(0xFFFFB86B),
                  text: _error!,
                ),
              ],
              if (_answer != null) ...[
                const SizedBox(height: 14),
                _ResponsePanel(
                  icon: Icons.auto_awesome_rounded,
                  color: ScanWiseApp.cyan,
                  text: _answer!,
                ),
              ],
              if (!AiAssistantService.isConfigured) ...[
                const SizedBox(height: 12),
                const Text(
                  'For local development, start the backend in the repository and run the app with the correct SCANWISE_AI_BASE_URL for your emulator or device.',
                  style: TextStyle(
                    color: ScanWiseApp.muted,
                    fontSize: 10,
                    height: 1.45,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ResponsePanel extends StatelessWidget {
  const _ResponsePanel({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF111A2B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: SelectableText(
              text,
              style: const TextStyle(color: Colors.white, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

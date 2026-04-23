import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../domain/services/stt_service.dart';
import '../../domain/services/tts_service.dart';
import '../providers/chat_provider.dart';
import '../../../tasks/presentation/providers/task_provider.dart';
import '../../../tasks/domain/models/task_model.dart';

enum VoiceState { listening, thinking, talking, idle, confirmingTask }

// Keywords that suggest a schedulable event
const _taskKeywords = [
  'meeting', 'appointment', 'call', 'workout', 'gym', 'doctor',
  'dentist', 'presentation', 'deadline', 'event', 'class', 'session',
  'interview', 'lunch', 'dinner', 'trip', 'flight', 'submission',
  'visit', 'exam', 'test', 'seminar', 'conference', 'review',
];

const _confirmWords = ['yes', 'sure', 'ok', 'okay', 'yeah', 'yep', 'create', 'add', 'do it', 'please'];
const _denyWords = ['no', 'nope', 'cancel', 'skip', 'don\'t', 'dont', 'not', 'never'];

class VoiceInputScreen extends ConsumerStatefulWidget {
  final String aiName;
  const VoiceInputScreen({super.key, required this.aiName});

  @override
  ConsumerState<VoiceInputScreen> createState() => _VoiceInputScreenState();
}

class _VoiceInputScreenState extends ConsumerState<VoiceInputScreen>
    with TickerProviderStateMixin {
  final SttService _sttService = SttService();
  final TtsService _ttsService = TtsService();
  String _recognizedText = '';
  String? _pendingTaskTitle;
  String _originalMessage = '';
  VoiceState _currentState = VoiceState.idle;
  Timer? _silenceTimer;

  late AnimationController _orbMorphController;
  late AnimationController _glowController;
  late AnimationController _taskCardController;

  @override
  void initState() {
    super.initState();
    _orbMorphController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _taskCardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _initAndStartListening();
  }

  Future<void> _initAndStartListening() async {
    final initialized = await _sttService.initialize();
    if (initialized) {
      _startListening();
    } else {
      if (mounted) {
        setState(() {
          _recognizedText = 'Speech recognition not available.';
          _currentState = VoiceState.idle;
        });
      }
    }
  }

  void _startListening() async {
    _silenceTimer?.cancel();
    setState(() {
      _currentState = VoiceState.listening;
      _recognizedText = '';
    });
    await _sttService.startListening((text) {
      setState(() => _recognizedText = text);
      _resetSilenceTimer();
    });
  }

  void _resetSilenceTimer() {
    _silenceTimer?.cancel();
    _silenceTimer = Timer(const Duration(milliseconds: 2500), () {
      print('DEBUG TASK: Silence timer fired. state=$_currentState text="$_recognizedText"');
      if (_currentState == VoiceState.listening && _recognizedText.trim().isNotEmpty) {
        _processRecognizedSpeech(_recognizedText);
      } else {
        print('DEBUG TASK: Silence timer skipped — state not listening or text empty.');
      }
    });
  }

  /// Main entry point after user finishes speaking.
  /// Uses linear async/await — no onComplete callbacks (awaitSpeakCompletion handles waiting).
  Future<void> _processRecognizedSpeech(String text) async {
    print('DEBUG TASK: _processRecognizedSpeech() called. text="$text" currentState=$_currentState');
    _silenceTimer?.cancel();
    await _sttService.stopListening();

    // If we're already in confirming mode, treat this as a yes/no answer
    if (_currentState == VoiceState.confirmingTask) {
      print('DEBUG TASK: Already in confirmingTask state — routing to _handleConfirmationReply');
      await _handleConfirmationReply(text);
      return;
    }

    // Check for task-worthy keywords
    final detected = _detectTaskFromText(text);
    print('DEBUG TASK: _detectTaskFromText("$text") → detected="$detected"');

    if (detected != null) {
      _originalMessage = text;
      _pendingTaskTitle = detected;
      print('DEBUG TASK: Task keyword detected. pendingTaskTitle="$_pendingTaskTitle"');
      _taskCardController.forward(from: 0);
      if (mounted) setState(() => _currentState = VoiceState.confirmingTask);

      // Speak the confirmation question — speak() awaits internally (awaitSpeakCompletion=true)
      final question = 'Should I create a task for your $detected?';
      print('DEBUG TASK: Speaking question: "$question"');
      await _ttsService.speak(question);
      print('DEBUG TASK: Question spoken. Starting confirmation listening...');

      // Now listen for yes/no
      if (mounted && _currentState == VoiceState.confirmingTask) {
        await _startConfirmationListening();
      }
    } else {
      print('DEBUG TASK: No task keyword found. Sending to AI.');
      _sendToAi(text);
    }
  }

  Future<void> _startConfirmationListening() async {
    print('DEBUG TASK: _startConfirmationListening() called.');
    String? capturedReply;

    await _sttService.startListening((text) {
      print('DEBUG TASK: Confirmation STT received: "$text"');
      if (mounted) setState(() => _recognizedText = text);
      capturedReply = text;
      _silenceTimer?.cancel();
      _silenceTimer = Timer(const Duration(milliseconds: 1800), () {
        print('DEBUG TASK: Confirmation silence timer fired. reply="$capturedReply"');
        if (capturedReply != null && capturedReply!.trim().isNotEmpty) {
          _handleConfirmationReply(capturedReply!);
        }
      });
    });
  }

  Future<void> _handleConfirmationReply(String reply) async {
    print('DEBUG TASK: _handleConfirmationReply() called. reply="$reply"');
    _silenceTimer?.cancel();
    await _sttService.stopListening();

    final lower = reply.toLowerCase();
    final isYes = _confirmWords.any((w) => lower.contains(w));
    final isNo = _denyWords.any((w) => lower.contains(w));
    print('DEBUG TASK: isYes=$isYes isNo=$isNo pendingTaskTitle="$_pendingTaskTitle"');

    if (isYes) {
      if (_pendingTaskTitle != null) {
        await _autoCreateTask(_pendingTaskTitle!);
      } else {
        print('DEBUG TASK: ERROR — pendingTaskTitle is null! Cannot create task.');
        if (mounted) _startListening();
      }
    } else if (isNo) {
      print('DEBUG TASK: User said no. Speaking acknowledgement.');
      await _ttsService.speak('Okay, no problem!');
      if (mounted) _sendToAi(_originalMessage);
    } else {
      print('DEBUG TASK: Unclear reply. Asking again.');
      await _ttsService.speak("Sorry, I didn't catch that. Should I create the task? Say yes or no.");
      if (mounted && _currentState == VoiceState.confirmingTask) {
        await _startConfirmationListening();
      }
    }
  }

  Future<void> _autoCreateTask(String taskTitle) async {
    print('DEBUG TASK: _autoCreateTask() called. taskTitle="$taskTitle"');
    final name = taskTitle[0].toUpperCase() + taskTitle.substring(1);
    final lowerMsg = _originalMessage.toLowerCase();

    // ── Date detection ──────────────────────────────────────────
    DateTime taskDate = DateTime.now(); // default: today
    if (lowerMsg.contains('tomorrow')) {
      taskDate = DateTime.now().add(const Duration(days: 1));
    } else if (lowerMsg.contains('next week')) {
      taskDate = DateTime.now().add(const Duration(days: 7));
    } else if (lowerMsg.contains('monday')) {
      taskDate = _nextWeekday(DateTime.monday);
    } else if (lowerMsg.contains('tuesday')) {
      taskDate = _nextWeekday(DateTime.tuesday);
    } else if (lowerMsg.contains('wednesday')) {
      taskDate = _nextWeekday(DateTime.wednesday);
    } else if (lowerMsg.contains('thursday')) {
      taskDate = _nextWeekday(DateTime.thursday);
    } else if (lowerMsg.contains('friday')) {
      taskDate = _nextWeekday(DateTime.friday);
    } else if (lowerMsg.contains('saturday')) {
      taskDate = _nextWeekday(DateTime.saturday);
    } else if (lowerMsg.contains('sunday')) {
      taskDate = _nextWeekday(DateTime.sunday);
    }

    // ── Time detection ───────────────────────────────────────────
    String? taskTime = _extractTime(lowerMsg);
    print('DEBUG TASK: Creating task name="$name" date=$taskDate time=$taskTime originalMsg="$_originalMessage"');

    final task = TaskModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      date: taskDate,
      time: taskTime,
      content: 'Created via voice by Zervis AI',
    );

    try {
      ref.read(taskProvider.notifier).addTask(task);
      print('DEBUG TASK: ✅ addTask() called successfully. Task id=${task.id} date=$taskDate time=$taskTime');
    } catch (e) {
      print('DEBUG TASK: ❌ addTask() threw error: $e');
    }

    _pendingTaskTitle = null;

    // Build spoken confirmation including time if found
    final timePhrase = taskTime != null ? ' at $taskTime' : '';
    if (mounted) setState(() => _currentState = VoiceState.talking);
    print('DEBUG TASK: Speaking confirmation...');
    await _ttsService.speak("Done! I've added $name$timePhrase to your tasks.");
    print('DEBUG TASK: Confirmation spoken. Restarting listening.');

    if (mounted) _startListening();
  }

  /// Parses natural language time from a voice message.
  /// Handles: "at 3 pm", "at 2:30", "at 14:00", "at noon", "at midnight",
  ///          "at half past 3", "at quarter to 5", "at quarter past 4"
  String? _extractTime(String text) {
    // noon / midnight shorthands
    if (text.contains('noon') || text.contains('12 pm') || text.contains('12pm')) return '12:00 PM';
    if (text.contains('midnight')) return '12:00 AM';

    // "half past X" → X:30
    final halfPast = RegExp(r'half past (\d{1,2})').firstMatch(text);
    if (halfPast != null) {
      final h = int.parse(halfPast.group(1)!);
      return _formatHour(h, 30, text);
    }

    // "quarter past X" → X:15
    final quarterPast = RegExp(r'quarter past (\d{1,2})').firstMatch(text);
    if (quarterPast != null) {
      final h = int.parse(quarterPast.group(1)!);
      return _formatHour(h, 15, text);
    }

    // "quarter to X" → (X-1):45
    final quarterTo = RegExp(r'quarter to (\d{1,2})').firstMatch(text);
    if (quarterTo != null) {
      int h = int.parse(quarterTo.group(1)!) - 1;
      if (h < 0) h = 23;
      return _formatHour(h, 45, text);
    }

    // "at 3:30 pm" / "at 14:30" / "at 3 pm" / "at 3pm"
    final timeRegex = RegExp(r'at (\d{1,2})(?::(\d{2}))?\s*(am|pm)?');
    final match = timeRegex.firstMatch(text);
    if (match != null) {
      int hour = int.parse(match.group(1)!);
      final int minute = int.parse(match.group(2) ?? '0');
      final String? ampm = match.group(3);
      return _formatHour(hour, minute, text, ampm: ampm);
    }

    return null; // no time found
  }

  String _formatHour(int hour, int minute, String text, {String? ampm}) {
    // Infer AM/PM from context if not explicit
    if (ampm == 'pm' || text.contains('pm')) {
      if (hour < 12) hour += 12;
    } else if (ampm == 'am' || text.contains('am')) {
      if (hour == 12) hour = 0;
    } else {
      // Heuristic: hours 1–6 without am/pm hint → PM (more natural for meetings)
      if (hour >= 1 && hour <= 6) hour += 12;
    }
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final suffix = hour >= 12 ? 'PM' : 'AM';
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m $suffix';
  }

  /// Returns the next occurrence of a given weekday (1=Mon … 7=Sun).
  DateTime _nextWeekday(int weekday) {
    DateTime d = DateTime.now().add(const Duration(days: 1));
    while (d.weekday != weekday) {
      d = d.add(const Duration(days: 1));
    }
    return d;
  }


  void _sendToAi(String text) {
    setState(() {
      _currentState = VoiceState.thinking;
      _recognizedText = text;
    });
    if (text.trim().isNotEmpty) {
      ref.read(chatProvider.notifier).sendMessage(text);
    } else {
      setState(() => _currentState = VoiceState.idle);
    }
  }

  void _stopListeningAndSend() async {
    _silenceTimer?.cancel();
    await _sttService.stopListening();
    _processRecognizedSpeech(_recognizedText);
  }

  void _cancelListening() async {
    _silenceTimer?.cancel();
    await _sttService.stopListening();
    await _ttsService.stop();
    if (mounted) Navigator.of(context).pop();
  }

  String? _detectTaskFromText(String text) {
    final lower = text.toLowerCase();
    for (final kw in _taskKeywords) {
      if (lower.contains(kw)) return kw;
    }
    return null;
  }

  @override
  void dispose() {
    _silenceTimer?.cancel();
    _orbMorphController.dispose();
    _glowController.dispose();
    _taskCardController.dispose();
    _sttService.stopListening();
    _ttsService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ChatState>(chatProvider, (previous, next) {
      if (previous == null) return;

      // AI started processing
      if (!previous.isTyping && next.isTyping) {
        if (mounted) setState(() => _currentState = VoiceState.thinking);
      }
      // AI started speaking via TTS
      else if (!previous.isTalking && next.isTalking) {
        if (mounted) {
          _silenceTimer?.cancel();
          setState(() => _currentState = VoiceState.talking);
        }
      }
      // TTS finished → restart listening
      else if (previous.isTalking && !next.isTalking) {
        _silenceTimer?.cancel();
        if (mounted) _startListening();
      }
    });

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF0EBFF),
              Color(0xFFE8DEFF),
              Color(0xFFEEE8FF),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(),
              const Spacer(flex: 3),
              _buildOrb(),
              const Spacer(flex: 2),
              _buildStatusDots(),
              const SizedBox(height: 16),
              _buildStatusText(),
              const SizedBox(height: 16),
              // Task confirmation card (slides in when detected)
              if (_currentState == VoiceState.confirmingTask && _pendingTaskTitle != null)
                _buildTaskConfirmCard(),
              const Spacer(flex: 3),
              _buildBottomControls(),
              const SizedBox(height: 12),
              const Text(
                'Zervis AI · Voice Assistant',
                style: TextStyle(color: Color(0xFFAA99CC), fontSize: 12),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskConfirmCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero)
            .animate(CurvedAnimation(parent: _taskCardController, curve: Curves.easeOutCubic)),
        child: FadeTransition(
          opacity: _taskCardController,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.75),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.25)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF8B5CF6).withOpacity(0.12),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B5CF6).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(LucideIcons.clipboardList, color: Color(0xFF7C3AED), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Create task?',
                        style: TextStyle(
                          color: Color(0xFF3D2A70),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _pendingTaskTitle![0].toUpperCase() + _pendingTaskTitle!.substring(1),
                        style: const TextStyle(
                          color: Color(0xFF7C3AED),
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => _autoCreateTask(_pendingTaskTitle!),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7C3AED),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text('Yes', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () async {
                        _taskCardController.reverse();
                        setState(() => _pendingTaskTitle = null);
                        await _ttsService.speak("Okay, no problem!");
                        if (mounted) _sendToAi(_originalMessage);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: const Text('No', style: TextStyle(color: Color(0xFF6D4CB0), fontSize: 14, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _headerIcon(LucideIcons.imageOff),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.55),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: const Color(0xFF8B5CF6).withOpacity(0.1), blurRadius: 12)],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.grid_view_rounded, size: 15, color: Color(0xFF6D4CB0)),
                SizedBox(width: 6),
                Text('Default', style: TextStyle(color: Color(0xFF3D2A70), fontSize: 14, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          _headerIcon(LucideIcons.barChart2),
        ],
      ),
    );
  }

  Widget _headerIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.4), borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: const Color(0xFF8B5CF6), size: 20),
    );
  }

  Widget _buildOrb() {
    return AnimatedBuilder(
      animation: Listenable.merge([_orbMorphController, _glowController]),
      builder: (context, _) {
        final glow = _glowController.value;
        final t = _orbMorphController.value;
        final outerSize = 220.0 + glow * (_currentState == VoiceState.talking ? 30 : _currentState == VoiceState.confirmingTask ? 8 : 15);

        return SizedBox(
          width: outerSize,
          height: outerSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: outerSize,
                height: outerSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [const Color(0xFF8B5CF6).withOpacity(0.12 + glow * 0.08), Colors.transparent],
                  ),
                ),
              ),
              Container(
                width: 175,
                height: 175,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.35),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF8B5CF6).withOpacity(0.18 + glow * 0.12), blurRadius: 30, spreadRadius: 4),
                  ],
                ),
              ),
              ClipOval(
                child: CustomPaint(
                  size: const Size(140, 140),
                  painter: _MorphBlobPainter(
                    morphValue: t,
                    state: _currentState,
                    glowValue: glow,
                  ),
                ),
              ),
              // Inner icon/spinner
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _currentState == VoiceState.thinking
                    ? SizedBox(
                        key: const ValueKey('loader'),
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: const AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : Icon(
                        key: ValueKey(_currentState),
                        _currentState == VoiceState.confirmingTask
                            ? LucideIcons.clipboardList
                            : _currentState == VoiceState.listening
                                ? LucideIcons.mic
                                : _currentState == VoiceState.talking
                                    ? LucideIcons.volume2
                                    : LucideIcons.micOff,
                        color: Colors.white,
                        size: 38,
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusDots() {
    if (_currentState == VoiceState.thinking) return _ThinkingDots();
    return const SizedBox(height: 12);
  }

  Widget _buildStatusText() {
    String text;
    switch (_currentState) {
      case VoiceState.listening:
        text = _recognizedText.isNotEmpty ? _recognizedText : "I'm listening\u2026";
        break;
      case VoiceState.thinking:
        text = '${widget.aiName} is thinking\u2026';
        break;
      case VoiceState.talking:
        text = '${widget.aiName} is talking\u2026';
        break;
      case VoiceState.confirmingTask:
        text = 'Say "Yes" to confirm or "No" to skip';
        break;
      case VoiceState.idle:
        text = 'Tap to speak';
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: Text(
          text,
          key: ValueKey(text),
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Color(0xFF3D2A70), fontSize: 17, fontWeight: FontWeight.w500, height: 1.5),
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () {
            if (_currentState == VoiceState.listening) {
              _stopListeningAndSend();
            } else if (_currentState == VoiceState.idle) {
              _startListening();
            }
          },
          child: AnimatedBuilder(
            animation: _glowController,
            builder: (_, __) => Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF8B5CF6).withOpacity(0.20 + _glowController.value * 0.15),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(
                _currentState == VoiceState.listening ? LucideIcons.mic : LucideIcons.micOff,
                color: const Color(0xFF6D4CB0),
                size: 28,
              ),
            ),
          ),
        ).animate().scale(duration: 300.ms, curve: Curves.easeOut),
        const SizedBox(width: 32),
        GestureDetector(
          onTap: _cancelListening,
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 16, offset: const Offset(0, 4))],
            ),
            child: const Icon(LucideIcons.x, color: Color(0xFF6D4CB0), size: 28),
          ),
        ).animate().scale(duration: 300.ms, delay: 80.ms, curve: Curves.easeOut),
      ],
    );
  }
}

// --- Morphing Blob Painter ---
class _MorphBlobPainter extends CustomPainter {
  final double morphValue;
  final VoiceState state;
  final double glowValue;
  _MorphBlobPainter({required this.morphValue, required this.state, required this.glowValue});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;

    Color c1, c2, c3;
    switch (state) {
      case VoiceState.confirmingTask:
        c1 = const Color(0xFF10B981); c2 = const Color(0xFF059669); c3 = const Color(0xFF6EE7B7);
        break;
      default:
        c1 = const Color(0xFFAB8FF0); c2 = const Color(0xFF7C3AED); c3 = const Color(0xFF5B21B6);
    }

    final paint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.4),
        radius: 1.0,
        colors: [c1, c2, c3],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));

    final path = Path();
    const int points = 6;
    final offsets = <Offset>[];
    for (int i = 0; i < points; i++) {
      final angle = (i / points) * 2 * math.pi;
      final blobFactor = 0.85 + 0.15 * math.sin(angle * 2 + morphValue * math.pi * 2);
      offsets.add(Offset(cx + r * blobFactor * math.cos(angle), cy + r * blobFactor * math.sin(angle)));
    }
    path.moveTo(offsets[0].dx, offsets[0].dy);
    for (int i = 0; i < points; i++) {
      final next = offsets[(i + 1) % points];
      final curr = offsets[i];
      final cp1 = Offset(
        (curr.dx + next.dx) / 2 - (next.dy - curr.dy) * 0.2,
        (curr.dy + next.dy) / 2 + (next.dx - curr.dx) * 0.2,
      );
      path.quadraticBezierTo(cp1.dx, cp1.dy, next.dx, next.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_MorphBlobPainter old) =>
      old.morphValue != morphValue || old.state != state || old.glowValue != glowValue;
}

// --- Thinking Dots ---
class _ThinkingDots extends StatefulWidget {
  @override
  State<_ThinkingDots> createState() => _ThinkingDotsState();
}

class _ThinkingDotsState extends State<_ThinkingDots> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (i) {
          final offset = math.sin((_ctrl.value * 2 * math.pi) - (i * 0.8));
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: 8, height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color.lerp(const Color(0xFFCBB8F8), const Color(0xFF7C3AED), (offset + 1) / 2),
            ),
            transform: Matrix4.translationValues(0, -offset * 6, 0),
          );
        }),
      ),
    );
  }
}

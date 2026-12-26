import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../dal/local/voice_recorder.dart';
import '../../../domain/models/voice.dart';
import '../../../domain/services/voice_input_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/tokens.dart';

/// Foreground dictation control shared by normal chat and Remote Control.
class VoiceInput extends StatefulWidget {
  const VoiceInput({
    super.key,
    required this.transcribe,
    required this.onText,
    this.recorder,
    this.enabled = true,
    this.onBusyChanged,
  });
  final VoiceTranscriber transcribe;
  final ValueChanged<String> onText;
  final VoiceRecorder? recorder;
  final bool enabled;
  final ValueChanged<bool>? onBusyChanged;
  @override
  State<VoiceInput> createState() => _VoiceInputState();
}

class _VoiceInputState extends State<VoiceInput> with WidgetsBindingObserver {
  late VoiceInputController voice;
  late VoiceRecorder recorder;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    recorder = widget.recorder ?? createVoiceRecorder();
    voice = VoiceInputController(
      recorder: recorder,
      transcribe: (clip, cancel) => widget.transcribe(clip, cancel),
      onText: (text) {
        if (!mounted) return;
        widget.onText(text);
        unawaited(
          SemanticsService.sendAnnouncement(
            View.of(context),
            AppLocalizations.of(context).voiceTranscriptReady,
            Directionality.of(context),
          ),
        );
      },
    )..addListener(_changed);
  }

  bool _lastBusy = false;
  void _changed() {
    if (!mounted) return;
    if (voice.busy != _lastBusy) {
      _lastBusy = voice.busy;
      widget.onBusyChanged?.call(_lastBusy);
    }
    setState(() {});
  }

  @override
  void didUpdateWidget(VoiceInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled && !widget.enabled) unawaited(voice.cancel());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Permission dialogs can make the Activity inactive. Native start also
    // requires a resumed Activity, so do not race the permission response.
    if (state != AppLifecycleState.resumed &&
        (voice.phase == VoicePhase.recording ||
            (kIsWeb &&
                (state == AppLifecycleState.hidden ||
                    state == AppLifecycleState.detached)))) {
      unawaited(voice.cancel());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    voice.removeListener(_changed);
    voice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!recorder.supported) return const SizedBox.shrink();
    final l = AppLocalizations.of(context), p = Palette.from(context);
    final error = switch (voice.failure) {
      VoiceFailure.permission => l.voicePermission,
      VoiceFailure.settings => l.voiceSettings,
      VoiceFailure.capture => l.voiceCaptureFailed,
      VoiceFailure.transcription => l.voiceTranscriptionFailed,
      null => null,
    };
    final recording = voice.phase == VoicePhase.recording;
    final working =
        voice.phase == VoicePhase.transcribing ||
        voice.phase == VoicePhase.permission;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (recording) ...[
          Semantics(
            label: l.voiceRecording,
            child: ClipRect(
              child: CustomPaint(
                key: const Key('voice-waveform'),
                size: const Size(32, 24),
                painter: _Waveform(List.of(voice.levels), p.text2),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '${voice.elapsed.inMinutes}:${(voice.elapsed.inSeconds % 60).toString().padLeft(2, '0')}',
            style: TextStyles.caption1.copyWith(color: p.muted),
          ),
        ],
        if (working)
          Tooltip(
            message: voice.phase == VoicePhase.permission
                ? l.voicePermission
                : l.voiceTranscribing,
            child: const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        if (error != null)
          Tooltip(
            message: error,
            child: Semantics(
              liveRegion: true,
              label: error,
              child: AppIcon(AppIcons.error, color: p.dangerForeground, size: 20),
            ),
          ),
        if (voice.canRetry)
          IconButton(
            tooltip: l.retry,
            onPressed: voice.retry,
            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            padding: EdgeInsets.zero,
            icon: const AppIcon(AppIcons.retry),
          ),
        if (!working && !voice.canRetry)
          IconButton(
            key: const Key('voice-record'),
            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            padding: EdgeInsets.zero,
            tooltip: recording ? l.voiceStop : l.voiceStart,
            onPressed: widget.enabled
                ? (recording ? voice.stop : voice.start)
                : null,
            icon: AppIcon(
              recording ? AppIcons.stop : AppIcons.microphone,
              color: recording ? p.text2 : null,
            ),
          ),
        if (voice.busy || error != null)
          IconButton(
            key: const Key('voice-cancel'),
            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            padding: EdgeInsets.zero,
            tooltip: l.voiceCancel,
            onPressed: voice.cancel,
            icon: const AppIcon(AppIcons.close),
          ),
      ],
    );
  }
}

class _Waveform extends CustomPainter {
  const _Waveform(this.levels, this.color);
  final List<double> levels;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final maxBars = (size.width / 4).floor().clamp(1, 48);
    final visible = levels
        .skip((levels.length - maxBars).clamp(0, levels.length))
        .toList();
    for (var i = 0; i < visible.length; i++) {
      final height = 1 + visible[i] * (size.height - 2);
      final x = size.width - (visible.length - i) * 4 + 2;
      canvas.drawLine(
        Offset(x, (size.height - height) / 2),
        Offset(x, (size.height + height) / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Waveform oldDelegate) => true;
}

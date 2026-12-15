import 'package:flutter/services.dart';

import '../../core/utils/platform.dart';
import '../../domain/models/voice.dart';

/// Native voice channel shared by Android and Apple runners. Audio stays in private cache.
class AndroidVoiceRecorder implements VoiceRecorder {
  static const _method = MethodChannel('com.asodya.cortex/voice');
  static final _samples = const EventChannel('com.asodya.cortex/voice_levels')
      .receiveBroadcastStream()
      .where((value) => value is Map)
      .map((value) {
        final data = value as Map;
        return VoiceSample(
          id: data['id'] as String? ?? '',
          type: data['type'] as String? ?? '',
          peak: (data['peak'] as num?)?.toInt() ?? 0,
          elapsed: Duration(
            milliseconds: (data['elapsed_ms'] as num?)?.toInt() ?? 0,
          ),
        );
      });
  @override
  bool get supported => isNativeVoicePlatform;
  @override
  Stream<VoiceSample> get samples => _samples;
  @override
  Future<VoicePermission> requestPermission() async {
    final data = await _method.invokeMapMethod<String, dynamic>('permission');
    return VoicePermission(
      granted: data?['granted'] == true,
      settingsRequired: data?['settings_required'] == true,
    );
  }

  @override
  Future<String> start() async {
    final data = await _method.invokeMapMethod<String, dynamic>('start');
    final id = data?['id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('Invalid capture');
    }
    return id;
  }

  @override
  Future<VoiceClip> stop(String id) async {
    final data = await _method.invokeMapMethod<String, dynamic>('stop', {
      'id': id,
    });
    if (data == null || data['bytes'] is! Uint8List) {
      throw const FormatException('Invalid audio');
    }
    return VoiceClip(
      bytes: data['bytes'] as Uint8List,
      name: data['name'] as String,
      contentType: data['content_type'] as String,
      duration: Duration(milliseconds: (data['duration_ms'] as num).toInt()),
    );
  }

  @override
  Future<void> cancel(String id) => _method.invokeMethod('cancel', {'id': id});
}

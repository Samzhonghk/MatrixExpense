import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vosk_flutter/vosk_flutter.dart';
import 'dart:convert';

part 'voice_service.g.dart';

class VoiceService {
  final VoskFlutterPlugin _vosk = VoskFlutterPlugin.instance();
  Model? _model;
  Recognizer? _recognizer;
  SpeechService? _speechService;
  bool _isAvailable = false;

  Future<bool> initialize() async {
    if (!_isAvailable) {
      try {
        final modelPath = await ModelLoader().loadFromAssets('assets/models/vosk-model-small-cn-0.22.zip');
        _model = await _vosk.createModel(modelPath);
        _recognizer = await _vosk.createRecognizer(model: _model!, sampleRate: 16000);
        _speechService = await _vosk.initSpeechService(_recognizer!);
        _isAvailable = true;
      } catch (e) {
        print('Vosk init error: $e');
        _isAvailable = false;
      }
    }
    return _isAvailable;
  }

  Future<void> startListening({
    required Function(String) onResult,
  }) async {
    if (!_isAvailable) {
      final available = await initialize();
      if (!available) return;
    }

    _speechService?.onPartial().listen((partial) {
       try {
         final data = jsonDecode(partial);
         onResult(data['partial'] ?? '');
       } catch (e) {
         print('Vosk partial error: $e');
       }
    });
    
    _speechService?.onResult().listen((result) {
       try {
         final data = jsonDecode(result);
         onResult(data['text'] ?? '');
       } catch (e) {
         print('Vosk result error: $e');
       }
    });

    await _speechService?.start();
  }

  Future<void> stopListening() async {
    await _speechService?.stop();
  }
  
  void dispose() {
    _speechService?.dispose();
    _recognizer?.dispose();
    _model?.dispose();
  }

  bool get isListening => false; // Placeholder
  bool get isAvailable => _isAvailable;
}

@riverpod
VoiceService voiceService(VoiceServiceRef ref) {
  final service = VoiceService();
  ref.onDispose(() => service.dispose());
  return service;
}

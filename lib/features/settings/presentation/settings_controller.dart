import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'settings_controller.g.dart';

@riverpod
class SettingsController extends _$SettingsController {
  @override
  FutureOr<SettingsState> build() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsState(
      performanceMode: prefs.getBool('performanceMode') ?? true,
      pushNotifications: prefs.getBool('pushNotifications') ?? true,
      voiceInput: prefs.getBool('voiceInput') ?? true,
      autoBackup: prefs.getBool('autoBackup') ?? false,
      biometrics: prefs.getBool('biometrics') ?? false,
      languageCode: prefs.getString('language_code') ?? 'en',
    );
  }

  Future<void> togglePerformanceMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('performanceMode', value);
    state = AsyncData(state.value!.copyWith(performanceMode: value));
  }

  Future<void> togglePushNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pushNotifications', value);
    state = AsyncData(state.value!.copyWith(pushNotifications: value));
  }

  Future<void> toggleVoiceInput(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('voiceInput', value);
    state = AsyncData(state.value!.copyWith(voiceInput: value));
  }

  Future<void> toggleAutoBackup(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('autoBackup', value);
    state = AsyncData(state.value!.copyWith(autoBackup: value));
  }

  Future<void> toggleBiometrics(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometrics', value);
    state = AsyncData(state.value!.copyWith(biometrics: value));
  }
  
  Future<void> setLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', languageCode);
    state = AsyncData(state.value!.copyWith(languageCode: languageCode));
  }
}

class SettingsState {
  final bool performanceMode;
  final bool pushNotifications;
  final bool voiceInput;
  final bool autoBackup;
  final bool biometrics;
  final String languageCode;

  SettingsState({
    required this.performanceMode,
    required this.pushNotifications,
    required this.voiceInput,
    required this.autoBackup,
    required this.biometrics,
    required this.languageCode,
  });

  SettingsState copyWith({
    bool? performanceMode,
    bool? pushNotifications,
    bool? voiceInput,
    bool? autoBackup,
    bool? biometrics,
    String? languageCode,
  }) {
    return SettingsState(
      performanceMode: performanceMode ?? this.performanceMode,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      voiceInput: voiceInput ?? this.voiceInput,
      autoBackup: autoBackup ?? this.autoBackup,
      biometrics: biometrics ?? this.biometrics,
      languageCode: languageCode ?? this.languageCode,
    );
  }
}

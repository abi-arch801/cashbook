import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppSettings {
  final bool pushNotifications;
  final bool emailNotifications;
  final bool twoFactorAuth;
  final bool biometric;

  const AppSettings({
    this.pushNotifications = true,
    this.emailNotifications = true,
    this.twoFactorAuth = false,
    this.biometric = false,
  });

  AppSettings copyWith({bool? pushNotifications, bool? emailNotifications, bool? twoFactorAuth, bool? biometric}) =>
      AppSettings(
        pushNotifications: pushNotifications ?? this.pushNotifications,
        emailNotifications: emailNotifications ?? this.emailNotifications,
        twoFactorAuth: twoFactorAuth ?? this.twoFactorAuth,
        biometric: biometric ?? this.biometric,
      );
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) => SettingsNotifier());

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(const AppSettings());
  void toggle(String key) {
    switch (key) {
      case 'push': state = state.copyWith(pushNotifications: !state.pushNotifications); break;
      case 'email': state = state.copyWith(emailNotifications: !state.emailNotifications); break;
      case '2fa': state = state.copyWith(twoFactorAuth: !state.twoFactorAuth); break;
      case 'bio': state = state.copyWith(biometric: !state.biometric); break;
    }
  }
}

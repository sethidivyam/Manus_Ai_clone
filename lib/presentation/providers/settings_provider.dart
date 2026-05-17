import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/storage_service.dart';

final apiKeyProvider = NotifierProvider<ApiKeyNotifier, String?>(ApiKeyNotifier.new);

class ApiKeyNotifier extends Notifier<String?> {
  @override
  String? build() {
    return ref.read(storageServiceProvider).getApiKey();
  }

  Future<void> saveKey(String key) async {
    await ref.read(storageServiceProvider).saveApiKey(key);
    state = key;
  }

  bool get hasKey => state != null && state!.isNotEmpty;
}

final onboardingProvider =
    NotifierProvider<OnboardingNotifier, bool>(OnboardingNotifier.new);

class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() {
    return ref.read(storageServiceProvider).isOnboardingComplete();
  }

  Future<void> complete() async {
    await ref.read(storageServiceProvider).setOnboardingComplete();
    state = true;
  }

  Future<void> signOut() async {
    await ref.read(storageServiceProvider).clearOnboarding();
    state = false;
  }
}

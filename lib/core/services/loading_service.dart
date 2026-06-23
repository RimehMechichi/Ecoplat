import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';

class LoadingService {
  final WidgetRef ref;

  LoadingService(this.ref);

  void show({String? message}) {
    ref.read(globalLoadingControllerProvider.notifier).show(message: message);
  }

  void hide() {
    ref.read(globalLoadingControllerProvider.notifier).hide();
  }

  Future<T> whileLoading<T>(
    Future<T> Function() action, {
    String? message,
  }) async {
    show(message: message);
    try {
      return await action();
    } finally {
      hide();
    }
  }
}
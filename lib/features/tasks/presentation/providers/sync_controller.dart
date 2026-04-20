import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';

class SyncController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
    await _refresh();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_refresh);
  }

  Future<void> _refresh() async {
    final repo = ref.read(taskRepositoryImplProvider);
    await repo.refresh();
  }
}

final syncControllerProvider =
    AsyncNotifierProvider<SyncController, void>(SyncController.new);

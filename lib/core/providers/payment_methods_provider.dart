import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/paiement/models/payment_method_model.dart';

const _kStorageKey = 'ecoplat_payment_methods';

final paymentMethodsProvider =
    NotifierProvider<PaymentMethodsNotifier, List<PaymentMethodModel>>(
  PaymentMethodsNotifier.new,
);

class PaymentMethodsNotifier extends Notifier<List<PaymentMethodModel>> {
  @override
  List<PaymentMethodModel> build() {
    _load();
    return [];
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kStorageKey);

      if (raw != null) {
        state = PaymentMethodModel.listFromJson(raw);
      }
    } catch (_) {
      state = [];
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kStorageKey,
      PaymentMethodModel.listToJson(state),
    );
  }

  Future<void> add(PaymentMethodModel method) async {
    final isFirst = state.isEmpty;

    state = [
      ...state,
      method.copyWith(isDefault: isFirst),
    ];

    await _save();
  }

  Future<void> update(PaymentMethodModel updated) async {
    state = state
        .map((m) => m.id == updated.id ? updated : m)
        .toList();

    await _save();
  }

  Future<void> setDefault(String id) async {
    state = state
        .map((m) => m.copyWith(isDefault: m.id == id))
        .toList();

    await _save();
  }

  Future<void> delete(String id) async {
    final updated = state.where((m) => m.id != id).toList();

    final hadDefault =
        state.any((m) => m.id == id && m.isDefault);

    if (hadDefault && updated.isNotEmpty) {
      updated[0] = updated[0].copyWith(isDefault: true);
    }

    state = updated;

    await _save();
  }
}
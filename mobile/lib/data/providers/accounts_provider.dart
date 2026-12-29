import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bookie_ai/core/analytics/analytics.dart';
import 'package:bookie_ai/core/constants/api_constants.dart';
import 'package:bookie_ai/data/models/account_model.dart';
import 'package:bookie_ai/data/models/transaction_model.dart';
import 'package:bookie_ai/core/utils/json_parsers.dart';
import 'package:bookie_ai/data/services/api_service.dart';

class AccountsNotifier extends StateNotifier<AsyncValue<List<Account>>> {
  final ApiService _api;

  AccountsNotifier(this._api) : super(const AsyncValue.loading()) {
    fetchAccounts();
  }

  Future<void> fetchAccounts() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final response = await _api.get(ApiConstants.accounts);
      final items = response.data['data'] as List<dynamic>;
      return items
          .map((e) => Account.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  Future<Account> createAccount(Map<String, dynamic> data) async {
    final response = await _api.post(ApiConstants.accounts, data: data);
    final account =
        Account.fromJson(response.data['data'] as Map<String, dynamic>);
    Analytics.capture('account_added', {
      if (data['type'] case final String type) 'type': type,
      if (data['currency'] case final String currency) 'currency': currency,
    });

    state.whenData((accounts) {
      state = AsyncValue.data([...accounts, account]);
    });

    return account;
  }

  Future<Account> updateAccount(String id, Map<String, dynamic> data) async {
    final response = await _api.patch(ApiConstants.account(id), data: data);
    final updated =
        Account.fromJson(response.data['data'] as Map<String, dynamic>);

    state.whenData((accounts) {
      state = AsyncValue.data([
        for (final a in accounts)
          if (a.id == id) updated else a,
      ]);
    });

    return updated;
  }

  Future<void> deleteAccount(String id) async {
    await _api.delete(ApiConstants.account(id));

    state.whenData((accounts) {
      state = AsyncValue.data(
        accounts.where((a) => a.id != id).toList(),
      );
    });
  }

  /// Records the real balance for an account. The server creates an
  /// adjustment transaction for any drift. Returns the drift
  /// (actual minus what BookieAI had).
  Future<double> reconcile(String id, double actualBalance) async {
    final response = await _api.post(
      ApiConstants.reconcileAccount(id),
      data: {'balance': actualBalance, 'source': 'MANUAL'},
    );
    final result = response.data['data'] as Map<String, dynamic>;
    await fetchAccounts();
    return (result['drift'] as num?)?.toDouble() ?? 0;
  }
}

final accountsProvider =
    StateNotifierProvider<AccountsNotifier, AsyncValue<List<Account>>>((ref) {
  return AccountsNotifier(ref.read(apiServiceProvider));
});

/// The latest transactions in one account (filtered by the server, so it
/// isn't limited to whatever page the main list happened to load).
final accountTransactionsProvider = FutureProvider.autoDispose
    .family<List<Transaction>, String>((ref, accountId) async {
  final response = await ref.read(apiServiceProvider).get(
    ApiConstants.transactions,
    queryParameters: {'accountId': accountId, 'limit': '10', 'page': '1'},
  );
  final body = response.data['data'];
  final items = body is Map ? body['data'] as List<dynamic> : body as List<dynamic>;
  return items
      .map((e) => Transaction.fromJson(e as Map<String, dynamic>))
      .toList();
});

class Reconciliation {
  const Reconciliation({
    required this.balance,
    required this.source,
    required this.drift,
    required this.createdAt,
  });

  final double balance;
  final String source;
  final double drift;
  final DateTime createdAt;

  factory Reconciliation.fromJson(Map<String, dynamic> json) => Reconciliation(
        balance: parseDouble(json['balance']),
        source: json['source'] as String? ?? 'MANUAL',
        drift: parseDouble(json['driftAmount']),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

final reconciliationsProvider = FutureProvider.autoDispose
    .family<List<Reconciliation>, String>((ref, accountId) async {
  final response = await ref
      .read(apiServiceProvider)
      .get(ApiConstants.accountReconciliations(accountId));
  return (response.data['data'] as List<dynamic>)
      .map((e) => Reconciliation.fromJson(e as Map<String, dynamic>))
      .toList();
});

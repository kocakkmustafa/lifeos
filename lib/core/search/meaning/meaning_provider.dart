import 'dart:typed_data';

import 'package:meta/meta.dart';

import 'package:lifeos/core/search/meaning/meaning_vectors.dart';

/// L2-190 — an outside service that turns texts into meaning vectors for one
/// account. Nothing reaches it unless [RemoteMeaningEmbedder] let the call
/// through (switch on, a signed-in account, that account's own consent).
abstract interface class MeaningProvider {
  /// Name and version of the service's model, e.g. `fake-remote-1`. Vectors
  /// of another model are never compared with these.
  String get modelId;

  /// Length of every vector it gives.
  int get dimensions;

  /// Who receives the texts, as shown in the consent (company name).
  String get recipient;

  /// Country where the texts are handled, as shown in the consent.
  String get country;

  /// One unit-length vector per text, in the same order, for [account].
  Future<List<Float32List>> embed(
    List<String> texts, {
    required String account,
  });

  /// Asks the service to delete everything it holds for [account]. Called on
  /// a withdrawal; never throws past the caller's own handling.
  Future<void> forget(String account);
}

/// The meaning vectors of the search index from a [MeaningProvider], with
/// the account's consent checked right before every call and again after
/// it. Refused or changed in between: it throws [MeaningRefused], so the
/// search keeps the hits of the words and keeps no vector.
///
/// The guest is never let through: a deletion at the service needs an
/// account.
class RemoteMeaningEmbedder implements MeaningEmbedder {
  RemoteMeaningEmbedder(
    this._provider, {
    required this.activeAccount,
    required this.generation,
    required this.allowed,
  });

  final MeaningProvider _provider;

  /// The signed-in account now; null for the guest.
  final String? Function() activeAccount;

  /// Raised by every account change (also A to B and back to A).
  final int Function() generation;

  /// Whether [account] gave the meaning consent of the text shown now.
  final bool Function(String account) allowed;

  @visibleForTesting
  MeaningProvider get provider => _provider;

  @override
  String get modelId => _provider.modelId;

  @override
  int get dimensions => _provider.dimensions;

  final Set<Future<void>> _inFlight = {};

  /// Completes when every call that was on its way when asked has ended
  /// (answered or failed). A withdrawal waits for it before the deletion.
  Future<void> idle() => Future.wait([..._inFlight]);

  @override
  Future<List<Float32List>> embed(List<String> texts) async {
    final account = activeAccount();
    final gen = generation();
    if (account == null || !allowed(account)) throw const MeaningRefused();
    final call = _provider.embed(texts, account: account);
    final ended = call.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    _inFlight.add(ended);
    final List<Float32List> out;
    try {
      out = await call;
    } finally {
      _inFlight.remove(ended);
    }
    // Another account, or the consent withdrawn, while the service answered:
    // the vectors are not handed out.
    if (generation() != gen ||
        activeAccount() != account ||
        !allowed(account)) {
      throw const MeaningRefused();
    }
    return out;
  }
}

/// A meaning call that was not let through; it carries no data.
final class MeaningRefused implements Exception {
  const MeaningRefused();

  @override
  String toString() => 'MeaningRefused';
}

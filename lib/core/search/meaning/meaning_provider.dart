import 'dart:async';
import 'dart:typed_data';

import 'package:meta/meta.dart';

import 'package:lifeos/core/localization/country_names.dart';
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

  /// Country where the texts are handled: its ISO 3166 alpha-2 code, one of
  /// `kNamedCountries`. The consent shows its name in the app's language and
  /// cannot be given, and nothing is sent, while the app has no name for it.
  /// Another recipient or country needs a new `meaningConsentVersion`.
  String get countryCode;

  /// One unit-length vector per text, in the same order, for [account]. The
  /// call must end by itself, also without an answer: a deletion counts as
  /// done only when no text is on its way any more.
  Future<List<Float32List>> embed(
    List<String> texts, {
    required String account,
  });

  /// Asks the service to delete everything it holds for [account]. Called on
  /// a withdrawal, and after the account's records left this phone: then the
  /// account is no longer signed in and may no longer exist, and the service
  /// must take the request all the same. Asked again until it completes; a
  /// second deletion does no harm.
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
    this.limit = const Duration(seconds: 5),
    this.pause = const Duration(minutes: 1),
    this.clock = DateTime.now,
  });

  final MeaningProvider _provider;

  /// The signed-in account now; null for the guest.
  final String? Function() activeAccount;

  /// Raised by every account change (also A to B and back to A).
  final int Function() generation;

  /// Whether [account] gave the meaning consent of the text shown now.
  final bool Function(String account) allowed;

  /// How long the search waits for one answer; then the words alone count.
  final Duration limit;

  /// After an answer that did not come in time the service is left alone for
  /// this long, so that not every search waits for [limit] again.
  final Duration pause;

  final DateTime Function() clock;
  DateTime? _lateAt;

  bool get _paused {
    final at = _lateAt;
    if (at == null) return false;
    final since = clock().difference(at);
    // A clock set back does not make the pause longer.
    return !since.isNegative && since < pause;
  }

  @visibleForTesting
  MeaningProvider get provider => _provider;

  @override
  String get modelId => _provider.modelId;

  @override
  int get dimensions => _provider.dimensions;

  final Set<Future<void>> _inFlight = {};

  /// Completes when every call that was on its way when asked has ended
  /// (answered or failed), also one the search no longer waits for. A
  /// withdrawal waits for it, up to its own limit, before the deletion.
  Future<void> idle() => Future.wait([..._inFlight]);

  @override
  Future<List<Float32List>> embed(List<String> texts) async {
    final account = activeAccount();
    final gen = generation();
    if (account == null || !allowed(account)) throw const MeaningRefused();
    if (_paused || !kNamedCountries.contains(_provider.countryCode)) {
      throw const MeaningRefused();
    }
    final call = _provider.embed(texts, account: account);
    final ended = call.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    _inFlight.add(ended);
    unawaited(ended.whenComplete(() => _inFlight.remove(ended)));
    final List<Float32List> out;
    try {
      out = await call.timeout(limit);
      _lateAt = null;
    } on TimeoutException {
      _lateAt = clock();
      rethrow;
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

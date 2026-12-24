import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// The store's own subscriptions page: the only place where a subscription
/// ends. Deleting an account does not end it.
String storeSubscriptionsUrl([TargetPlatform? platform]) =>
    (platform ?? defaultTargetPlatform) == TargetPlatform.android
    ? 'https://play.google.com/store/account/subscriptions'
    : 'https://apps.apple.com/account/subscriptions';

/// Opens [storeSubscriptionsUrl] outside the app. False when it could not be
/// opened; never throws.
Future<bool> openStoreSubscriptions({
  @visibleForTesting Future<bool> Function(Uri url)? launch,
}) async {
  final url = Uri.parse(storeSubscriptionsUrl());
  try {
    return await (launch ??
        (u) => launchUrl(u, mode: LaunchMode.externalApplication))(url);
  } catch (_) {
    return false;
  }
}

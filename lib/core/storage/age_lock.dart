/// The age lock (LIFE-036) as other parts of the app ask for it: while it
/// holds, only export, sign-in and deletion are open, nothing is synchronised
/// and no record changes its owner.
abstract final class AgeLock {
  /// [meta]: the device-wide `app_meta` map; null while storage is closed.
  static bool holds(Map<String, dynamic>? meta) =>
      meta?['ageDeclaration'] == 'under18';
}

/// Spotify integration service.
/// Requires MANUAL API key setup (V2-032).
/// Provides a stub interface for mood correlation module.
class SpotifyService {
  SpotifyService._();
  static final instance = SpotifyService._();

  bool _authenticated = false;

  bool get isAuthenticated => _authenticated;

  /// Start OAuth flow. Requires client ID/secret in .env.
  Future<bool> authenticate() async {
    // Requires manual Spotify app setup (V2-032)
    _authenticated = false;
    return _authenticated;
  }

  /// Get weekly listening history with audio features.
  /// Returns list of (trackName, valence, energy, danceability).
  Future<List<SpotifyTrackMood>?> getWeeklyMood() async {
    if (!_authenticated) return null;
    return null;
  }

  /// Average valence (happiness) from recent tracks: 0.0 - 1.0.
  Future<double?> getAverageValence() async {
    if (!_authenticated) return null;
    return null;
  }
}

class SpotifyTrackMood {
  final String trackName;
  final double valence; // 0-1: sad to happy
  final double energy; // 0-1: calm to energetic
  final double danceability; // 0-1

  const SpotifyTrackMood({
    required this.trackName,
    required this.valence,
    required this.energy,
    required this.danceability,
  });
}

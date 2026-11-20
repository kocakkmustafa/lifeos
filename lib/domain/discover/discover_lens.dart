/// Discover (Keşfet) lens definitions — single source of truth (LIFE-P0-07).
///
/// Pure Dart value objects. A lens only points at an EXISTING area route; it
/// carries no data, counts or permissions. The widget layer resolves the two
/// l10n keys into text.
enum DiscoverLensId { life, finance, health, educationWork, assets }

class DiscoverLens {
  final DiscoverLensId id;

  /// Existing go_router path of the area (unchanged by this feature).
  final String route;

  /// ARB key of the lens title.
  final String titleKey;

  /// ARB key of the single "viewing question" line.
  final String questionKey;

  const DiscoverLens({
    required this.id,
    required this.route,
    required this.titleKey,
    required this.questionKey,
  });
}

const List<DiscoverLens> discoverLenses = [
  DiscoverLens(
    id: DiscoverLensId.life,
    route: '/life-dashboard',
    titleKey: 'homeDomainLife',
    questionKey: 'discoverLensLifeQuestion',
  ),
  DiscoverLens(
    id: DiscoverLensId.finance,
    route: '/finance',
    titleKey: 'homeDomainFinance',
    questionKey: 'discoverLensFinanceQuestion',
  ),
  DiscoverLens(
    id: DiscoverLensId.health,
    route: '/health',
    titleKey: 'homeDomainHealth',
    questionKey: 'discoverLensHealthQuestion',
  ),
  DiscoverLens(
    id: DiscoverLensId.educationWork,
    route: '/education',
    titleKey: 'discoverLensEducationWorkTitle',
    questionKey: 'discoverLensEducationWorkQuestion',
  ),
  DiscoverLens(
    id: DiscoverLensId.assets,
    route: '/assets',
    titleKey: 'homeDomainAssets',
    questionKey: 'discoverLensAssetsQuestion',
  ),
];

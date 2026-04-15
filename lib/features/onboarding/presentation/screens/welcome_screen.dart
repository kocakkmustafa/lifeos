import 'package:flutter/material.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeInAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeInAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: GlassTheme.backgroundGradient,
        child: SafeArea(
          child: Column(
            children: [
              // Logo/Title section with animation
              Expanded(
                flex: 2,
                child: Center(
                  child: FadeTransition(
                    opacity: _fadeInAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Logo placeholder (can be replaced with actual logo)
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: GlassTheme.primaryGradient,
                              ),
                              borderRadius:
                                  BorderRadius.circular(GlassTheme.radiusXl),
                            ),
                            child: const Icon(
                              Icons.favorite,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'LifeOS',
                            style: GlassTheme.headingLarge.copyWith(
                              fontSize: 40,
                              color: GlassTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Hayatını İşletmeye Başla',
                            style: GlassTheme.bodyMedium.copyWith(
                              color: GlassTheme.textSecondary,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Feature highlights section
              Expanded(
                flex: 2,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: GlassTheme.spacingMd),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildFeatureCard(
                        title: 'Sağlık',
                        icon: Icons.favorite,
                        color: GlassTheme.healthColor,
                      ),
                      const SizedBox(height: GlassTheme.spacingMd),
                      _buildFeatureCard(
                        title: 'Finans',
                        icon: Icons.trending_up,
                        color: GlassTheme.financeColor,
                      ),
                      const SizedBox(height: GlassTheme.spacingMd),
                      _buildFeatureCard(
                        title: 'Eğitim',
                        icon: Icons.school,
                        color: GlassTheme.educationColor,
                      ),
                    ],
                  ),
                ),
              ),
              // CTA Button section
              Padding(
                padding: const EdgeInsets.all(GlassTheme.spacingLg),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () => _handleStartButtonPressed(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: GlassTheme.primary,
                          foregroundColor: GlassTheme.bgPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(GlassTheme.radiusMd),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Başlayalım',
                          style: GlassTheme.headingSmall.copyWith(
                            color: GlassTheme.bgPrimary,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: GlassTheme.spacingSm),
                    Text(
                      'Senin hayatının en güzel yönetim sistemi',
                      textAlign: TextAlign.center,
                      style: GlassTheme.bodySmall.copyWith(
                        color: GlassTheme.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required String title,
    required IconData icon,
    required Color color,
  }) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(
        horizontal: GlassTheme.spacingMd,
        vertical: GlassTheme.spacingLg,
      ),
      elevation: ElevationLevel.medium,
      semanticLabel: title,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(GlassTheme.radiusMd),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: GlassTheme.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: GlassTheme.headingSmall.copyWith(
                    color: GlassTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _getFeatureDescription(title),
                  style: GlassTheme.bodySmall.copyWith(
                    color: GlassTheme.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios,
            color: GlassTheme.textSecondary,
            size: 16,
          ),
        ],
      ),
    );
  }

  String _getFeatureDescription(String feature) {
    switch (feature) {
      case 'Sağlık':
        return 'Sağlıklı yaşam takibi';
      case 'Finans':
        return 'Mali hedeflerine ulaş';
      case 'Eğitim':
        return 'Sürekli öğrenme';
      default:
        return '';
    }
  }

  void _handleStartButtonPressed(BuildContext context) {
    // Navigation logic will be handled by the router
    // For now, this is a placeholder for the actual navigation
    Navigator.of(context).pop();
  }
}

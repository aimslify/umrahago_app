import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class AgencyBannerCard extends StatelessWidget {
  final String agencyName;
  final String agencyCity;
  final String? agencyLogoUrl;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final bool compact;

  const AgencyBannerCard({
    super.key,
    required this.agencyName,
    required this.agencyCity,
    this.agencyLogoUrl,
    this.width,
    this.height,
    this.borderRadius,
    this.compact = false,
  });

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'AG';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Widget _buildImageWidget(
      String url, {
        required int version,
        required String keyPrefix,
        required Widget Function() fallback,
      }) {
    final cleanUrl = url.trim();
    if (cleanUrl.isEmpty || cleanUrl.startsWith('VERIFIED_PURGED')) {
      return fallback();
    }

    // Only treat bundled app images (assets/images/...) as local assets.
    // Backend-uploaded logos (e.g. assets/agent/logos/...) MUST load via Image.network.
    if (cleanUrl.startsWith('assets/images/')) {
      return Image.asset(
        cleanUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback(),
      );
    }

    final resolved = ApiService.getImageUrl(cleanUrl);
    if (resolved.startsWith('http://') || resolved.startsWith('https://')) {
      final bustedUrl = resolved.contains('?')
          ? '$resolved&v=$version'
          : '$resolved?v=$version';
      return Image.network(
        bustedUrl,
        key: ValueKey('${keyPrefix}_$bustedUrl'),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback(),
      );
    }

    return fallback();
  }

  Widget _fallbackBaseImage() {
    return Image.asset(
      'assets/images/makka.jpg',
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _fallbackGradient(),
    );
  }

  Widget _fallbackGradient() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF064E3B), Color(0xFF047857)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: ApiService.agencyLogoVersion,
      builder: (context, version, _) {
        final cleanName = agencyName.trim().isNotEmpty
            ? agencyName.trim()
            : 'Verified Partner';
        final cleanCity = agencyCity.trim();
        final rawLogo = (agencyLogoUrl ?? '').trim();
        final hasLogo =
            rawLogo.isNotEmpty && !rawLogo.startsWith('VERIFIED_PURGED');
        final radius = borderRadius ?? BorderRadius.zero;

        return ClipRRect(
          borderRadius: radius,
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. Base Layer: Ambient logo/banner color source (or real Kaaba asset image)
                if (hasLogo)
                  _buildImageWidget(
                    rawLogo,
                    version: version,
                    keyPrefix: 'bg',
                    fallback: _fallbackBaseImage,
                  )
                else
                  _fallbackBaseImage(),

                // 2. Glassmorphism Blur + Translucent Tint Layer (Wrapped in ClipRect for viewport paint safety)
                ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: compact ? 18 : 26,
                      sigmaY: compact ? 18 : 26,
                    ),
                    child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.30),
                          Colors.black.withValues(alpha: 0.55),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: radius,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                        width: 1.0,
                      ),
                    ),
                    padding: EdgeInsets.all(compact ? 4 : 10),
                    child: Column(
                      children: [
                        // 70% SPACE: Agent Logo
                        Expanded(
                          flex: 7,
                          child: Padding(
                            padding: EdgeInsets.only(bottom: compact ? 3 : 6),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final double size =
                                    constraints.biggest.shortestSide;
                                return Center(
                                  child: Container(
                                    width: size,
                                    height: size,
                                    decoration: BoxDecoration(
                                      color:
                                      Colors.white.withValues(alpha: 0.92),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.85),
                                        width: compact ? 1.5 : 2.2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.22),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: ClipOval(
                                      child: hasLogo
                                          ? _buildImageWidget(
                                        rawLogo,
                                        version: version,
                                        keyPrefix: 'fg',
                                        fallback: () => _initialsView(
                                            cleanName, size),
                                      )
                                          : _initialsView(cleanName, size),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        // 20% SPACE: Agency Name
                        Expanded(
                          flex: 2,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                cleanName,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: compact ? 11.5 : 17,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.2,
                                  shadows: const [
                                    Shadow(
                                      color: Colors.black45,
                                      blurRadius: 4,
                                      offset: Offset(0, 1),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        // 10% SPACE: Agency City
                        Expanded(
                          flex: 1,
                          child: Center(
                            child: cleanCity.isNotEmpty
                                ? FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment:
                                MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.location_on_rounded,
                                    size: compact ? 10 : 13,
                                    color: AppColors.royalGold,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    cleanCity,
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: AppColors.royalGold,
                                      fontSize: compact ? 9.5 : 12.5,
                                      fontWeight: FontWeight.w700,
                                      shadows: const [
                                        Shadow(
                                          color: Colors.black54,
                                          blurRadius: 4,
                                          offset: Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            )
                                : const SizedBox.shrink(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _initialsView(String name, double size) {
    return Container(
      color: const Color(0xFFECFDF5),
      alignment: Alignment.center,
      child: Text(
        _initials(name),
        style: TextStyle(
          color: const Color(0xFF064E3B),
          fontSize: (size * 0.36).clamp(10.0, 36.0),
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
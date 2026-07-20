import 'package:flutter/material.dart';

class StorefrontHeader extends StatelessWidget {
  final String tagline;
  final List<Widget> trailingActions;
  final bool showBackButton;

  const StorefrontHeader({
    super.key,
    required this.tagline,
    required this.trailingActions,
    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isMobile = MediaQuery.of(context).size.width < 500;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        isMobile ? 16 : 22,
        MediaQuery.of(context).padding.top + (isMobile ? 14 : 18),
        isMobile ? 4 : 10,
        isMobile ? 16 : 20,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colorScheme.primary, colorScheme.primary.withValues(alpha: 0.8)],
        ),
      ),
      child: Row(
        children: [
          if (showBackButton)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                tooltip: 'Retour a l\'accueil',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          Container(
            width: isMobile ? 42 : 48,
            height: isMobile ? 42 : 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.15),
            ),
            child: Icon(Icons.storefront_rounded, color: Colors.white, size: isMobile ? 22 : 26),
          ),
          SizedBox(width: isMobile ? 10 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BigShop',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isMobile ? 19 : 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  tagline,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: isMobile ? 11 : 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          ...trailingActions,
        ],
      ),
    );
  }
}

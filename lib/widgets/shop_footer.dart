import 'package:flutter/material.dart';
import '../screens/catalog_screen.dart';
import '../screens/my_orders_screen.dart';

class ShopFooter extends StatelessWidget {
  const ShopFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;
    final colorScheme = Theme.of(context).colorScheme;

    final brandColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorScheme.primary.withValues(alpha: 0.25),
              ),
              child: Icon(Icons.storefront_rounded, color: colorScheme.primary, size: 20),
            ),
            const SizedBox(width: 10),
            const Text(
              'BigShop',
              style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Vetements, chaussures et accessoires de qualite, livres pres de chez vous.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12, height: 1.4),
        ),
      ],
    );

    final navColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'NAVIGATION',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11, letterSpacing: 0.6),
        ),
        const SizedBox(height: 12),
        _FooterLink(
          label: 'Accueil',
          onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
        _FooterLink(
          label: 'Catalogue',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CatalogScreen()),
          ),
        ),
        _FooterLink(
          label: 'Mes commandes',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const MyOrdersScreen()),
          ),
        ),
      ],
    );

    final contactColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CONTACT',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11, letterSpacing: 0.6),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.phone_outlined, color: colorScheme.primary, size: 16),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                '+226 57 24 28 04\n+226 66 92 22 64',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
            ),
          ],
        ),
      ],
    );

    return Container(
      width: double.infinity,
      color: const Color(0xFF11151C),
      padding: EdgeInsets.fromLTRB(isMobile ? 20 : 40, 32, isMobile ? 20 : 40, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isMobile)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                brandColumn,
                const SizedBox(height: 24),
                navColumn,
                const SizedBox(height: 24),
                contactColumn,
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: brandColumn),
                Expanded(child: navColumn),
                Expanded(child: contactColumn),
              ],
            ),
          const SizedBox(height: 24),
          Divider(color: Colors.white.withValues(alpha: 0.1)),
          const SizedBox(height: 12),
          Text(
            '© 2026 BigShop — Tous droits reserves',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _FooterLink({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        child: Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
      ),
    );
  }
}

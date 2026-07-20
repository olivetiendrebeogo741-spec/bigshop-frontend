import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/cart_button.dart';
import '../widgets/featured_product_card.dart';
import '../widgets/info_card.dart';
import '../widgets/shop_footer.dart';
import '../widgets/storefront_header.dart';
import 'catalog_screen.dart';
import 'my_orders_screen.dart';
import 'product_detail_screen.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isMobile = MediaQuery.of(context).size.width < 500;
    final isNarrowForCards = MediaQuery.of(context).size.width < 700;

    return Scaffold(
      body: Column(
        children: [
          StorefrontHeader(
            tagline: 'Vetements, chaussures et accessoires',
            trailingActions: [
              IconButton(
                icon: const Icon(Icons.receipt_long_outlined, color: Colors.white),
                tooltip: 'Mes commandes',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MyOrdersScreen()),
                ),
              ),
              const CartButton(),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(isMobile ? 20 : 32, isMobile ? 24 : 32, isMobile ? 20 : 32, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bienvenue chez BigShop',
                          style: TextStyle(
                            fontSize: isMobile ? 24 : 32,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Le shopping simple, rapide et sans inscription.',
                          style: TextStyle(fontSize: isMobile ? 14 : 16, color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(isMobile ? 20 : 32, 20, isMobile ? 20 : 32, 8),
                    child: isNarrowForCards
                        ? const Column(
                            children: [
                              InfoCard(
                                icon: Icons.groups_outlined,
                                title: 'Qui sommes-nous',
                                text: 'BigShop est une boutique en ligne dediee aux vetements, '
                                    'chaussures et accessoires. Nous selectionnons chaque article '
                                    'avec soin pour vous offrir qualite et style a prix juste.',
                                color: Color(0xFF1652C7),
                              ),
                              SizedBox(height: 14),
                              InfoCard(
                                icon: Icons.flag_outlined,
                                title: 'Notre mission',
                                text: 'Vous offrir une experience d\'achat simple et rapide, sans '
                                    'inscription : vous choisissez, vous commandez, nous vous '
                                    'contactons pour finaliser la livraison.',
                                color: Color(0xFFEA6A1F),
                              ),
                            ],
                          )
                        : const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: InfoCard(
                                  icon: Icons.groups_outlined,
                                  title: 'Qui sommes-nous',
                                  text: 'BigShop est une boutique en ligne dediee aux vetements, '
                                      'chaussures et accessoires. Nous selectionnons chaque article '
                                      'avec soin pour vous offrir qualite et style a prix juste.',
                                  color: Color(0xFF1652C7),
                                ),
                              ),
                              SizedBox(width: 14),
                              Expanded(
                                child: InfoCard(
                                  icon: Icons.flag_outlined,
                                  title: 'Notre mission',
                                  text: 'Vous offrir une experience d\'achat simple et rapide, sans '
                                      'inscription : vous choisissez, vous commandez, nous vous '
                                      'contactons pour finaliser la livraison.',
                                  color: Color(0xFFEA6A1F),
                                ),
                              ),
                            ],
                          ),
                  ),
                  Consumer<ProductProvider>(
                    builder: (context, productProvider, _) {
                      if (productProvider.isLoading) {
                        return const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      if (productProvider.products.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      final featured = [...productProvider.products]
                        ..sort((a, b) => b.rating.compareTo(a.rating));
                      final topProducts = featured.take(4).toList();

                      final catalogButton = ElevatedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const CatalogScreen()),
                        ),
                        icon: const Icon(Icons.arrow_forward, size: 18),
                        label: const Text('Voir tout le catalogue'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.secondary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      );

                      return Padding(
                        padding: EdgeInsets.fromLTRB(isMobile ? 20 : 32, 20, isMobile ? 20 : 32, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(width: 22, height: 3, color: colorScheme.secondary),
                                          const SizedBox(width: 5),
                                          Container(width: 10, height: 3, color: colorScheme.primary),
                                          const SizedBox(width: 8),
                                          Text(
                                            'CATALOGUE',
                                            style: TextStyle(
                                              color: colorScheme.secondary,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      RichText(
                                        text: TextSpan(
                                          children: [
                                            TextSpan(
                                              text: 'Nos ',
                                              style: TextStyle(
                                                color: Colors.black87,
                                                fontSize: isMobile ? 22 : 28,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            TextSpan(
                                              text: 'produits',
                                              style: TextStyle(
                                                color: colorScheme.secondary,
                                                fontSize: isMobile ? 22 : 28,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (!isMobile) catalogButton,
                              ],
                            ),
                            if (isMobile) ...[
                              const SizedBox(height: 16),
                              SizedBox(width: double.infinity, child: catalogButton),
                            ],
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  const spacing = 16.0;
                                  final itemWidth = isMobile
                                      ? (constraints.maxWidth - spacing) / 2
                                      : 220.0;

                                  return Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: spacing,
                                    runSpacing: spacing,
                                    children: topProducts.map((product) {
                                      return SizedBox(
                                        width: itemWidth,
                                        child: FeaturedProductCard(
                                          product: product,
                                          onView: () => Navigator.of(context).push(
                                            MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)),
                                          ),
                                          onAdd: () {
                                            context.read<CartProvider>().addProduct(product);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('${product.name} ajoute au panier')),
                                            );
                                          },
                                        ),
                                      );
                                    }).toList(),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const ShopFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

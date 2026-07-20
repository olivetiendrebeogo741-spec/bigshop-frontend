import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import 'admin_orders_screen.dart';
import 'admin_overview_screen.dart';
import 'admin_products_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  final _apiService = ApiService();
  late final TabController _tabController;
  int _pendingCount = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadPendingCount();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPendingCount() async {
    final token = context.read<AuthProvider>().token!;
    try {
      final stats = await _apiService.fetchOrderStats(token);
      if (mounted) setState(() => _pendingCount = stats.pending);
    } catch (_) {
      // Le badge de notification est un a-cote ; on ignore les echecs silencieusement.
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final username = context.watch<AuthProvider>().username ?? 'Administrateur';

    return Scaffold(
      body: Column(
        children: [
          _DashboardHeader(
            colorScheme: colorScheme,
            username: username,
            pendingCount: _pendingCount,
            onNotificationTap: () => _tabController.animateTo(2),
            onRefreshNotification: _loadPendingCount,
            onLogout: () {
              context.read<AuthProvider>().logout();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
          Material(
            color: Colors.white,
            elevation: 1,
            child: TabBar(
              controller: _tabController,
              isScrollable: MediaQuery.of(context).size.width < 500,
              labelColor: colorScheme.primary,
              unselectedLabelColor: Colors.grey,
              indicatorColor: colorScheme.secondary,
              indicatorWeight: 3,
              tabs: const [
                Tab(text: 'Vue d\'ensemble', icon: Icon(Icons.dashboard_outlined)),
                Tab(text: 'Articles', icon: Icon(Icons.inventory_2_outlined)),
                Tab(text: 'Commandes', icon: Icon(Icons.receipt_long_outlined)),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: const [
                AdminOverviewScreen(),
                AdminProductsScreen(),
                AdminOrdersScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  final ColorScheme colorScheme;
  final String username;
  final int pendingCount;
  final VoidCallback onNotificationTap;
  final VoidCallback onRefreshNotification;
  final VoidCallback onLogout;

  const _DashboardHeader({
    required this.colorScheme,
    required this.username,
    required this.pendingCount,
    required this.onNotificationTap,
    required this.onRefreshNotification,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 500;
    final logoSize = isMobile ? 42.0 : 52.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        isMobile ? 14 : 20,
        MediaQuery.of(context).padding.top + (isMobile ? 12 : 16),
        isMobile ? 6 : 12,
        isMobile ? 14 : 20,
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
          Container(
            width: logoSize,
            height: logoSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.15),
            ),
            child: Icon(Icons.storefront_rounded, color: Colors.white, size: isMobile ? 22 : 28),
          ),
          SizedBox(width: isMobile ? 8 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BigShop',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isMobile ? 17 : 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Connecte en tant que $username',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: isMobile ? 11 : 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                tooltip: 'Commandes en attente',
                onPressed: () {
                  onNotificationTap();
                  onRefreshNotification();
                },
              ),
              if (pendingCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    decoration: BoxDecoration(color: colorScheme.secondary, shape: BoxShape.circle),
                    child: Text(
                      '$pendingCount',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: 'Deconnexion',
            onPressed: onLogout,
          ),
        ],
      ),
    );
  }
}

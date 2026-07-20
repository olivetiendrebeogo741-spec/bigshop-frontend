import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order_stats.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../utils/formatters.dart';
import '../../utils/styles.dart';
import '../../widgets/info_card.dart';
import '../../widgets/stat_card.dart';

class AdminOverviewScreen extends StatefulWidget {
  const AdminOverviewScreen({super.key});

  @override
  State<AdminOverviewScreen> createState() => _AdminOverviewScreenState();
}

class _OverviewData {
  final int totalProducts;
  final OrderStats orderStats;

  _OverviewData({required this.totalProducts, required this.orderStats});
}

class _AdminOverviewScreenState extends State<AdminOverviewScreen> {
  final _apiService = ApiService();
  late Future<_OverviewData> _dataFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final token = context.read<AuthProvider>().token!;
    _dataFuture = Future.wait([
      _apiService.fetchAllProductsAdmin(token),
      _apiService.fetchOrderStats(token),
    ]).then((results) => _OverviewData(
          totalProducts: (results[0] as List).length,
          orderStats: results[1] as OrderStats,
        ));
  }

  Future<void> _refresh() async {
    setState(_loadData);
    await _dataFuture;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_OverviewData>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Erreur: ${snapshot.error}'));
        }

        final data = snapshot.data!;
        final stats = data.orderStats;
        final isMobile = MediaQuery.of(context).size.width < 640;

        final cards = [
          StatCard(
            icon: Icons.inventory_2_outlined,
            gradientColors: const [Color(0xFF2E7BF6), Color(0xFF1652C7)],
            label: 'Articles',
            value: '${data.totalProducts}',
            subtitle: 'produit(s) enregistre(s)',
          ),
          StatCard(
            icon: Icons.receipt_long_outlined,
            gradientColors: const [Color(0xFFFF9A44), Color(0xFFEA6A1F)],
            label: 'Commandes',
            value: '${stats.totalOrders}',
            subtitle: '${stats.pending} en attente',
          ),
          StatCard(
            icon: Icons.payments_outlined,
            gradientColors: const [Color(0xFF2ECC71), Color(0xFF1E9E5A)],
            label: 'Chiffre d\'affaires',
            value: formatAmount(stats.totalRevenue),
            subtitle: 'FCFA au total',
          ),
        ];

        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (isMobile)
                Column(
                  children: [
                    for (final card in cards) ...[
                      SizedBox(width: double.infinity, child: card),
                      const SizedBox(height: 12),
                    ],
                  ],
                )
              else
                Row(
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(width: 14),
                      Expanded(child: cards[i]),
                    ],
                  ],
                ),
              const SizedBox(height: 24),
              const InfoCard(
                icon: Icons.dashboard_customize_outlined,
                title: 'Bienvenue sur votre tableau de bord',
                text: 'Retrouvez ici un apercu rapide de votre activite : le nombre '
                    'd\'articles en ligne, les commandes recues et votre chiffre '
                    'd\'affaires. Utilisez les onglets ci-dessus pour gerer votre '
                    'catalogue et suivre chaque commande en detail.',
                color: Color(0xFF1652C7),
              ),
              const SizedBox(height: 14),
              const InfoCard(
                icon: Icons.lightbulb_outline,
                title: 'Astuce',
                text: 'Des photos nettes et bien eclairees pour vos articles '
                    'donnent davantage confiance aux clients et augmentent vos chances '
                    'de vente.',
                color: Color(0xFFEA6A1F),
              ),
              const SizedBox(height: 28),
              _WeeklyBarChart(daily: stats.daily),
            ],
          ),
        );
      },
    );
  }
}

class _WeeklyBarChart extends StatelessWidget {
  final List<DailyOrderStat> daily;

  const _WeeklyBarChart({required this.daily});

  @override
  Widget build(BuildContext context) {
    final maxRevenue = daily.isEmpty ? 0.0 : daily.map((d) => d.revenue).reduce((a, b) => a > b ? a : b);
    final totalRevenue = daily.fold<double>(0, (sum, d) => sum + d.revenue);
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ventes recentes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    SizedBox(height: 2),
                    Text(
                      '7 derniers jours · montants encaisses',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'TOTAL PERIODE',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.primary.withValues(alpha: 0.8),
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatAmount(totalRevenue)} FCFA',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: colorScheme.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: (maxRevenue * 1.3).ceilToDouble().clamp(1, double.infinity),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final stat = daily[group.x.toInt()];
                      return BarTooltipItem(
                        '${formatAmount(stat.revenue)} FCFA\n',
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        children: [
                          TextSpan(
                            text: '${stat.count} commande(s)',
                            style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.normal),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.shade200, strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) => Text(
                        formatAmount(value),
                        style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= daily.length) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            formatDayLabel(daily[index].day),
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(daily.length, (i) {
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: daily[i].revenue,
                        width: 22,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [colorScheme.primary, colorScheme.primary.withValues(alpha: 0.55)],
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

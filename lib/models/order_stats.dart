class DailyOrderStat {
  final String day;
  final int count;
  final double revenue;

  DailyOrderStat({required this.day, required this.count, required this.revenue});

  factory DailyOrderStat.fromJson(Map<String, dynamic> json) {
    return DailyOrderStat(
      day: json['day'] as String,
      count: (json['count'] as num).toInt(),
      revenue: (json['revenue'] as num).toDouble(),
    );
  }
}

class OrderStats {
  final int totalOrders;
  final double totalRevenue;
  final int totalItemsSold;
  final int pending;
  final int confirmed;
  final int delivered;
  final List<DailyOrderStat> daily;

  OrderStats({
    required this.totalOrders,
    required this.totalRevenue,
    required this.totalItemsSold,
    required this.pending,
    required this.confirmed,
    required this.delivered,
    required this.daily,
  });

  factory OrderStats.fromJson(Map<String, dynamic> json) {
    final statusCounts = (json['statusCounts'] as Map<String, dynamic>?) ?? {};
    return OrderStats(
      totalOrders: (json['totalOrders'] as num).toInt(),
      totalRevenue: (json['totalRevenue'] as num).toDouble(),
      totalItemsSold: (json['totalItemsSold'] as num).toInt(),
      pending: (statusCounts['pending'] as num?)?.toInt() ?? 0,
      confirmed: (statusCounts['confirmed'] as num?)?.toInt() ?? 0,
      delivered: (statusCounts['delivered'] as num?)?.toInt() ?? 0,
      daily: (json['daily'] as List<dynamic>)
          .map((entry) => DailyOrderStat.fromJson(entry as Map<String, dynamic>))
          .toList(),
    );
  }
}

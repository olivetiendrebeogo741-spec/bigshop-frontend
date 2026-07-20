import 'package:shared_preferences/shared_preferences.dart';

class OrderHistoryService {
  static const _key = 'my_order_ids';

  Future<List<String>> getOrderIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  Future<void> addOrderId(String orderId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_key) ?? [];
    if (!ids.contains(orderId)) {
      ids.insert(0, orderId);
      await prefs.setStringList(_key, ids);
    }
  }
}

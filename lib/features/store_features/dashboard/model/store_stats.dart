class StoreStats {
  final double totalSales;
  final int totalOrders;
  final int totalProducts;
  final int pendingOrders;
  final int completedOrders;
  final int processingOrders;
  final int publishedProducts;
  final int draftProducts;
  final List<double> weeklySales;

  StoreStats({
    required this.totalSales,
    required this.totalOrders,
    required this.totalProducts,
    required this.pendingOrders,
    required this.completedOrders,
    required this.processingOrders,
    required this.publishedProducts,
    required this.draftProducts,
    required this.weeklySales,
  });
}

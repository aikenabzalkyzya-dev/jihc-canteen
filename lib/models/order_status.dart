enum OrderStatus {
  placed,
  preparing,
  ready,
  completed;

  String get value => name;

  static OrderStatus fromRaw(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'placed':
        return OrderStatus.placed;
      case 'ready':
        return OrderStatus.ready;
      case 'completed':
        return OrderStatus.completed;
      case 'preparing':
      default:
        return OrderStatus.preparing;
    }
  }
}

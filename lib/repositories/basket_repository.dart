import 'package:southsea_cinema/models/ticket_item.dart';

class BasketRepository {
  BasketRepository._internal();

  static final instance = BasketRepository._internal();

  final List<TicketItem> _items = [];

  List<TicketItem> getItems() => List.unmodifiable(_items);

  void addItem(TicketItem item) => _items.add(item);

  void removeItem(int index) {
    if (index >= 0 && index < _items.length) {
      _items.removeAt(index);
    }
  }

  void clear() => _items.clear();

  double get total {
    double sum = 0;
    for (final item in _items) {
      sum += item.lineTotal;
    }
    return sum;
  }
}

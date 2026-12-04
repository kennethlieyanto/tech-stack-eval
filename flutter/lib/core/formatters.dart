import 'package:intl/intl.dart';

final NumberFormat _currency =
    NumberFormat.currency(locale: 'en_US', symbol: r'$', decimalDigits: 2);
final DateFormat _orderDate = DateFormat('dd MMM yyyy · HH:mm');
final DateFormat _shortTime = DateFormat('dd MMM, HH:mm');

String money(num value) => _currency.format(value);

String rating(double value) => value.toStringAsFixed(1);

String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) {
    return 'FH';
  }
  if (parts.length == 1) {
    final value = parts.first;
    return value.substring(0, value.length >= 2 ? 2 : 1).toUpperCase();
  }
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

String deliveryEstimate(int id) {
  final start = 18 + (id % 4) * 5;
  return '$start–${start + 10} min';
}

String distance(int id) => '${(0.6 + (id % 5) * 0.4).toStringAsFixed(1)} km';

String relativeTime(DateTime value) {
  final local = value.toLocal();
  final elapsed = DateTime.now().difference(local);
  if (elapsed.inMinutes < 1) {
    return 'Just now';
  }
  if (elapsed.inHours < 1) {
    return '${elapsed.inMinutes} min ago';
  }
  if (elapsed.inDays < 1) {
    return '${elapsed.inHours} hr ago';
  }
  return _shortTime.format(local);
}

String orderDate(DateTime value) => _orderDate.format(value.toLocal());

String statusLabel(String status) => switch (status) {
      'Pending' => 'Waiting for restaurant',
      'Preparing' => 'Being prepared',
      'Ready' => 'Ready to serve',
      'Completed' => 'Completed',
      'Cancelled' => 'Cancelled',
      _ => status,
    };

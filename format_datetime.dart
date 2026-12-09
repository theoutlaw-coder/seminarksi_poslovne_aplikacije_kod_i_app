String formatDateTime(DateTime dt) {
  String dvaZnamenke(int n) => n.toString().padLeft(2, '0');
  return '${dvaZnamenke(dt.day)}.${dvaZnamenke(dt.month)}.${dt.year}. '
      '${dvaZnamenke(dt.hour)}:${dvaZnamenke(dt.minute)}';
}
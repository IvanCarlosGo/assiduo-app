/// Formatação de datas em português, sem dependências externas.
abstract final class DateFormatter {
  static const _weekdaysLong = [
    'Segunda',
    'Terça',
    'Quarta',
    'Quinta',
    'Sexta',
    'Sábado',
    'Domingo',
  ];
  static const _weekdaysShort = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
  static const _monthsShort = [
    'jan', 'fev', 'mar', 'abr', 'mai', 'jun', //
    'jul', 'ago', 'set', 'out', 'nov', 'dez',
  ];

  static String _two(int v) => v.toString().padLeft(2, '0');

  static String weekdayLong(DateTime d) => _weekdaysLong[d.weekday - 1];
  static String weekdayShort(DateTime d) => _weekdaysShort[d.weekday - 1];
  static String monthShort(DateTime d) => _monthsShort[d.month - 1];

  /// "Quinta, 24 set"
  static String weekdayDayMonth(DateTime d) =>
      '${weekdayLong(d)}, ${d.day} ${monthShort(d)}';

  /// "09:10"
  static String time(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

  /// "09:10" a partir de minutos desde a meia-noite.
  static String minutes(int m) => '${_two(m ~/ 60)}:${_two(m % 60)}';

  /// "24/09"
  static String dayMonth(DateTime d) => '${_two(d.day)}/${_two(d.month)}';

  /// "20260924" — chave estável para um dia.
  static String key(DateTime d) => '${d.year}${_two(d.month)}${_two(d.day)}';

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

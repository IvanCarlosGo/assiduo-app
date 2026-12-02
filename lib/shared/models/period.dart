/// Um tempo letivo (ou intervalo) do horário diário.
class Period {
  const Period({
    required this.index,
    required this.start,
    required this.end,
  }) : isBreak = false;

  const Period.interval({required this.start, required this.end})
      : index = 0,
        isBreak = true;

  /// Número do tempo (1, 2, 3...). 0 para intervalos.
  final int index;

  /// Minutos desde a meia-noite.
  final int start;
  final int end;
  final bool isBreak;

  String get label => isBreak ? 'Intervalo' : '$index.º tempo';

  int get durationMinutes => end - start;

  DateTime startOn(DateTime day) =>
      DateTime(day.year, day.month, day.day).add(Duration(minutes: start));

  DateTime endOn(DateTime day) =>
      DateTime(day.year, day.month, day.day).add(Duration(minutes: end));
}

enum PeriodState { past, current, upcoming }

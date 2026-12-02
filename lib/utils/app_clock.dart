import 'dart:async';

import 'package:get/get.dart';

/// Relógio da aplicação.
///
/// Em modo demonstração devolve uma hora fixa (Quinta, 24 set · 09:10) para
/// que os ecrãs correspondam ao design. Com o servidor usa a hora real
/// ([useSystemTime]) e "bate" a cada 20 segundos: como [now] lê um valor
/// reativo, qualquer `Obx` que mostre a hora (tempo atual, minutos que
/// faltam...) atualiza-se sozinho.
///
/// A hora real é sempre a de Cabo Verde (CVT, UTC−1, sem hora de verão),
/// independentemente do fuso horário configurado no dispositivo.
abstract final class AppClock {
  /// Diferença de Cabo Verde para UTC (UTC−1 todo o ano).
  static const caboVerdeOffset = Duration(hours: -1);

  static DateTime Function() _now = () => DateTime(2026, 9, 24, 9, 10);
  static final _tique = 0.obs;
  static Timer? _timer;

  static DateTime now() {
    _tique.value; // dependência reativa
    return _now();
  }

  static void useSystemTime() {
    _now = caboVerdeNow;
    _timer ??= Timer.periodic(
      const Duration(seconds: 20),
      (_) => _tique.value++,
    );
  }

  static void setFixed(DateTime value) => _now = () => value;

  /// Hora atual em Cabo Verde, como `DateTime` "de parede": os campos
  /// `hour`, `day`, `weekday`... já são os de Cabo Verde, seja qual for o
  /// fuso do dispositivo.
  static DateTime caboVerdeNow() {
    final t = DateTime.now().toUtc().add(caboVerdeOffset);
    return DateTime(t.year, t.month, t.day, t.hour, t.minute, t.second,
        t.millisecond, t.microsecond);
  }
}

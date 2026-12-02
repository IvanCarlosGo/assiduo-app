import 'dart:async';

import 'package:get/get.dart';

/// Relógio da aplicação.
///
/// Em modo demonstração devolve uma hora fixa (Quinta, 24 set · 09:10) para
/// que os ecrãs correspondam ao design. Com o servidor usa a hora real
/// ([useSystemTime]) e "bate" a cada 20 segundos: como [now] lê um valor
/// reativo, qualquer `Obx` que mostre a hora (tempo atual, minutos que
/// faltam...) atualiza-se sozinho.
abstract final class AppClock {
  static DateTime Function() _now = () => DateTime(2026, 9, 24, 9, 10);
  static final _tique = 0.obs;
  static Timer? _timer;

  static DateTime now() {
    _tique.value; // dependência reativa
    return _now();
  }

  static void useSystemTime() {
    _now = DateTime.now;
    _timer ??= Timer.periodic(
      const Duration(seconds: 20),
      (_) => _tique.value++,
    );
  }

  static void setFixed(DateTime value) => _now = () => value;
}

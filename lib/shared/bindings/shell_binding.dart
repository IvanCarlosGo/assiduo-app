import 'package:get/get.dart';

import '../../modules/horario/controllers/horario_controller.dart';
import '../../modules/inicio/controllers/inicio_controller.dart';
import '../../modules/perfil/controllers/perfil_controller.dart';
import '../../modules/professores/controllers/aulas_decorrer_controller.dart';

/// Regista os controllers dos separadores principais.
///
/// Cada separador é uma rota GetX própria (bom para URLs na web). Os
/// controllers são permanentes para que o estado (dia selecionado,
/// filtros, ...) se mantenha ao trocar de separador.
class ShellBinding extends Bindings {
  @override
  void dependencies() {
    _putOnce(InicioController.new);
    _putOnce(AulasDecorrerController.new);
    _putOnce(HorarioController.new);
    _putOnce(PerfilController.new);
  }

  static void _putOnce<T extends GetxController>(T Function() create) {
    if (!Get.isRegistered<T>()) Get.put<T>(create(), permanent: true);
  }
}

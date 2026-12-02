import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../shared/controllers/attendance_controller.dart';
import '../shared/data/school_repository.dart';
import '../shared/services/api_client.dart';
import '../shared/services/auth_service.dart';

/// Dependências globais, disponíveis durante toda a vida da app.
///
/// Com servidor, [preparar] (chamado no `main`) regista-as antes de a app
/// arrancar, com o armazenamento local e a sessão guardada já lidos. Em modo
/// demonstração (e nos testes) regista-as [dependencies], sem rede.
class InitialBinding extends Bindings {
  static Future<void> preparar() async {
    if (ApiConfig.demo) return;
    final prefs = await SharedPreferences.getInstance();
    final api = ApiClient();
    final repo = SchoolRepository.api(api);
    Get.put<ApiClient>(api, permanent: true);
    Get.put<SchoolRepository>(repo, permanent: true);
    Get.put<AuthService>(AuthService(api: api, prefs: prefs), permanent: true);
    Get.put<AttendanceController>(
      AttendanceController(repo, api: api, prefs: prefs),
      permanent: true,
    );
    await AuthService.to.restaurarSessao();
  }

  @override
  void dependencies() {
    if (Get.isRegistered<AuthService>()) return; // já preparado no main
    final repo = SchoolRepository.demo();
    Get.put<SchoolRepository>(repo, permanent: true);
    Get.put<AuthService>(AuthService(), permanent: true);
    Get.put<AttendanceController>(AttendanceController(repo), permanent: true);
  }
}

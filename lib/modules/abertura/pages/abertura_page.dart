import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../config/marca.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/services/auth_service.dart';
import '../../../shared/widgets/marca.dart';

/// Ecrã de abertura da marca Assídua.
///
/// Continua o ecrã de abertura nativo (Android/iOS): o mesmo símbolo, do
/// mesmo tamanho e no mesmo sítio, sobre Azul Atlântico. O símbolo sobe um
/// pouco, aparecem o nome e o slogan e a app segue para o início (com sessão)
/// ou para o login. As imagens nativas são geradas por
/// `gestao-escolar/tools/marca/gerar-icones.js`.
class AberturaPage extends StatefulWidget {
  const AberturaPage({super.key});

  /// Duração total da animação.
  static const duracao = Duration(milliseconds: 1500);

  @override
  State<AberturaPage> createState() => _AberturaPageState();
}

class _AberturaPageState extends State<AberturaPage>
    with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(
    vsync: this,
    duration: AberturaPage.duracao,
  );

  late final _subida = CurvedAnimation(
    parent: _anim,
    curve: const Interval(0.1, 0.5, curve: Curves.easeOutCubic),
  );
  late final _nome = CurvedAnimation(
    parent: _anim,
    curve: const Interval(0.3, 0.65, curve: Curves.easeOut),
  );
  late final _slogan = CurvedAnimation(
    parent: _anim,
    curve: const Interval(0.45, 0.8, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    _anim.forward().whenCompleteOrCancel(_seguir);
  }

  void _seguir() {
    if (!mounted) return;
    Get.offAllNamed(
      AuthService.to.isLoggedIn ? AppRoutes.inicio : AppRoutes.login,
    );
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Marca.azul,
        body: AnimatedBuilder(
          animation: _anim,
          // Ocupa o ecrã todo: sem isto o Stack encolhe à altura do símbolo e
          // fica no topo (o body do Scaffold tem altura livre), em vez de ficar
          // centrado como no ecrã de abertura nativo.
          builder: (context, _) => SizedBox.expand(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 144 lógicos, como as imagens nativas: o símbolo não "salta"
                Transform.translate(
                  offset: Offset(0, -56 * _subida.value),
                  child: const SimboloMarca(size: 144),
                ),
                Transform.translate(
                  offset: Offset(0, 40 + 12 * (1 - _nome.value)),
                  child: Opacity(
                    opacity: _nome.value,
                    child: const NomeMarca(fontSize: 38, color: Colors.white),
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, 84 + 10 * (1 - _slogan.value)),
                  child: Opacity(
                    opacity: _slogan.value,
                    child: Text(
                      Marca.slogan,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

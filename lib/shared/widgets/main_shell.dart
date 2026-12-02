import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../controllers/attendance_controller.dart';
import '../data/school_repository.dart';
import '../services/auth_service.dart';
import 'page_layout.dart';
import 'marca.dart';
import '../../modules/horario/pages/horario_page.dart';
import '../../modules/inicio/pages/inicio_page.dart';
import '../../modules/perfil/pages/perfil_page.dart';
import '../../modules/professores/pages/aulas_decorrer_page.dart';
import '../../routes/app_routes.dart';
import '../../utils/responsive.dart';

class _NavItem {
  const _NavItem(this.icon, this.label);
  final IconData icon;
  final String label;
}

const _items = [
  _NavItem(Icons.home_outlined, 'Início'),
  _NavItem(Icons.people_outline_rounded, 'Professores'),
  _NavItem(Icons.schedule_rounded, 'Horário'),
  _NavItem(Icons.person_outline_rounded, 'Perfil'),
];

/// Estrutura principal: barra inferior em telemóveis e navegação lateral
/// em tablets / web. Cada separador é uma rota GetX ([AppRoutes.tabs]).
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.index});

  final int index;

  // O perfil não depende dos dados da escola (permite sempre terminar sessão)
  Widget get _page => switch (index) {
        0 => const _ComDados(child: InicioPage()),
        1 => const _ComDados(child: AulasDecorrerPage()),
        2 => const _ComDados(child: HorarioPage()),
        _ => const PerfilPage(),
      };

  void _onSelect(int i) {
    if (i != index) Get.offNamed(AppRoutes.tabs[i]);
  }

  @override
  Widget build(BuildContext context) {
    if (context.isMobile) {
      return Scaffold(
        body: _page,
        bottomNavigationBar: _BottomBar(currentIndex: index, onSelect: _onSelect),
      );
    }

    final extended = context.isDesktop;
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: extended,
            minExtendedWidth: 240,
            selectedIndex: index,
            onDestinationSelected: _onSelect,
            labelType: extended
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: _Brand(extended: extended),
            ),
            destinations: [
              for (final item in _items)
                NavigationRailDestination(
                  icon: Icon(item.icon),
                  label: Text(item.label),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: _page),
        ],
      ),
    );
  }
}

/// Mostra a página só quando o horário e as faltas da escola estão
/// carregados; até lá, um indicador ou o erro com "Tentar novamente".
/// Puxar a página para baixo volta a ler os dados do servidor.
class _ComDados extends StatefulWidget {
  const _ComDados({required this.child});

  final Widget child;

  @override
  State<_ComDados> createState() => _ComDadosState();
}

class _ComDadosState extends State<_ComDados> {
  final _repo = Get.find<SchoolRepository>();

  @override
  void initState() {
    super.initState();
    if (_repo.estado.value == EstadoDados.porCarregar) {
      AttendanceController.to.carregarDados();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      switch (_repo.estado.value) {
        case EstadoDados.pronto:
          if (_repo.isDemo) return widget.child;
          return RefreshIndicator(
            onRefresh: AttendanceController.to.atualizar,
            child: widget.child,
          );
        case EstadoDados.erro:
          return Scaffold(
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    EmptyState(
                      icon: Icons.cloud_off_rounded,
                      title: 'Não foi possível carregar os dados da escola',
                      message: _repo.erro.value,
                    ),
                    FilledButton.icon(
                      onPressed: AttendanceController.to.carregarDados,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            ),
          );
        case EstadoDados.porCarregar:
        case EstadoDados.aCarregar:
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
      }
    });
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.extended});

  final bool extended;

  @override
  Widget build(BuildContext context) {
    // Depois do login a identidade em destaque é a da escola
    final escola = AuthService.to.user.value?.escola;
    if (escola == null) return const SimboloMarca();
    if (!extended) return LogoEscola(escola: escola, size: 56);
    return SizedBox(
      width: 208,
      child: CabecalhoEscola(escola: escola, logoSize: 60),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.currentIndex, required this.onSelect});

  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: _BottomBarItem(
                    item: _items[i],
                    selected: i == currentIndex,
                    onTap: () => onSelect(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomBarItem extends StatelessWidget {
  const _BottomBarItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      child: Semantics(
        selected: selected,
        button: true,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icon, color: color, size: 28),
            const SizedBox(height: 4),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

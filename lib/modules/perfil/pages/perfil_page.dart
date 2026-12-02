import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../config/app_colors.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/initials_avatar.dart';
import '../../../shared/widgets/marca.dart';
import '../../../shared/widgets/page_layout.dart';
import '../controllers/perfil_controller.dart';

class PerfilPage extends GetView<PerfilController> {
  const PerfilPage({super.key});

  Future<void> _confirmLogout() async {
    final confirm = await Get.dialog<bool>(
      Builder(
        builder: (ctx) => AlertDialog(
          title: const Text('Terminar sessão?'),
          content:
              const Text('Terá de voltar a introduzir as suas credenciais.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              child: const Text('Terminar sessão'),
            ),
          ],
        ),
      ),
    );
    if (confirm == true) controller.logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = controller.user;

    return Scaffold(
      body: PageListView(
        maxWidth: 640,
        children: [
          const PageHeader(title: 'Perfil'),
          const SizedBox(height: 24),
          AppCard(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                InitialsAvatar(initials: user?.initials ?? 'MA', size: 88),
                const SizedBox(height: 16),
                Text(
                  user?.name ?? 'Maria Andrade',
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.role ?? 'Coordenação pedagógica',
                  style: const TextStyle(
                      fontSize: 16, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Column(
              children: [
                _InfoTile(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email',
                  value: user?.email ?? '—',
                ),
                if (user?.phone != null) ...[
                  const Divider(indent: 16, endIndent: 16),
                  _InfoTile(
                    icon: Icons.phone_outlined,
                    label: 'Telefone',
                    value: user!.phone!,
                  ),
                ],
                const Divider(indent: 16, endIndent: 16),
                if (user != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: CabecalhoEscola(escola: user.escola),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Column(
              children: [
                Obx(
                  () => SwitchListTile(
                    value: controller.notifications.value,
                    onChanged: controller.setNotifications,
                    secondary: const Icon(Icons.notifications_none_rounded),
                    title: const Text('Notificações',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle:
                        const Text('Alertas de presenças por confirmar'),
                  ),
                ),
                const Divider(indent: 16, endIndent: 16),
                ListTile(
                  leading:
                      const Icon(Icons.logout_rounded, color: AppColors.danger),
                  title: const Text(
                    'Terminar sessão',
                    style: TextStyle(
                        color: AppColors.danger, fontWeight: FontWeight.w600),
                  ),
                  onTap: _confirmLogout,
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Center(child: AssinaturaMarca()),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
      subtitle: Text(
        value,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

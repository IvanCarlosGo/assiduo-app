import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../controllers/attendance_controller.dart';
import '../data/school_repository.dart';
import '../models/attendance_status.dart';
import '../models/lesson.dart';
import 'app_snackbar.dart';

/// Ações reutilizáveis para confirmar presença / marcar falta.
///
/// Alteram o [AttendanceController] (GetX); as páginas com `Obx`
/// atualizam-se sozinhas. As faltas gravam-se no servidor: se falhar, o
/// registo anterior é reposto e aparece a mensagem de erro.
///
/// Nas folhas usa-se `Navigator.pop(ctx)` e não `Get.back()`: no GetX 4,
/// `Get.back()` fecha primeiro uma snackbar aberta em vez da folha.
abstract final class AttendanceActions {
  static AttendanceController get _ctrl => AttendanceController.to;

  static Future<void> markPresent(Lesson lesson) async {
    final previous = _ctrl.snapshot(lesson);
    final erro = await _ctrl.markPresent(lesson);
    _resultado(erro, 'Presença confirmada · ${lesson.teacher.name}', lesson, previous);
  }

  static Future<void> markAbsent(BuildContext context, Lesson lesson) async {
    final reason = await _pickReason(context, lesson);
    if (reason == null) return;
    final previous = _ctrl.snapshot(lesson);
    final erro = await _ctrl.markAbsent(lesson, reason);
    _resultado(erro, 'Falta registada · ${lesson.teacher.name}', lesson, previous);
  }

  static Future<void> reset(Lesson lesson) async {
    final previous = _ctrl.snapshot(lesson);
    final erro = await _ctrl.clear(lesson);
    _resultado(erro, 'Registo reposto · ${lesson.teacher.name}', lesson, previous);
  }

  static void _resultado(String? erro, String sucesso, Lesson lesson,
      AttendanceSnapshot previous) {
    if (erro != null) {
      AppSnackbar.show('Não foi possível guardar: $erro');
    } else {
      _showUndo(sucesso, lesson, previous);
    }
  }

  /// Folha com todas as ações disponíveis para uma aula.
  static Future<void> showActions(BuildContext context, Lesson lesson) async {
    final status = _ctrl.statusOf(lesson);
    final action = await showModalBottomSheet<AttendanceStatus>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SheetTitle(
                title: '${lesson.subject} · ${lesson.className}',
                subtitle: '${lesson.teacher.name} · ${lesson.room}',
              ),
              const SizedBox(height: 12),
              _SheetOption(
                icon: Icons.check_rounded,
                color: AppColors.success,
                label: 'Confirmar presença',
                selected: status == AttendanceStatus.present,
                onTap: () => Navigator.pop(ctx, AttendanceStatus.present),
              ),
              _SheetOption(
                icon: Icons.close_rounded,
                color: AppColors.danger,
                label: 'Marcar falta',
                selected: status == AttendanceStatus.absent,
                onTap: () => Navigator.pop(ctx, AttendanceStatus.absent),
              ),
              if (status != AttendanceStatus.pending)
                _SheetOption(
                  icon: Icons.undo_rounded,
                  color: AppColors.warning,
                  label: 'Repor para "Por confirmar"',
                  onTap: () => Navigator.pop(ctx, AttendanceStatus.pending),
                ),
            ],
          ),
        ),
      ),
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case AttendanceStatus.present:
        markPresent(lesson);
      case AttendanceStatus.absent:
        await markAbsent(context, lesson);
      case AttendanceStatus.pending:
        reset(lesson);
    }
  }

  static Future<String?> _pickReason(BuildContext context, Lesson lesson) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SheetTitle(
                title: 'Marcar falta',
                subtitle:
                    '${lesson.teacher.name} · ${lesson.subject} · ${lesson.className}',
              ),
              const SizedBox(height: 8),
              const Text(
                'Motivo',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              for (final reason in Get.find<SchoolRepository>().absenceReasons)
                _SheetOption(
                  icon: Icons.event_busy_outlined,
                  color: AppColors.danger,
                  label: reason,
                  onTap: () => Navigator.pop(ctx, reason),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static void _showUndo(
      String message, Lesson lesson, AttendanceSnapshot previous) {
    AppSnackbar.show(
      message,
      actionLabel: 'Desfazer',
      onAction: () async {
        final erro = await _ctrl.restore(lesson, previous);
        if (erro != null) AppSnackbar.show('Não foi possível desfazer: $erro');
      },
    );
  }
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _SheetOption extends StatelessWidget {
  const _SheetOption({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: selected
          ? Icon(Icons.check_circle, color: AppColors.primary)
          : const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }
}

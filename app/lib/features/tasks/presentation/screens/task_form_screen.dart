import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/money_field.dart';
import '../../../children/domain/entities/child.dart';
import '../../../children/presentation/providers/children_providers.dart';
import '../../../children/presentation/widgets/child_avatar_picker.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/tasks_repository.dart';
import '../providers/tasks_providers.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  const TaskFormScreen({super.key, this.task, this.initialChildId});

  final Task? task;
  final String? initialChildId;

  bool get isEditing => task != null;

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  late final TextEditingController _description;
  late final TextEditingController _reward;
  late String? _childId;
  late TaskRepetition _repetition;
  bool _saving = false;
  String? _descError;
  String? _rewardError;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _description = TextEditingController(text: t?.description ?? '');
    _reward = TextEditingController(
      text: t == null ? '' : (t.rewardCents / 100).toStringAsFixed(2).replaceAll('.', ','),
    );
    _childId = t?.childId ?? widget.initialChildId;
    _repetition = t?.repetition ?? TaskRepetition.daily;
  }

  @override
  void dispose() {
    _description.dispose();
    _reward.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final rewardCents = centsFromText(_reward.text);
    setState(() {
      _descError =
          Validators.required(_description.text, field: 'A descrição');
      _rewardError = rewardCents <= 0 ? 'Informe um valor maior que zero.' : null;
    });
    if (_descError != null || _rewardError != null || _childId == null) {
      if (_childId == null) {
        AppFeedback.showError(context, 'Selecione a criança vinculada.');
      }
      return;
    }

    setState(() => _saving = true);
    final repo = ref.read(tasksRepositoryProvider);
    final draft = TaskDraft(
      childId: _childId!,
      description: _description.text.trim(),
      rewardCents: rewardCents,
      repetition: _repetition,
    );
    final result = widget.isEditing
        ? await repo.updateTask(widget.task!.id, draft)
        : await repo.createTask(draft);
    if (!mounted) return;
    setState(() => _saving = false);
    result.fold(
      (f) => AppFeedback.showError(context, f.message),
      (_) {
        ref.invalidate(tasksProvider(_childId!));
        AppFeedback.showSuccess(
            context, widget.isEditing ? 'Tarefa atualizada' : 'Tarefa criada');
        context.pop();
      },
    );
  }

  Future<void> _delete() async {
    final ok = await AppFeedback.confirmDestructive(
      context,
      title: 'Excluir tarefa?',
      message:
          'A tarefa "${widget.task!.description}" será removida. Esta ação não pode ser desfeita.',
    );
    if (!ok) return;
    final result =
        await ref.read(tasksRepositoryProvider).deleteTask(widget.task!.id);
    if (!mounted) return;
    result.fold(
      (f) => AppFeedback.showError(context, f.message),
      (_) {
        ref.invalidate(tasksProvider(widget.task!.childId));
        AppFeedback.showSuccess(context, 'Tarefa excluída');
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final children = ref.watch(childrenListProvider).valueOrNull ?? const [];
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const AppIcon(AppIcons.close),
          onPressed: () => context.pop(),
        ),
        title: Text(widget.isEditing ? 'Editar tarefa' : 'Nova tarefa'),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Descrição da tarefa',
                controller: _description,
                hint: 'Ex.: Arrumar a cama',
                errorText: _descError,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() => _descError = null),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Valor da recompensa',
                controller: _reward,
                hint: '0,00',
                keyboardType: TextInputType.number,
                inputFormatters: [CentavosInputFormatter()],
                errorText: _rewardError,
                leading: Text('R\$',
                    style: AppTypography.h3.copyWith(color: AppColors.green)),
                onChanged: (_) => setState(() => _rewardError = null),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Criança vinculada', style: AppTypography.fieldLabel),
              const SizedBox(height: AppSpacing.md),
              ChildAvatarPicker(
                children: List<Child>.from(children),
                selectedId: _childId,
                onSelected: (id) => setState(() => _childId = id),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Repetição', style: AppTypography.fieldLabel),
              const SizedBox(height: AppSpacing.md),
              _RepetitionPicker(
                value: _repetition,
                onChanged: (r) => setState(() => _repetition = r),
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppButton(
                label: 'Salvar tarefa',
                loading: _saving,
                onPressed: _save,
              ),
              if (widget.isEditing) ...[
                const SizedBox(height: AppSpacing.sm),
                Center(
                  child: AppButton.text(
                    label: 'Excluir tarefa',
                    onPressed: _delete,
                    icon: const AppIcon(AppIcons.trash,
                        size: 18, color: AppColors.red),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RepetitionPicker extends StatelessWidget {
  const _RepetitionPicker({required this.value, required this.onChanged});

  final TaskRepetition value;
  final ValueChanged<TaskRepetition> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final r in TaskRepetition.values) ...[
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(r),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: value == r ? AppColors.blue : const Color(0xFFEEF1F7),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  r.label,
                  style: AppTypography.bodySm.copyWith(
                    color: value == r ? Colors.white : AppColors.ink700,
                    fontWeight: AppTypography.extraBold,
                  ),
                ),
              ),
            ),
          ),
          if (r != TaskRepetition.values.last) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

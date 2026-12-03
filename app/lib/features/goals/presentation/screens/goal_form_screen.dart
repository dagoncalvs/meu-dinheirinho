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
import '../../domain/entities/goal.dart';
import '../../domain/repositories/goals_repository.dart';
import '../providers/goals_providers.dart';

class GoalFormScreen extends ConsumerStatefulWidget {
  const GoalFormScreen({super.key, this.goal, this.initialChildId});

  final Goal? goal;
  final String? initialChildId;

  bool get isEditing => goal != null;

  @override
  ConsumerState<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends ConsumerState<GoalFormScreen> {
  static const _emojis = ['🎮', '🚲', '📱', '⚽', '🎨', '🎁', '📚', '🛴'];

  late final TextEditingController _title;
  late final TextEditingController _target;
  late String _emoji;
  late String? _childId;
  bool _saving = false;
  String? _titleError;
  String? _targetError;

  @override
  void initState() {
    super.initState();
    final g = widget.goal;
    _title = TextEditingController(text: g?.title ?? '');
    _target = TextEditingController(
      text: g == null
          ? ''
          : (g.targetCents / 100).toStringAsFixed(2).replaceAll('.', ','),
    );
    _emoji = g?.emoji ?? _emojis.first;
    _childId = g?.childId ?? widget.initialChildId;
  }

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final targetCents = centsFromText(_target.text);
    setState(() {
      _titleError = Validators.required(_title.text, field: 'A descrição');
      _targetError =
          targetCents <= 0 ? 'Informe um valor-alvo maior que zero.' : null;
    });
    if (_titleError != null || _targetError != null) return;
    if (_childId == null) {
      AppFeedback.showError(context, 'Selecione a criança vinculada.');
      return;
    }

    setState(() => _saving = true);
    final repo = ref.read(goalsRepositoryProvider);
    final draft = GoalDraft(
      childId: _childId!,
      title: _title.text.trim(),
      emoji: _emoji,
      targetCents: targetCents,
    );
    final result = widget.isEditing
        ? await repo.updateGoal(widget.goal!.id, draft)
        : await repo.createGoal(draft);
    if (!mounted) return;
    setState(() => _saving = false);
    result.fold(
      (f) => AppFeedback.showError(context, f.message),
      (_) {
        ref.invalidate(goalsProvider(_childId!));
        ref.read(childrenListProvider.notifier).refresh();
        AppFeedback.showSuccess(
            context, widget.isEditing ? 'Meta atualizada' : 'Meta criada');
        context.pop();
      },
    );
  }

  Future<void> _delete() async {
    final ok = await AppFeedback.confirmDestructive(
      context,
      title: 'Excluir meta?',
      message:
          'A meta "${widget.goal!.title}" será removida. Esta ação não pode ser desfeita.',
    );
    if (!ok) return;
    final result =
        await ref.read(goalsRepositoryProvider).deleteGoal(widget.goal!.id);
    if (!mounted) return;
    result.fold(
      (f) => AppFeedback.showError(context, f.message),
      (_) {
        ref.invalidate(goalsProvider(widget.goal!.childId));
        AppFeedback.showSuccess(context, 'Meta excluída');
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
        title: Text(widget.isEditing ? 'Editar meta' : 'Nova meta'),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Ícone', style: AppTypography.fieldLabel),
              const SizedBox(height: AppSpacing.md),
              _EmojiPicker(
                emojis: _emojis,
                selected: _emoji,
                onSelected: (e) => setState(() => _emoji = e),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Descrição da meta',
                controller: _title,
                hint: 'Ex.: Comprar um videogame',
                errorText: _titleError,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() => _titleError = null),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Valor-alvo',
                controller: _target,
                hint: '0,00',
                keyboardType: TextInputType.number,
                inputFormatters: [CentavosInputFormatter()],
                errorText: _targetError,
                leading: Text('R\$',
                    style: AppTypography.h3.copyWith(color: AppColors.blue)),
                onChanged: (_) => setState(() => _targetError = null),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Criança vinculada', style: AppTypography.fieldLabel),
              const SizedBox(height: AppSpacing.md),
              ChildAvatarPicker(
                children: List<Child>.from(children),
                selectedId: _childId,
                onSelected: (id) => setState(() => _childId = id),
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppButton(
                label: 'Salvar meta',
                loading: _saving,
                onPressed: _save,
              ),
              const SizedBox(height: AppSpacing.md),
              if (widget.isEditing)
                Center(
                  child: AppButton.text(
                    label: 'Excluir meta',
                    onPressed: _delete,
                    icon: const AppIcon(AppIcons.trash,
                        size: 18, color: AppColors.red),
                  ),
                )
              else
                AppButton.secondary(
                  label: 'Cancelar',
                  onPressed: () => context.pop(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmojiPicker extends StatelessWidget {
  const _EmojiPicker({
    required this.emojis,
    required this.selected,
    required this.onSelected,
  });

  final List<String> emojis;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        for (final e in emojis)
          GestureDetector(
            onTap: () => onSelected(e),
            child: Container(
              width: 54,
              height: 54,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected == e ? AppColors.blueTint : const Color(0xFFEEF1F7),
                borderRadius: BorderRadius.circular(15),
                border: selected == e
                    ? Border.all(color: AppColors.blue, width: 2)
                    : null,
              ),
              child: Text(e, style: const TextStyle(fontSize: 26)),
            ),
          ),
      ],
    );
  }
}

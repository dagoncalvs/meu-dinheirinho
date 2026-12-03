import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/color_hex.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/child.dart';
import '../../domain/repositories/children_repository.dart';
import '../providers/children_providers.dart';
import '../widgets/child_form_fields.dart';

/// Add or edit a child. Pass an existing [child] to edit.
class ChildFormScreen extends ConsumerStatefulWidget {
  const ChildFormScreen({super.key, this.child});

  final Child? child;

  bool get isEditing => child != null;

  @override
  ConsumerState<ChildFormScreen> createState() => _ChildFormScreenState();
}

class _ChildFormScreenState extends ConsumerState<ChildFormScreen> {
  late final TextEditingController _name;
  DateTime? _birthDate;
  late Color _color;
  bool _saving = false;
  String? _nameError;
  String? _birthDateError;

  @override
  void initState() {
    super.initState();
    final c = widget.child;
    _name = TextEditingController(text: c?.name ?? '');
    _birthDate = c?.birthDate;
    _color = hexToColor(c?.avatarColorHex,
        fallback: AvatarColorPicker.swatches.first)!;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await BirthDateField.escolher(context, _birthDate);
    if (picked != null) {
      setState(() {
        _birthDate = picked;
        _birthDateError = null;
      });
    }
  }

  Future<void> _save() async {
    setState(() {
      _nameError = Validators.required(_name.text, field: 'O nome da criança');
      // O back-end exige `dataNasc`. Sem esta checagem, salvar sem data
      // devolvia só um "Dados de entrada inválidos" sem dizer qual campo.
      _birthDateError =
          _birthDate == null ? 'Informe a data de nascimento.' : null;
    });
    if (_nameError != null || _birthDateError != null) return;

    setState(() => _saving = true);
    final repo = ref.read(childrenRepositoryProvider);
    final draft = ChildDraft(
      name: _name.text.trim(),
      birthDate: _birthDate,
      avatarColorHex: colorToHex(_color),
    );
    final result = widget.isEditing
        ? await repo.updateChild(widget.child!.id, draft)
        : await repo.createChild(draft);
    if (!mounted) return;
    setState(() => _saving = false);

    result.fold(
      (failure) => AppFeedback.showError(context, failure.message),
      (_) {
        ref.read(childrenListProvider.notifier).refresh();
        if (widget.isEditing) {
          ref.invalidate(childDetailProvider(widget.child!.id));
        }
        AppFeedback.showSuccess(
          context,
          widget.isEditing ? 'Criança atualizada' : 'Criança adicionada',
        );
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final previewName = _name.text.trim().isEmpty ? '?' : _name.text.trim();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const AppIcon(AppIcons.chevronLeft),
          onPressed: () => context.pop(),
        ),
        title: Text(widget.isEditing ? 'Editar criança' : 'Nova criança'),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Column(
                  children: [
                    AppAvatar(name: previewName, size: 88, color: _color, radius: 26),
                    const SizedBox(height: AppSpacing.sm),
                    Text('Prévia do avatar',
                        style: AppTypography.bodySm
                            .copyWith(color: AppColors.ink500, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppTextField(
                label: 'Nome da criança',
                controller: _name,
                hint: 'Ex.: Helena',
                textCapitalization: TextCapitalization.words,
                errorText: _nameError,
                onChanged: (_) => setState(() => _nameError = null),
              ),
              const SizedBox(height: AppSpacing.lg),
              BirthDateField(
                date: _birthDate,
                onTap: _pickDate,
                errorText: _birthDateError,
              ),
              const SizedBox(height: AppSpacing.lg),
              AvatarColorPicker(
                selected: _color,
                onSelect: (c) => setState(() => _color = c),
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppButton(
                label: widget.isEditing ? 'Salvar' : 'Salvar criança',
                loading: _saving,
                onPressed: _save,
              ),
              const SizedBox(height: AppSpacing.md),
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

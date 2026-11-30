import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// A rounded card of [FieldRow]s with thin lines between them.
class FieldGroup extends StatelessWidget {
  const FieldGroup({
    super.key,
    required this.children,
    this.color = AppColors.surface,
  });

  final List<Widget> children;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: color == AppColors.surface ? AppShadows.card : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                const Divider(
                  height: 0.5,
                  thickness: 0.5,
                  indent: 16,
                  color: AppColors.rowLine,
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// One line of a [FieldGroup]: the label on the left, a text box on the
/// right. [isPassword] adds a Show/Hide button; [hasError] a red outline.
class FieldRow extends StatefulWidget {
  const FieldRow({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.hasError = false,
    this.isPassword = false,
    this.alignEnd = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool hasError;
  final bool isPassword;
  final bool alignEnd;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onSubmitted;

  @override
  State<FieldRow> createState() => _FieldRowState();
}

class _FieldRowState extends State<FieldRow> {
  final _focus = FocusNode();
  bool _obscured = true;

  @override
  void initState() {
    super.initState();
    // Rebuild when focus changes so the outline turns blue.
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ring = widget.hasError
        ? AppColors.danger
        : _focus.hasFocus
        ? AppColors.focus
        : null;
    return GestureDetector(
      onTap: _focus.requestFocus,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.only(left: 16),
        foregroundDecoration: ring == null
            ? null
            : BoxDecoration(
                border: Border.all(color: ring, width: 2),
                borderRadius: BorderRadius.circular(18),
              ),
        child: Row(
          children: [
            ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 80),
                child: Text(widget.label, style: AppText.body),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Semantics(
                label: widget.label,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  textCapitalization: widget.textCapitalization,
                  onSubmitted: widget.onSubmitted,
                  obscureText: widget.isPassword && _obscured,
                  textAlign: widget.alignEnd ? TextAlign.end : TextAlign.start,
                  style: AppText.body.copyWith(
                    color: widget.alignEnd
                        ? AppColors.inkSecondary
                        : AppColors.ink,
                  ),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: widget.hint,
                    hintStyle: AppText.body.copyWith(
                      color: AppColors.inkTertiary,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ),
            if (widget.isPassword)
              TextButton(
                onPressed: () => setState(() => _obscured = !_obscured),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.link,
                  minimumSize: const Size(60, AppSpacing.minTap),
                  textStyle: AppText.subheadline.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(_obscured ? 'Show' : 'Hide'),
              )
            else
              const SizedBox(width: 16),
          ],
        ),
      ),
    );
  }
}

/// A row that opens a picker: label, current value and a chevron.
class PickerRow extends StatelessWidget {
  const PickerRow({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.only(left: 16, right: 12),
          child: Row(
            children: [
              Expanded(child: Text(label, style: AppText.body)),
              Text(
                value,
                style: AppText.body.copyWith(color: AppColors.inkSecondary),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.inkTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

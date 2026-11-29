import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';

/// The v4 text field: a small grey label above a white box, with optional
/// help or error text below.
///
/// - [isPassword] adds a Show/Hide button.
/// - [isSearch] gives the grey search style with a magnifier (no label shown).
/// - [onTap] + [readOnly] turn it into a picker row (e.g. the Date field),
///   and [showChevron] adds the ">" on the right.
class PennyField extends StatefulWidget {
  const PennyField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.help,
    this.error,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.isPassword = false,
    this.isSearch = false,
    this.readOnly = false,
    this.showChevron = false,
    this.enabled = true,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? help;
  final String? error; // shown in red instead of [help] when not null
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool isPassword;
  final bool isSearch;
  final bool readOnly;
  final bool showChevron;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;

  @override
  State<PennyField> createState() => _PennyFieldState();
}

class _PennyFieldState extends State<PennyField> {
  final _focus = FocusNode();
  bool _obscured = true;

  @override
  void initState() {
    super.initState();
    // Rebuild when focus changes so the border turns blue.
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.error != null;

    // Border: red on error, blue when focused, grey otherwise.
    Border border;
    if (hasError) {
      border = Border.all(color: AppColors.danger, width: 2);
    } else if (_focus.hasFocus) {
      border = Border.all(color: AppColors.focus, width: 2);
    } else if (widget.isSearch) {
      border = Border.all(color: Colors.transparent);
    } else {
      border = Border.all(color: AppColors.separator);
    }

    final Color boxColor;
    if (!widget.enabled) {
      boxColor = AppColors.fill;
    } else if (widget.isSearch) {
      boxColor = AppColors.hairline;
    } else {
      boxColor = AppColors.surface;
    }

    final field = Container(
      constraints: const BoxConstraints(minHeight: 50),
      padding: const EdgeInsets.only(left: AppSpacing.lg, right: AppSpacing.xs),
      decoration: BoxDecoration(
        color: boxColor,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: border,
      ),
      child: Row(
        children: [
          if (widget.isSearch)
            const Padding(
              padding: EdgeInsets.only(right: AppSpacing.sm),
              child: Icon(Icons.search_rounded,
                  size: 20, color: AppColors.inkSecondary),
            ),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              enabled: widget.enabled,
              readOnly: widget.readOnly,
              autofocus: widget.autofocus,
              onTap: widget.onTap,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              textCapitalization: widget.textCapitalization,
              obscureText: widget.isPassword && _obscured,
              style: AppText.body.copyWith(
                color: widget.enabled ? AppColors.ink : AppColors.inkTertiary,
              ),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: widget.hint,
                hintStyle: AppText.body.copyWith(
                  color: widget.isSearch
                      ? AppColors.inkSecondary
                      : AppColors.inkTertiary,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          if (widget.isPassword)
            TextButton(
              onPressed: () => setState(() => _obscured = !_obscured),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.link,
                minimumSize: const Size(60, AppSpacing.minTap),
                textStyle:
                    AppText.subheadline.copyWith(fontWeight: FontWeight.w600),
              ),
              child: Text(_obscured ? 'Show' : 'Hide'),
            ),
          if (widget.showChevron)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Icon(Icons.chevron_right_rounded,
                  color: AppColors.inkTertiary),
            ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // The search style hides its label, like v4 (it still reads it out).
        if (!widget.isSearch) ...[
          Text(widget.label, style: AppText.fieldLabel),
          const SizedBox(height: 6),
        ],
        Semantics(label: widget.isSearch ? widget.label : null, child: field),
        if (hasError) ...[
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_amber_rounded,
                  size: 16, color: AppColors.dangerText),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.error!,
                  style: AppText.footnote.copyWith(
                    color: AppColors.dangerText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ] else if (widget.help != null) ...[
          const SizedBox(height: 6),
          Text(
            widget.help!,
            style: AppText.footnote.copyWith(color: AppColors.inkSecondary),
          ),
        ],
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// The grey rounded search box.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.onChanged,
  });

  final String label; // read out, not shown
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: AppText.body,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: AppColors.track,
          hintText: hint,
          hintStyle: AppText.body.copyWith(color: AppColors.inkSecondary),
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 20,
            color: AppColors.inkSecondary,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 40,
            minHeight: AppSpacing.minTap,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

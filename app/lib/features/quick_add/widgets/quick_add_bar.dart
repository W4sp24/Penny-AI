import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/feedback/feels.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/scan_result.dart';
import '../../categories/categories_cubit.dart';
import '../../shared-screen-components/shared_components.dart';
import '../bloc/quick_add_bloc.dart';

/// The lavender "Tell Penny" bar on top of the New transaction form.
/// Type "lunch 180 at Jollibee", tap send, and [onResult] gets what Penny
/// understood so the form can fill itself in.
///
/// Needs a QuickAddBloc and a CategoriesCubit above it.
class QuickAddBar extends StatefulWidget {
  const QuickAddBar({super.key, required this.onResult});

  final ValueChanged<ScanResult> onResult;

  @override
  State<QuickAddBar> createState() => _QuickAddBarState();
}

class _QuickAddBarState extends State<QuickAddBar> {
  final _text = TextEditingController();

  void _submit() {
    FocusScope.of(context).unfocus();
    final categories = context.read<CategoriesCubit>().state;
    context.read<QuickAddBloc>().add(QuickAddSubmitted(_text.text, categories));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<QuickAddBloc, QuickAddState>(
      listener: (context, state) {
        if (state is QuickAddSuccess) {
          Feels.success();
          widget.onResult(state.result);
        } else if (state is QuickAddFailure) {
          Feels.error();
        }
      },
      builder: (context, state) {
        final loading = state is QuickAddLoading;
        return Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF6F2FF), Color(0xFFE9E2FF)],
            ),
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: const Color(0xFFDDD3FF)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const IconTile.penny(),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Tell Penny',
                    style: AppText.subheadline.copyWith(
                      color: AppColors.pennyText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.only(left: AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  border: Border.all(color: const Color(0xFFDDD3FF)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _text,
                        enabled: !loading,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _submit(),
                        style: AppText.body,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: 'e.g. lunch 180 at Jollibee',
                          hintStyle: AppText.body
                              .copyWith(color: AppColors.inkTertiary),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: loading
                          ? const SizedBox.square(
                              dimension: AppSpacing.minTap,
                              child: Padding(
                                padding: EdgeInsets.all(12),
                                child: CircularProgressIndicator(
                                    strokeWidth: 2.4, color: AppColors.penny),
                              ),
                            )
                          : IconButton.filled(
                              onPressed: _submit,
                              tooltip: 'Ask Penny',
                              style: IconButton.styleFrom(
                                backgroundColor: AppColors.penny,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.medium),
                                ),
                              ),
                              icon: const Icon(Icons.arrow_upward_rounded),
                            ),
                    ),
                  ],
                ),
              ),
              if (_message(state) != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _message(state)!,
                  style: AppText.footnote.copyWith(
                    color: state is QuickAddFailure
                        ? AppColors.dangerText
                        : AppColors.pennyText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  /// The line under the field after Penny answers, or null for none.
  static String? _message(QuickAddState state) {
    if (state is QuickAddFailure) return state.message;
    if (state is QuickAddSuccess) {
      if (state.result.isLowConfidence) {
        return "Penny wasn't sure. Check the fields below.";
      }
      return 'Penny filled in the form. Check it, then tap Add.';
    }
    return null;
  }
}

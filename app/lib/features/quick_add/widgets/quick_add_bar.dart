import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/feedback/feels.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/scan_result.dart';
import '../../categories/categories_cubit.dart';
import '../../shared-screen-components/shared_components.dart';
import '../bloc/quick_add_bloc.dart';

/// The "Tell Penny" sentence box. Type "lunch 180 at Jollibee", tap send,
/// and [onResult] gets what Penny understood so the form can fill itself in.
///
/// - Add sheet: the big lavender card, with [footer] (Scan and Photos) inside.
/// - After a scan: [correction] gives a slim bar for fixing what Penny read.
///
/// Needs a QuickAddBloc and a CategoriesCubit above it.
class QuickAddBar extends StatefulWidget {
  const QuickAddBar({
    super.key,
    required this.onResult,
    this.footer,
    this.correction = false,
    this.autofocus = false,
  });

  final ValueChanged<ScanResult> onResult;
  final Widget? footer;
  final bool correction;
  final bool autofocus;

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
          if (widget.correction) _text.clear();
        } else if (state is QuickAddFailure) {
          Feels.error();
        }
      },
      builder: (context, state) {
        final loading = state is QuickAddLoading;
        return widget.correction
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [_slimBar(loading), ..._messageLine(state)],
              )
            : _card(state, loading);
      },
    );
  }

  Widget _card(QuickAddState state, bool loading) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF8F5FF), Color(0xFFECE6FF)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.pennyEdge, width: 0.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A6D4AFF),
            offset: Offset(0, 12),
            blurRadius: 28,
          ),
        ],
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
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.only(left: 14, right: 3),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.pennyEdge, width: 0.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _input(loading, 'e.g. lunch 180 at Jollibee'),
                ),
                _send(loading),
              ],
            ),
          ),
          ..._messageLine(state),
          if (widget.footer != null) ...[
            const SizedBox(height: AppSpacing.md),
            widget.footer!,
          ],
        ],
      ),
    );
  }

  Widget _slimBar(bool loading) {
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.only(left: 12, right: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.pennyEdge, width: 0.5),
      ),
      child: Row(
        children: [
          const PennyMark(size: 20, color: AppColors.penny),
          const SizedBox(width: 10),
          Expanded(child: _input(loading, 'Tell Penny to change something')),
          _send(loading),
        ],
      ),
    );
  }

  Widget _input(bool loading, String hint) {
    final style = widget.correction ? AppText.subheadline : AppText.body;
    return Semantics(
      label: 'Tell Penny what you spent',
      child: TextField(
        controller: _text,
        enabled: !loading,
        autofocus: widget.autofocus,
        textInputAction: TextInputAction.send,
        onSubmitted: (_) => _submit(),
        style: style,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: style.copyWith(color: AppColors.inkTertiary),
        ),
      ),
    );
  }

  Widget _send(bool loading) {
    if (loading) {
      return const SizedBox.square(
        dimension: 48,
        child: Padding(
          padding: EdgeInsets.all(13),
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            color: AppColors.penny,
          ),
        ),
      );
    }
    final slim = widget.correction;
    return IconButton(
      onPressed: _submit,
      tooltip: 'Ask Penny',
      icon: Container(
        width: slim ? 38 : 42,
        height: slim ? 38 : 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: slim ? AppColors.pennySoft : null,
          gradient: slim ? null : AppColors.pennyGradient,
        ),
        child: Icon(
          Icons.arrow_upward_rounded,
          size: 22,
          color: slim ? AppColors.pennyText : Colors.white,
        ),
      ),
      padding: EdgeInsets.zero,
    );
  }

  /// The line under the box after Penny answers, if any.
  List<Widget> _messageLine(QuickAddState state) {
    final message = _message(state);
    if (message == null) return const [];
    return [
      const SizedBox(height: AppSpacing.sm),
      Semantics(
        liveRegion: true,
        child: Text(
          message,
          style: AppText.footnote.copyWith(
            color: state is QuickAddFailure
                ? AppColors.dangerText
                : AppColors.pennyText,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ];
  }

  String? _message(QuickAddState state) {
    if (state is QuickAddFailure) return state.message;
    if (state is QuickAddSuccess) {
      if (widget.correction) return 'Penny updated the details. Check them.';
      if (state.result.isLowConfidence) {
        return "Penny wasn't sure. Check the fields below.";
      }
      return 'Penny filled in the form. Check it, then tap Add.';
    }
    return null;
  }
}

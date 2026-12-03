import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/widgets/app_tile.dart';
import 'package:repwise/core/widgets/tile_button.dart';

// Asks for the name of a plan or a day. Pops the trimmed name, or null when
// dismissed
class PlanNameSheet extends StatefulWidget {
  const PlanNameSheet({
    super.key,
    required this.title,
    required this.action,
    this.initial = '',
    this.hint = 'Push pull legs',
    this.emptyError = 'Enter a name for the plan',
  });

  final String title;
  final String action;
  final String initial;
  final String hint;

  // Null when the name can be left empty
  final String? emptyError;

  static Future<String?> show(
    BuildContext context, {
    required String title,
    required String action,
    String initial = '',
    String hint = 'Push pull legs',
    String? emptyError = 'Enter a name for the plan',
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => PlanNameSheet(
        title: title,
        action: action,
        initial: initial,
        hint: hint,
        emptyError: emptyError,
      ),
    );
  }

  @override
  State<PlanNameSheet> createState() => _PlanNameSheetState();
}

class _PlanNameSheetState extends State<PlanNameSheet> {
  late final _controller = TextEditingController(text: widget.initial);

  String? _error;

  void _save() {
    final name = _controller.text.trim();
    if (name.isEmpty && widget.emptyError != null) {
      setState(() => _error = widget.emptyError);
      return;
    }
    Navigator.pop(context, name);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    OutlineInputBorder box(Color color, {double width = AppTile.line}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  widget.title,
                  style: AppTheme.tileText(
                    20,
                    color: c.ink,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _controller,
                autofocus: true,
                maxLength: 40,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                // Keeps the keyboard up when the name is missing
                onEditingComplete: _save,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                style: AppTheme.tileText(16, color: c.ink),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: AppTheme.tileText(16, color: c.textSecondary),
                  errorText: _error,
                  errorStyle: AppTheme.tileText(13, color: c.redText),
                  counterText: '',
                  filled: true,
                  fillColor: c.card,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: box(c.ink),
                  enabledBorder: box(c.ink),
                  focusedBorder: box(c.ink, width: 3),
                  errorBorder: box(c.redText),
                  focusedErrorBorder: box(c.redText, width: 3),
                ),
              ),
              const SizedBox(height: AppTile.gap),
              TileButton(label: widget.action, inked: true, onTap: _save),
            ],
          ),
        ),
      ),
    );
  }
}

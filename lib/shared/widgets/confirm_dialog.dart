import 'package:material_ui/material_ui.dart';
import 'package:rocquet/core/theme/app_color_scheme.dart';
import 'package:rocquet/core/theme/app_text_theme.dart';
import 'package:rocquet/core/theme/theme_extension.dart';

/// A two-button confirmation dialog.
///
/// Returns `true` if the user confirmed, `false` otherwise — including
/// barrier dismiss, which is treated as cancel.
class ConfirmDialog extends StatelessWidget {
  const new({
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel = 'Cancel',
    this.destructive = false,
    super.key,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;

  /// When true, the confirm button uses the theme's error color to signal
  /// an irreversible or lossy action (leave, delete, discard).
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      constraints: const BoxConstraints(
        minWidth: 360,
        maxWidth: 420,
        minHeight: 180,
      ),
      titleTextStyle: context.textTheme.dialogTitle,
      contentTextStyle: context.textTheme.dialogBody.copyWith(
        color: context.colors.dialogBody,
      ),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          style: TextButton.styleFrom(padding: const EdgeInsets.all(12)),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.all(12),
            foregroundColor: destructive ? context.colors.error : null,
          ),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}

/// Shows a [ConfirmDialog] and returns whether the user confirmed.
///
/// [barrierDismissible] defaults to true.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
  bool destructive = false,
  bool barrierDismissible = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (_) => ConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      destructive: destructive,
    ),
  );
  return result ?? false;
}

import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

/// Short message at the bottom of the screen.
void showMessage(BuildContext context, String text, {bool isError = false}) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 2),
      backgroundColor: isError ? AppTheme.errorColor : AppTheme.darkGreen,
    ),
  );
}

/// Asks a yes / no question. Returns true only if the user confirms.
Future<bool> askToConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmText,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Go back'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(
            confirmText,
            style: const TextStyle(color: AppTheme.errorColor),
          ),
        ),
      ],
    ),
  );
  return answer ?? false;
}

import 'package:material_ui/material_ui.dart';

/// A password field with a show / hide button.
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? Function(String?) validator;

  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    required this.validator,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool isHidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: isHidden,
      validator: widget.validator,
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: isHidden ? 'Show password' : 'Hide password',
          onPressed: () => setState(() => isHidden = !isHidden),
          icon: Icon(isHidden ? Icons.visibility_off : Icons.visibility),
        ),
      ),
    );
  }
}

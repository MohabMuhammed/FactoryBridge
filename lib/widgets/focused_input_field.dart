import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../services/safe_state_mixin.dart';

class FocusedInputField extends StatefulWidget {
  final String label;
  final String hint;
  final bool obscureText;
  final bool showToggle;
  final bool isTextVisible;
  final VoidCallback? onToggle;
  final TextEditingController? controller;
  final String? Function(String?)? validator;

  const FocusedInputField({
    super.key,
    required this.label,
    required this.hint,
    this.obscureText = false,
    this.showToggle = false,
    this.isTextVisible = false,
    this.onToggle,
    this.controller,
    this.validator,
  });

  @override
  State<FocusedInputField> createState() => _FocusedInputFieldState();
}

class _FocusedInputFieldState extends State<FocusedInputField>
    with SafeStateMixin {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()..addListener(() => safeSetState(() {}));
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasFocus = _focusNode.hasFocus;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: hasFocus
            ? [
                BoxShadow(
                  color: AppColors.buttonBlue.withValues(alpha: 0.35),
                  blurRadius: 10,
                  spreadRadius: 0,
                  offset: const Offset(4, 4),
                ),
              ]
            : const [],
      ),
      child: TextFormField(
        focusNode: _focusNode,
        controller: widget.controller,
        obscureText: widget.obscureText,
        validator: widget.validator,
        decoration: InputDecoration(
          labelText: widget.label,
          labelStyle: const TextStyle(color: AppColors.secondaryText),
          hintText: widget.hint,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColors.borderGray),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.buttonBlue),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.red),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.red),
          ),
          suffixIcon: widget.showToggle
              ? IconButton(
                  icon: Icon(
                    widget.isTextVisible
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: widget.onToggle,
                )
              : null,
        ),
      ),
    );
  }
}

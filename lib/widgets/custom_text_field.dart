import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/app_color.dart';
import '../utils/app_theme.dart';

class CustomTextField extends StatefulWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final bool obscureText;
  /// Shorthand for obscureText: true
  final bool isPassword;
  final bool readOnly;
  /// Accepts either a Widget or an IconData
  final dynamic prefixIcon;
  final Widget? suffixIcon;
  final VoidCallback? onSuffixTap;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final VoidCallback? onTap;
  final int maxLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final FocusNode? focusNode;
  final TextInputAction textInputAction;
  final bool autofocus;
  final EdgeInsetsGeometry? contentPadding;
  final Color? fillColor;
  final double borderRadius;
  /// External control of password visibility (use with onTogglePassword)
  final bool? isPasswordVisible;
  final VoidCallback? onTogglePassword;

  const CustomTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.isPassword = false,
    this.readOnly = false,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.maxLines = 1,
    this.maxLength,
    this.inputFormatters,
    this.focusNode,
    this.textInputAction = TextInputAction.next,
    this.autofocus = false,
    this.contentPadding,
    this.fillColor,
    this.borderRadius = 12,
    this.isPasswordVisible,
    this.onTogglePassword,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _obscureText;

  bool get _isPasswordField => widget.isPassword || widget.obscureText;

  bool get _effectiveObscure {
    // If caller controls visibility externally, use that
    if (widget.isPasswordVisible != null) {
      return !widget.isPasswordVisible!;
    }
    return _obscureText;
  }

  Widget? get _resolvedPrefixIcon {
    if (widget.prefixIcon == null) return null;
    if (widget.prefixIcon is IconData) {
      return Icon(widget.prefixIcon as IconData,
          color: AppColors.textSecondaryDark, size: 20);
    }
    return widget.prefixIcon as Widget;
  }

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword || widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              fontFamily: 'Poppins',
              color: AppColors.primaryLight,
            ),
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          obscureText: _effectiveObscure,
          readOnly: widget.readOnly,
          maxLines: _isPasswordField ? 1 : widget.maxLines,
          maxLength: widget.maxLength,
          inputFormatters: widget.inputFormatters,
          focusNode: widget.focusNode,
          textInputAction: widget.textInputAction,
          autofocus: widget.autofocus,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          onTap: widget.onTap,
          style: const TextStyle(
            fontSize: 15,
            fontFamily: 'Poppins',
            color: AppColors.primaryLight,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(
              fontSize: 14,
              fontFamily: 'Poppins',
              color: AppColors.textSecondaryDark.withOpacity(0.6),
            ),
            filled: true,
            fillColor: widget.fillColor ?? AppColors.surfaceDark,
            contentPadding: widget.contentPadding ??
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            prefixIcon: _resolvedPrefixIcon != null
                ? Padding(
                    padding: const EdgeInsets.only(left: 14, right: 10),
                    child: _resolvedPrefixIcon,
                  )
                : null,
            prefixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
            suffixIcon: _isPasswordField
                ? GestureDetector(
                    onTap: () {
                      if (widget.onTogglePassword != null) {
                        widget.onTogglePassword!();
                      } else {
                        setState(() => _obscureText = !_obscureText);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: 14),
                      child: Icon(
                        _effectiveObscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.textSecondaryDark,
                        size: 20,
                      ),
                    ),
                  )
                : widget.suffixIcon != null
                    ? GestureDetector(
                        onTap: widget.onSuffixTap,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 14),
                          child: widget.suffixIcon,
                        ),
                      )
                    : null,
            suffixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: BorderSide(color: AppColors.backgroundDark, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: BorderSide(color: AppColors.backgroundDark, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: const BorderSide(color: AppColors.error, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: const BorderSide(color: AppColors.error, width: 2),
            ),
            counterText: '',
            errorStyle: const TextStyle(
              fontSize: 12,
              fontFamily: 'Poppins',
              color: AppColors.error,
            ),
          ),
        ),
      ],
    );
  }
}

/// Search field variant
class SearchTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final VoidCallback? onClear;
  final bool autofocus;

  const SearchTextField({
    super.key,
    this.controller,
    this.hint = 'Search food, restaurants...',
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: const TextStyle(
        fontSize: 15,
        fontFamily: 'Poppins',
        color: AppColors.primaryLight,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: 14,
          fontFamily: 'Poppins',
          color: AppColors.textSecondaryDark.withOpacity(0.6),
        ),
        filled: true,
        fillColor: AppColors.surfaceDark,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        prefixIcon: const Padding(
          padding: EdgeInsets.only(left: 14, right: 10),
          child: Icon(Icons.search_rounded,
              color: AppColors.textSecondaryDark, size: 22),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: onClear != null && (controller?.text.isNotEmpty ?? false)
            ? GestureDetector(
                onTap: onClear,
                child: const Padding(
                  padding: EdgeInsets.only(right: 14),
                  child: Icon(Icons.close_rounded,
                      color: AppColors.textSecondaryDark, size: 20),
                ),
              )
            : null,
        suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide:
              const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }
}

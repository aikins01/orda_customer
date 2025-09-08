import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:orda_customer/utils/constants.dart';
import 'package:orda_customer/models/country.dart';

enum OrdaTextFieldType { regular, phone, otp, email, name }

class OrdaTextfield extends StatefulWidget {
  final String hintText;
  final String? prefixIconPath;
  final Widget? suffixIcon;
  final TextInputType keyboardType;
  final bool obscureText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  final bool? isTextArea;
  final TextInputAction? textInputAction;
  final int? maxLength;
  final bool centerText;
  final String? value;
  final String? error;
  final String? prefixText;
  final OrdaTextFieldType fieldType;
  final Country? selectedCountry;
  final VoidCallback? onCountryTap;
  final VoidCallback? onSubmitted;
  final IconData? prefixIcon;
  final Color? prefixIconColor;
  final FocusNode? focusNode;
  final Color? backgroundColor;
  final Function(String)? onPaste;

  const OrdaTextfield({
    super.key,
    required this.hintText,
    this.prefixIconPath,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.controller,
    this.onChanged,
    this.validator,
    this.enabled = true,
    this.isTextArea = false,
    this.textInputAction,
    this.maxLength,
    this.centerText = false,
    this.value,
    this.error,
    this.prefixText,
    this.fieldType = OrdaTextFieldType.regular,
    this.selectedCountry,
    this.onCountryTap,
    this.onSubmitted,
    this.prefixIcon,
    this.prefixIconColor,
    this.focusNode,
    this.backgroundColor,
    this.onPaste,
  });

  @override
  State<OrdaTextfield> createState() => _OrdaTextfieldState();
}

class _OrdaTextfieldState extends State<OrdaTextfield> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        widget.controller ?? TextEditingController(text: widget.value);
    
    // add paste detection for OTP fields
    if (widget.fieldType == OrdaTextFieldType.otp && widget.onPaste != null) {
      _controller.addListener(_handleTextChange);
    }
  }

  void _handleTextChange() {
    final text = _controller.text;
    if (text.length > 1 && widget.onPaste != null) {
      // paste detected, clear the field and call onPaste
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _controller.clear();
        widget.onPaste!(text);
      });
    }
  }

  @override
  void dispose() {
    if (widget.fieldType == OrdaTextFieldType.otp && widget.onPaste != null) {
      _controller.removeListener(_handleTextChange);
    }
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(OrdaTextfield oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value && widget.value != _controller.text) {
      _controller.text = widget.value ?? '';
    }
  }

  String _cleanPhoneNumber(String input) {
    String cleaned = input.replaceAll(RegExp(r'[^\d]'), '');
    if (cleaned.startsWith('233')) {
      cleaned = '0${cleaned.substring(3)}';
    }
    if (cleaned.length > 10) {
      cleaned = cleaned.substring(0, 10);
    }
    return cleaned;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.fieldType == OrdaTextFieldType.phone &&
        widget.selectedCountry != null) {
      return _buildPhoneField(context);
    }

    if (widget.fieldType == OrdaTextFieldType.otp) {
      return _buildOtpField(context);
    }

    return _buildRegularField(context);
  }

  Widget _buildPhoneField(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ordaPrimary, width: 2),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: widget.onCountryTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.selectedCountry!.flag,
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '+${widget.selectedCountry!.dialCode}',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: 1,
            height: 24,
            color: Colors.grey.withValues(alpha: 0.3),
          ),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: widget.focusNode,
              keyboardType: TextInputType.phone,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF1A1A1A),
              ),
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
                fillColor: Colors.transparent,
                filled: true,
                border: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted != null
                  ? (_) => widget.onSubmitted!()
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpField(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _controller.text.isNotEmpty
              ? ordaPrimary
              : Colors.grey.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: TextField(
        controller: _controller,
        focusNode: widget.focusNode,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF1A1A1A),
        ),
        decoration: const InputDecoration(
          border: InputBorder.none,
          focusedBorder: InputBorder.none,
          enabledBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          counterText: '',
          fillColor: Colors.transparent,
          filled: false,
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: (value) {
          // handle multi-digit paste for OTP fields
          if (widget.fieldType == OrdaTextFieldType.otp && 
              value.length > 1 && 
              widget.onPaste != null) {
            widget.onPaste!(value);
            return;
          }
          widget.onChanged?.call(value);
        },
      ),
    );
  }

  Widget _buildRegularField(BuildContext context) {
    return TextFormField(
      focusNode: widget.focusNode,
      maxLength:
          widget.maxLength ??
          (widget.keyboardType == TextInputType.phone ? 10 : null),
      textInputAction: widget.textInputAction,
      maxLines: widget.isTextArea! ? 4 : 1,
      cursorOpacityAnimates: false,
      controller: _controller,
      textCapitalization: widget.isTextArea!
          ? TextCapitalization.sentences
          : (widget.fieldType == OrdaTextFieldType.name
                ? TextCapitalization.words
                : TextCapitalization.none),
      enabled: widget.enabled,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      onChanged: (value) {
        if (widget.keyboardType == TextInputType.phone) {
          final cleaned = _cleanPhoneNumber(value);
          if (cleaned != value) {
            _controller.value = TextEditingValue(
              text: cleaned,
              selection: TextSelection.collapsed(offset: cleaned.length),
            );
          }
        }
        if (widget.onChanged != null) {
          widget.onChanged!(value);
        }
      },
      onFieldSubmitted: widget.onSubmitted != null
          ? (_) => widget.onSubmitted!()
          : null,
      validator: widget.validator,
      cursorColor: ordaPrimary,
      style: GoogleFonts.poppins(fontSize: 16),
      inputFormatters: widget.keyboardType == TextInputType.phone
          ? [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
              LengthLimitingTextInputFormatter(10),
            ]
          : null,
      textAlign: widget.centerText ? TextAlign.center : TextAlign.start,
      decoration: InputDecoration(
        counterText: '',
        fillColor: widget.backgroundColor ?? Colors.white,
        filled: true,
        hintText: widget.hintText,
        hintStyle: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600]),
        errorText: widget.error,
        prefixText: widget.prefixText,
        prefixStyle: GoogleFonts.poppins(fontSize: 16, color: Colors.black),
        prefixIcon: _buildPrefixIcon(),
        suffixIcon: widget.suffixIcon,
        prefixIconConstraints: const BoxConstraints(
          minWidth: 20,
          minHeight: 20,
        ),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 20,
          minHeight: 20,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ordaPrimary),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ordaPrimary),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ordaPrimary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
      ),
    );
  }

  Widget? _buildPrefixIcon() {
    if (widget.prefixIcon != null) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Icon(
          widget.prefixIcon,
          color: widget.prefixIconColor ?? ordaPrimary,
          size: 20,
        ),
      );
    }

    if (widget.prefixIconPath != null) {
      return Padding(
        padding: const EdgeInsets.all(18.0),
        child: Center(
          child: SvgPicture.asset(
            widget.prefixIconPath!,
            height: 20,
            width: 20,
          ),
        ),
      );
    }

    return null;
  }
}

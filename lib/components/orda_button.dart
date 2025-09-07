import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:orda_customer/utils/constants.dart';
import 'package:orda_customer/components/orda_loading_indicator.dart';

enum OrdaButtonVariant { primary, secondary, outline, ghost }

enum OrdaButtonSize { sm, md, lg, icon }

class OrdaButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final OrdaButtonVariant variant;
  final OrdaButtonSize size;
  final bool isLoading;
  final bool isDisabled;
  final double? width;
  final bool isFullWidth;
  const OrdaButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.variant = OrdaButtonVariant.primary,
    this.size = OrdaButtonSize.md,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
    this.isFullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final textColor = variant == OrdaButtonVariant.secondary
        ? (isDarkMode ? Colors.white : Colors.black)
        : null;

    return Theme(
      data: Theme.of(context).copyWith(
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(
            foregroundColor: WidgetStateProperty.all(textColor),
          ),
        ),
      ),
      child: SizedBox(
        width: _getWidth(context),
        child: ElevatedButton(
          onPressed: (isDisabled || isLoading) ? null : onPressed,
          style: _getButtonStyle(context),
          child: DefaultTextStyle(
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: (isDisabled || isLoading) ? Colors.grey.shade400 : textColor,
            ),
            child: _buildChildWithLoading(),
          ),
        ),
      ),
    );
  }

  double? _getWidth(BuildContext context) {
    if (isFullWidth) {
      return double.infinity;
    } else if (width != null) {
      return width;
    } else if (size == OrdaButtonSize.icon) {
      return 35;
    }
    return null;
  }

  ButtonStyle _getButtonStyle(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
        if (states.contains(WidgetState.disabled) || isLoading) {
          return variant == OrdaButtonVariant.primary 
              ? Colors.grey 
              : (isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200);
        }
        switch (variant) {
          case OrdaButtonVariant.primary:
            return ordaPrimary;
          case OrdaButtonVariant.secondary:
            return ordaAccent;
          case OrdaButtonVariant.outline:
            return Colors.white;
          case OrdaButtonVariant.ghost:
            return Colors.transparent;
        }
      }),
      foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
        if (states.contains(WidgetState.disabled)) {
          return Colors.grey.shade400;
        }
        switch (variant) {
          case OrdaButtonVariant.primary:
            return Colors.white;
          case OrdaButtonVariant.secondary:
            return Colors.black;
          case OrdaButtonVariant.outline:
            return Colors.black;
          case OrdaButtonVariant.ghost:
            return ordaPrimary;
        }
      }),
      overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
        return Colors.transparent;
      }),
      side: WidgetStateProperty.resolveWith<BorderSide>((states) {
        if (variant == OrdaButtonVariant.outline) {
          return BorderSide(color: Colors.grey[400]!);
        }
        return BorderSide.none;
      }),
      padding: WidgetStateProperty.resolveWith<EdgeInsetsGeometry>((states) {
        switch (size) {
          case OrdaButtonSize.sm:
            return const EdgeInsets.symmetric(horizontal: 8, vertical: 8);
          case OrdaButtonSize.md:
            return const EdgeInsets.symmetric(horizontal: 24, vertical: 12);
          case OrdaButtonSize.lg:
            return const EdgeInsets.symmetric(horizontal: 24, vertical: 12);
          case OrdaButtonSize.icon:
            return const EdgeInsets.all(8);
        }
      }),
      shape: WidgetStateProperty.all<RoundedRectangleBorder>(
        RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(size == OrdaButtonSize.icon ? 100 : 16),
        ),
      ),
      minimumSize: WidgetStateProperty.resolveWith<Size>((states) {
        switch (size) {
          case OrdaButtonSize.sm:
            return const Size(0, 40);
          case OrdaButtonSize.md:
            return const Size(0, 48);
          case OrdaButtonSize.lg:
            return const Size(0, 56);
          case OrdaButtonSize.icon:
            return const Size(35, 35);
        }
      }),
    );
  }

  Widget _buildChildWithLoading() {
    if (isLoading) {
      return OrdaLoadingIndicator(
        size: 20,
        strokeWidth: 3,
        color: variant == OrdaButtonVariant.primary
            ? Colors.white
            : ordaPrimary,
      );
    }
    return child;
  }
}
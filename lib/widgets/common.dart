
import 'package:flutter/material.dart';
import '../theme.dart';

// --------------------------------------------------
// Expo Logo
// --------------------------------------------------

class ExpoLogo extends StatelessWidget {
  final bool light;

  const ExpoLogo({super.key, this.light = false});

  static const String _logoUrl =
      'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/f35514fed1654a82997e5b1e68faebf2?v=2d21e56f';

  Widget _fallbackLogo() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'EXPO 2030',
          style: TextStyle(
            color: light ? Colors.white : AppColors.ink,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.4,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          'RIYADH',
          style: TextStyle(
            color: light ? AppColors.gold : AppColors.gold,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 4,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
      return SizedBox(
        width: 150,
        child: Image.asset(
          'assets/images/expo-logo-white.png',
          fit: BoxFit.contain,
          alignment: Alignment.centerLeft,
          errorBuilder: (context, error, stackTrace) {
            return Align(
              alignment: Alignment.centerLeft,
              child: _fallbackLogo(),
            );
          },
        ),
      );
    }
  }


// --------------------------------------------------
// Back Button
// --------------------------------------------------

class BackCircle extends StatelessWidget {
  const BackCircle({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: () => Navigator.maybePop(context),
        customBorder: const CircleBorder(),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.line),
          ),
          child: const Icon(
            Icons.chevron_left_rounded,
            color: AppColors.ink,
            size: 25,
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// Primary Button
// --------------------------------------------------

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool light;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.light = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = light ? AppColors.cream : AppColors.dark;
    final fg = light ? AppColors.dark : Colors.white;

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: bg.withValues(alpha: 0.6),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        child: loading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: fg,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const Icon(Icons.arrow_forward_rounded, size: 19),
                ],
              ),
      ),
    );
  }
}

// --------------------------------------------------
// Expo Text Field
// --------------------------------------------------

class ExpoTextField extends StatefulWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType keyboard;
  final String? Function(String?)? validator;

  const ExpoTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.keyboard = TextInputType.text,
    this.validator,
  });

  @override
  State<ExpoTextField> createState() => _ExpoTextFieldState();
}

class _ExpoTextFieldState extends State<ExpoTextField> {
  late bool _hidden = widget.obscure;

  OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          obscureText: _hidden,
          keyboardType: widget.keyboard,
          validator: widget.validator,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: const TextStyle(
              color: AppColors.muted,
              fontSize: 14,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            enabledBorder: _border(AppColors.line),
            focusedBorder: _border(AppColors.gold, 1.5),
            errorBorder: _border(Colors.red.shade400),
            focusedErrorBorder: _border(Colors.red.shade400, 1.5),
            suffixIcon: widget.obscure
                ? IconButton(
                    icon: Icon(
                      _hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() => _hidden = !_hidden);
                    },
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

// --------------------------------------------------
// Event Image
// --------------------------------------------------

class EventArt extends StatelessWidget {
  final double? height;
  final double? width;
  final double radius;
  final Widget? child;
  final String? imageAsset;

  const EventArt({
    super.key,
    this.height,
    this.width,
    this.radius = 0,
    this.child,
    this.imageAsset,
  });

  Widget _fallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE8C995),
            Color(0xFFB7A184),
            Color(0xFF657E76),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.auto_awesome_rounded,
          size: 65,
          color: Colors.white.withValues(alpha: 0.35),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: width,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imageAsset != null && imageAsset!.isNotEmpty)
              imageAsset!.startsWith('http')
                  ? Image.network(
                      imageAsset!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _fallback(),
                    )
                  : Image.asset(
                      imageAsset!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _fallback(),
                    )
            else
              _fallback(),
            if (child != null) Positioned.fill(child: child!),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// Message
// --------------------------------------------------

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
}

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme.dart';

class ExpoLogo extends StatelessWidget {
  final bool light;
  const ExpoLogo({super.key, this.light = false});

  @override
  Widget build(BuildContext context) {
    final titleColor = light ? Colors.white : AppColors.dark;
    final accentColor = light ? AppColors.mint : AppColors.green;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: light ? Colors.white.withValues(alpha: 0.10) : AppColors.mint,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: light
                  ? Colors.white.withValues(alpha: 0.18)
                  : AppColors.green.withValues(alpha: 0.12),
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.eco_rounded, size: 31, color: accentColor),
              Positioned(
                top: 7,
                right: 8,
                child: Icon(Icons.auto_awesome, size: 10, color: accentColor),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('EXPO 2030',
                style: TextStyle(
                  color: titleColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  letterSpacing: 1.1,
                  height: 1.05,
                )),
            const SizedBox(height: 3),
            Text('RIYADH',
                style: TextStyle(
                  color: accentColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 10,
                  letterSpacing: 2.8,
                  height: 1.1,
                )),
            const SizedBox(height: 3),
            Text('FORESIGHT FOR TOMORROW',
                style: TextStyle(
                  color: light ? Colors.white70 : AppColors.muted,
                  fontWeight: FontWeight.w600,
                  fontSize: 7,
                  letterSpacing: 0.7,
                )),
          ],
        ),
      ],
    );
  }
}

class BackCircle extends StatelessWidget {
  const BackCircle({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.maybePop(context),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.line),
        ),
        child: const Icon(Icons.chevron_left, color: AppColors.ink),
      ),
    );
  }
}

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
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: bg.withValues(alpha: 0.6),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(horizontal: 18),
        ),
        child: loading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: fg))
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15)),
                  const Icon(Icons.arrow_forward, size: 18),
                ],
              ),
      ),
    );
  }
}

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

  OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c, width: w),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label,
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ink)),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          obscureText: _hidden,
          keyboardType: widget.keyboard,
          validator: widget.validator,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: const TextStyle(color: AppColors.muted, fontSize: 14),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            enabledBorder: _border(AppColors.line),
            focusedBorder: _border(AppColors.green, 1.5),
            errorBorder: _border(Colors.red.shade400),
            focusedErrorBorder: _border(Colors.red.shade400, 1.5),
            suffixIcon: widget.obscure
                ? IconButton(
                    icon: Icon(
                        _hidden
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// Displays a bundled event illustration, with a green fallback if no asset is set.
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

  Widget _fallback() => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE8B96A),
              Color(0xFF3E8F5A),
              Color(0xFF064E2B),
            ],
          ),
        ),
        child: Center(
          child: Icon(Icons.eco_rounded,
              size: 72, color: Colors.white.withValues(alpha: 0.18)),
        ),
      );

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
              SvgPicture.asset(
                imageAsset!,
                fit: BoxFit.cover,
                placeholderBuilder: (_) => _fallback(),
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

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

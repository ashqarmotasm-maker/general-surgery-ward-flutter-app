import 'package:flutter/material.dart';

// Global Night-Shift Dark Mode toggle
final ValueNotifier<bool> darkModeNotifier = ValueNotifier<bool>(false);
bool get _isDark => darkModeNotifier.value;

// Dynamic theme-aware color palette (crisp contrast in both Light & Dark modes)
Color get kBg => _isDark ? const Color(0xFF0B1320) : const Color(0xFFEFF6FD);
Color get kCardBg => _isDark ? const Color(0xFF142033) : Colors.white;
Color get kNavy => _isDark ? const Color(0xFFD8E4F2) : const Color(0xFF061B4E);
const kBlue = Color(0xFF0076B0);
const kBlueDark = Color(0xFF1F6E94);
const kTeal = Color(0xFF009B9E);
Color get kText => _isDark ? const Color(0xFFC5D4E6) : const Color(0xFF10203B);
Color get kMuted => _isDark ? const Color(0xFF8398B0) : const Color(0xFF5D6F82);
Color get kLine => _isDark ? const Color(0xFF253650) : const Color(0xFFE4EEF6);
Color get kInputFill => _isDark ? const Color(0xFF1C2C44) : const Color(0xFFEEF5FA);
Color get kInputBorder => _isDark ? const Color(0xFF354D6E) : const Color(0xFF6B8A9E);
Color get kSoftBlue => _isDark ? const Color(0xFF13334C) : const Color(0xFFE5F4FA);
Color get kSoftGreen => _isDark ? const Color(0xFF113527) : const Color(0xFFE2F6EC);
const kGreen = Color(0xFF17A55D);
Color get kSoftRed => _isDark ? const Color(0xFF3A1A22) : const Color(0xFFFDEEEE);
const kRed = Color(0xFFE04B4B);
Color get kSoftAmber => _isDark ? const Color(0xFF352814) : const Color(0xFFFFF4DC);
const kAmber = Color(0xFFE59722);
const kAmberText = Color(0xFFE59722);

const kPrimaryGradient = LinearGradient(
  colors: [Color(0xFF0077B5), Color(0xFF216D93)],
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
);

const kAdmitGradient = LinearGradient(
  colors: [Color(0xFF0077B5), Color(0xFF009B9E)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

List<BoxShadow> get kCardShadow => [
  BoxShadow(
    color: _isDark
        ? const Color(0xFF030712).withValues(alpha: 0.40)
        : const Color(0xFF061B4E).withValues(alpha: 0.06),
    blurRadius: 18,
    offset: const Offset(0, 6),
  ),
];

List<BoxShadow> get kSmallShadow => [
  BoxShadow(
    color: _isDark
        ? const Color(0xFF030712).withValues(alpha: 0.32)
        : const Color(0xFF061B4E).withValues(alpha: 0.06),
    blurRadius: 10,
    offset: const Offset(0, 3),
  ),
];

class CardBox extends StatelessWidget {
  CardBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.only(bottom: 12),
    this.color = Colors.white,
    this.radius = 20,
    this.border,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color color;
  final double radius;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = (color == Colors.white && isDark)
        ? const Color(0xFF162236)
        : color;
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        border: border ??
            (isDark
                ? Border.all(color: Colors.white.withValues(alpha: 0.08))
                : null),
        boxShadow: isDark ? null : kCardShadow,
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: isDark ? Colors.white : kText),
        child: child,
      ),
    );
  }
}

class BackSquareButton extends StatelessWidget {
  BackSquareButton({
    super.key,
    this.icon = Icons.arrow_back_rounded,
    this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap ?? () => Navigator.maybePop(context),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF162236) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: isDark ? null : kSmallShadow,
        ),
        child: Icon(
          icon,
          color: isDark ? Colors.white : kNavy,
          size: 20,
        ),
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leadingIcon = Icons.arrow_back_rounded,
    this.onBack,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final IconData leadingIcon;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          BackSquareButton(icon: leadingIcon, onTap: onBack),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : kNavy,
                    height: 1.15,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: isDark ? Colors.white70 : kMuted,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class PrimaryGradientButton extends StatelessWidget {
  const PrimaryGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.disabled = false,
    this.height = 54,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool disabled;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: disabled ? 0.45 : 1.0,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: kPrimaryGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: disabled
              ? null
              : [
                  BoxShadow(
                    color: kBlue.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: disabled ? null : onPressed,
            borderRadius: BorderRadius.circular(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (icon != null) ...[
                  SizedBox(width: 12),
                  Icon(icon, color: Colors.white, size: 20),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PillBadge extends StatelessWidget {
  PillBadge({
    super.key,
    required this.label,
    this.bg,
    this.fg = kBlue,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  });

  final String label;
  final Color? bg;
  final Color fg;
  final IconData? icon;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg ?? kSoftBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class OfflineBanner extends StatelessWidget {
  OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: kSoftAmber,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, color: kAmberText, size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Offline. Your work is saved on this device and will sync by itself.',
              style: TextStyle(
                color: kAmberText,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CustomSwitch extends StatelessWidget {
  const CustomSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 52,
        height: 30,
        padding: EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? kBlue : const Color(0xFFD5E6F0),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: value ? kBlue : kInputBorder,
            width: 1.5,
          ),
        ),
        child: Align(
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 21,
            height: 21,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

class AppInputField extends StatelessWidget {
  const AppInputField({
    super.key,
    this.controller,
    this.hint,
    this.obscure = false,
    this.maxLines = 1,
    this.keyboardType,
    this.onChanged,
  });

  final TextEditingController? controller;
  final String? hint;
  final bool obscure;
  final int maxLines;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: controller,
      obscureText: obscure,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: TextStyle(fontSize: 15.5, color: isDark ? Colors.white : kText),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: isDark ? Colors.white54 : kMuted,
          fontSize: 15,
        ),
        filled: true,
        fillColor: isDark ? const Color(0xFF1E2D45) : kInputFill,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? Colors.white24 : kInputBorder,
            width: 1.4,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: kBlue, width: 1.8),
        ),
      ),
    );
  }
}

class WardMark extends StatelessWidget {
  const WardMark({super.key, this.width = 96, this.height = 72});
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _WardMarkPainter(),
    );
  }
}

class _WardMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final grad = const LinearGradient(
      colors: [Color(0xFF061B4E), Color(0xFF0077B5), Color(0xFF00A89D)],
      begin: Alignment.bottomLeft,
      end: Alignment.topRight,
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final stroke = Paint()
      ..shader = grad
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Scalpel blade + handle curving smoothly into an upward-right arrow
    final path = Path()
      ..moveTo(w * 0.08, h * 0.88)
      ..lineTo(w * 0.24, h * 0.88)
      ..quadraticBezierTo(w * 0.36, h * 0.82, w * 0.44, h * 0.65)
      ..quadraticBezierTo(w * 0.54, h * 0.45, w * 0.60, h * 0.30)
      ..quadraticBezierTo(w * 0.68, h * 0.16, w * 0.90, h * 0.16);
    canvas.drawPath(path, stroke);

    // Top edge of scalpel blade
    final bladeTop = Path()
      ..moveTo(w * 0.08, h * 0.88)
      ..lineTo(w * 0.56, h * 0.36);
    canvas.drawPath(bladeTop, stroke);

    // Inner blade detail line
    final inner = Path()
      ..moveTo(w * 0.20, h * 0.80)
      ..lineTo(w * 0.38, h * 0.62);
    canvas.drawPath(
      inner,
      Paint()
        ..shader = grad
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.032
        ..strokeCap = StrokeCap.round,
    );

    // Arrowhead
    final arrow = Path()
      ..moveTo(w * 0.78, h * 0.06)
      ..lineTo(w * 0.92, h * 0.16)
      ..lineTo(w * 0.79, h * 0.27);
    canvas.drawPath(arrow, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/utils/redaction.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

const double kMinTapTarget = 44;

bool isCompactWidth(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 768;

String friendlyErrorMessage(Object error) {
  final raw = redactSensitiveText(error.toString()).trim();
  final text = raw.isEmpty ? 'Unknown error' : raw;
  final lower = text.toLowerCase();

  if (error is TimeoutException || lower.contains('timed out')) {
    return 'Network timeout, please retry.';
  }
  if (error.runtimeType.toString().contains('SocketException') ||
      lower.contains('failed host lookup') ||
      lower.contains('connection refused') ||
      lower.contains('network is unreachable')) {
    return 'Network unavailable, check your connection.';
  }

  final code = RegExp(r'(?:http\s*|status\s*)(\d{3})', caseSensitive: false)
      .firstMatch(text)
      ?.group(1);
  switch (code) {
    case '401':
      return 'Session expired, please login again.';
    case '403':
      return 'Permission denied.';
    case '404':
      return 'Resource not found.';
    case '500':
    case '502':
    case '503':
    case '504':
      return 'Server is unavailable, please retry later.';
  }
  return text;
}

void showAppToast(
  BuildContext context,
  String message, {
  bool error = false,
  Duration duration = const Duration(seconds: 2),
  SnackBarAction? action,
}) {
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      duration: duration,
      action: action,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      backgroundColor:
          error ? const Color(0xFFFF3B30) : const Color(0xE62C2C2E),
      content: Text(message, maxLines: 2, overflow: TextOverflow.ellipsis),
    ),
  );
}

Future<T?> showAdaptivePanel<T>({
  required BuildContext context,
  required Widget child,
  Color barrierColor = Colors.black26,
  bool barrierDismissible = true,
  String barrierLabel = 'panel',
}) {
  final compact = isCompactWidth(context);
  if (compact) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (ctx) {
        final insets = MediaQuery.of(ctx).viewInsets;
        return AnimatedPadding(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(bottom: insets.bottom),
          child: FractionallySizedBox(
            heightFactor: 0.96,
            child: child,
          ),
        );
      },
    );
  }

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    barrierColor: barrierColor,
    transitionDuration: Duration.zero,
    pageBuilder: (ctx, _, __) => Center(child: child),
  );
}

/// iOS-like glass UI kit (minimal animation, focus on consistency)
class AppThemePalette {
  final Brightness brightness;
  final Color seed;
  final Color bg;
  final Color text;
  final Color subtext;
  final Color glass;
  final Color glassBorder;
  final Color divider;
  final Color chipBackground;
  final Color buttonBackground;
  final Color control;
  final Color controlBorder;
  final Color appBarTint;
  final Color appBarDivider;
  final Color selectionBar;
  final Color shadow;
  final Color placeholder;
  final Color skeletonBorder;
  final Color splash;
  final Color highlight;
  final List<Color> backgroundGradient;
  final List<Color> skeletonGradient;
  final SystemUiOverlayStyle statusBarStyle;

  const AppThemePalette({
    required this.brightness,
    required this.seed,
    required this.bg,
    required this.text,
    required this.subtext,
    required this.glass,
    required this.glassBorder,
    required this.divider,
    required this.chipBackground,
    required this.buttonBackground,
    required this.control,
    required this.controlBorder,
    required this.appBarTint,
    required this.appBarDivider,
    required this.selectionBar,
    required this.shadow,
    required this.placeholder,
    required this.skeletonBorder,
    required this.splash,
    required this.highlight,
    required this.backgroundGradient,
    required this.skeletonGradient,
    required this.statusBarStyle,
  });

  bool get isDark => brightness == Brightness.dark;
}

class AppThemePalettes {
  static const AppThemePalette glacierLight = AppThemePalette(
    brightness: Brightness.light,
    // Apple system palette: grouped gray canvas, white cards, system blue.
    seed: Color(0xFF007AFF),
    bg: Color(0xFFF2F2F7),
    text: Color(0xFF1C1C1E),
    subtext: Color(0xFF8E8E93),
    glass: Color(0xFFFFFFFF),
    glassBorder: Color(0x0F000000),
    divider: Color(0x1F3C3C43),
    chipBackground: Color(0xFFE5E5EA),
    buttonBackground: Color(0xFFE5E5EA),
    control: Color(0xFFFFFFFF),
    controlBorder: Color(0x143C3C43),
    appBarTint: Color(0xFFF2F2F7),
    appBarDivider: Color(0x1F3C3C43),
    selectionBar: Color(0xF2FFFFFF),
    shadow: Color(0x0F000000),
    placeholder: Color(0xFFE9E9EE),
    skeletonBorder: Color(0x00FFFFFF),
    splash: Color(0x0F000000),
    highlight: Color(0x08000000),
    backgroundGradient: <Color>[
      Color(0xFFF2F2F7),
      Color(0xFFF2F2F7),
      Color(0xFFF2F2F7),
    ],
    skeletonGradient: <Color>[
      Color(0xFFE5E5EA),
      Color(0xFFEFEFF4),
    ],
    statusBarStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  static const AppThemePalette glacierDark = AppThemePalette(
    brightness: Brightness.dark,
    seed: Color(0xFF0A84FF),
    bg: Color(0xFF000000),
    text: Color(0xFFFFFFFF),
    subtext: Color(0xFF98989F),
    glass: Color(0xFF1C1C1E),
    glassBorder: Color(0x14FFFFFF),
    divider: Color(0x59545458),
    chipBackground: Color(0xFF2C2C2E),
    buttonBackground: Color(0xFF2C2C2E),
    control: Color(0xFF1C1C1E),
    controlBorder: Color(0x1FFFFFFF),
    appBarTint: Color(0xFF000000),
    appBarDivider: Color(0x59545458),
    selectionBar: Color(0xF21C1C1E),
    shadow: Color(0x4D000000),
    placeholder: Color(0xFF2C2C2E),
    skeletonBorder: Color(0x00FFFFFF),
    splash: Color(0x14FFFFFF),
    highlight: Color(0x08FFFFFF),
    backgroundGradient: <Color>[
      Color(0xFF000000),
      Color(0xFF000000),
      Color(0xFF000000),
    ],
    skeletonGradient: <Color>[
      Color(0xFF1C1C1E),
      Color(0xFF2C2C2E),
    ],
    statusBarStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );
}

class AppThemeColors {
  static bool dark = false;

  static AppThemePalette get palette =>
      dark ? AppThemePalettes.glacierDark : AppThemePalettes.glacierLight;
  static Color get seed => palette.seed;
  static Color get bg => palette.bg;
  static Color get text => palette.text;
  static Color get subtext => palette.subtext;
  static Color get glass => palette.glass;
  static Color get glassBorder => palette.glassBorder;
  static Color get divider => palette.divider;
  static Color get chipBackground => palette.chipBackground;
  static Color get buttonBackground => palette.buttonBackground;
  static Color get control => palette.control;
  static Color get controlBorder => palette.controlBorder;
  static Color get appBarTint => palette.appBarTint;
  static Color get appBarDivider => palette.appBarDivider;
  static Color get selectionBar => palette.selectionBar;
  static Color get shadow => palette.shadow;
  static Color get placeholder => palette.placeholder;
  static Color get skeletonBorder => palette.skeletonBorder;
  static Color get splash => palette.splash;
  static Color get highlight => palette.highlight;
  static List<Color> get backgroundGradient => palette.backgroundGradient;
  static List<Color> get skeletonGradient => palette.skeletonGradient;
  static SystemUiOverlayStyle get statusBarStyle => palette.statusBarStyle;
}

class AppTheme {
  static ThemeData light() {
    return _build(Brightness.light);
  }

  static ThemeData dark() {
    return _build(Brightness.dark);
  }

  static ThemeData _build(Brightness brightness) {
    final palette = brightness == Brightness.dark
        ? AppThemePalettes.glacierDark
        : AppThemePalettes.glacierLight;
    final scheme = ColorScheme.fromSeed(
      seedColor: palette.seed,
      brightness: brightness,
    ).copyWith(
      primary: palette.seed,
      onPrimary: Colors.white,
      surface: palette.bg,
      surfaceTint: Colors.transparent,
      error: palette.isDark ? const Color(0xFFFF453A) : const Color(0xFFFF3B30),
    );

    final baseBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return ThemeData(
      useMaterial3: true,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.bg,
      dividerColor: palette.divider,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFF34C759);
          }
          return palette.isDark
              ? const Color(0xFF39393D)
              : const Color(0xFFE9E9EA);
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 4,
        activeTrackColor: scheme.primary,
        inactiveTrackColor:
            palette.isDark ? const Color(0xFF39393D) : const Color(0xFFD1D1D6),
        thumbColor: Colors.white,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
        valueIndicatorColor:
            palette.isDark ? const Color(0xFF2C2C2E) : const Color(0xFF3A3A3C),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.bg,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.isDark ? const Color(0xFF2C2C2E) : Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        highlightElevation: 3,
        extendedTextStyle:
            const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStateProperty.all(
            palette.isDark ? const Color(0xFF2C2C2E) : Colors.white,
          ),
          surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: palette.text,
        ),
        iconTheme: IconThemeData(color: palette.text),
      ),
      textTheme: TextTheme(
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: palette.text,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: palette.text,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          height: 1.3,
          color: palette.text,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          height: 1.3,
          color: palette.text,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          height: 1.3,
          color: palette.subtext,
        ),
        labelLarge: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.glass,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor:
            palette.isDark ? const Color(0xFF1C1C1E) : Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.glass,
        border: baseBorder,
        enabledBorder: baseBorder,
        focusedBorder: baseBorder.copyWith(
          borderSide: BorderSide(
              color: scheme.primary.withValues(alpha: 0.7), width: 1.2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize:
              WidgetStateProperty.all(const Size(kMinTapTarget, kMinTapTarget)),
          fixedSize:
              WidgetStateProperty.all(const Size(kMinTapTarget, kMinTapTarget)),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize:
              WidgetStateProperty.all(const Size(kMinTapTarget, kMinTapTarget)),
          shape: WidgetStateProperty.all(buttonShape),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize:
              WidgetStateProperty.all(const Size(kMinTapTarget, kMinTapTarget)),
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          shape: WidgetStateProperty.all(buttonShape),
          textStyle: WidgetStateProperty.all(
            const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize:
              WidgetStateProperty.all(const Size(kMinTapTarget, kMinTapTarget)),
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          shape: WidgetStateProperty.all(buttonShape),
          side: WidgetStateProperty.all(
            BorderSide(color: palette.text.withValues(alpha: 0.16)),
          ),
          textStyle: WidgetStateProperty.all(
            const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        minVerticalPadding: 8,
        iconColor: palette.text,
        textColor: palette.text,
      ),
      tabBarTheme: TabBarThemeData(
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        unselectedLabelStyle:
            const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: palette.glass,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: palette.glassBorder),
        ),
      ),
    );
  }
}

class AppLoadingState extends StatelessWidget {
  final String message;
  final int skeletonRows;
  const AppLoadingState({
    super.key,
    this.message = 'Loading...',
    this.skeletonRows = 5,
  });

  @override
  Widget build(BuildContext context) {
    return AppViewport(
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          for (var i = 0; i < skeletonRows; i++) ...[
            const _SkeletonBlock(height: 72),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 8),
          Center(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class AppEmptyState extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  const AppEmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).hintColor),
            const SizedBox(height: 10),
            Text(title, textAlign: TextAlign.center),
            if ((subtitle ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 12),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class AppErrorState extends StatelessWidget {
  final String title;
  final String? details;
  final VoidCallback? onRetry;
  const AppErrorState({
    super.key,
    this.title = 'Load failed',
    this.details,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                size: 46, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 10),
            Text(title, textAlign: TextAlign.center),
            if ((details ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                details!,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AppViewport extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const AppViewport({
    super.key,
    required this.child,
    this.maxWidth = 1200,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  final double height;
  const _SkeletonBlock({required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppThemeColors.skeletonGradient,
        ),
      ),
    );
  }
}

/// A reusable glass container (blur + translucent surface + subtle border).
class Glass extends StatelessWidget {
  final Widget child;
  final double blur;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Gradient? gradient;
  final Border? border;

  const Glass({
    super.key,
    required this.child,
    this.blur = 18,
    this.radius = 20,
    this.padding,
    this.color,
    this.gradient,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final surfaceColor = color ?? AppThemeColors.glass;
    final b =
        border ?? Border.all(color: AppThemeColors.glassBorder, width: 0.5);

    final surface = Container(
      decoration: BoxDecoration(
        color: gradient == null ? surfaceColor : null,
        gradient: gradient,
        border: b,
      ),
      padding: padding,
      child: child,
    );

    // blur 为 0 时跳过 BackdropFilter，列表中的重复卡片可以避免逐项模糊的开销。
    if (blur <= 0) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: surface,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: surface,
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double blur;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.radius = 20,
    this.blur = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Glass(
      radius: radius,
      blur: blur,
      padding: padding,
      child: child,
    );
  }
}

/// iOS-style navigation bar built on `liquid_glass_widgets`.
///
/// Keeps the original call shape (title / actions / leading / bottom) so pages
/// do not change. The back arrow and trailing actions are turned into glass
/// buttons; a missing leading widget falls back to an automatic back button
/// when the route can pop.
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? title;
  final List<Widget>? actions;
  final Widget? leading;
  final PreferredSizeWidget? bottom;
  final bool centerTitle;
  final double blur;
  final double opacity;
  final Color? tint;

  const GlassAppBar({
    super.key,
    this.title,
    this.actions,
    this.leading,
    this.bottom,
    this.centerTitle = true,
    this.blur = 24,
    this.opacity = 0.72,
    this.tint,
  });

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight + (bottom?.preferredSize.height ?? 0),
      );

  @override
  Widget build(BuildContext context) {
    final bg = (tint ?? AppThemeColors.appBarTint)
        .withValues(alpha: AppThemeColors.dark ? 0.72 : opacity);
    final statusBarStyle = AppThemeColors.statusBarStyle;

    // Glass buttons need a glass layer above them; give the bar its own.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusBarStyle,
      child: SizedBox(
        // Scaffold hands the app bar "preferred height + status bar height".
        height: preferredSize.height + MediaQuery.paddingOf(context).top,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: Container(
                  color: bg,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: AppThemeColors.appBarDivider,
                          width: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            lg.AdaptiveLiquidGlassLayer(
              settings: const lg.LiquidGlassSettings(
                thickness: 22,
                blur: 6,
                refractiveIndex: 1.3,
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    SizedBox(
                      height: kToolbarHeight,
                      child: _GlassBarRow(
                        title: title,
                        leading: leading,
                        actions: actions,
                        centerTitle: centerTitle,
                      ),
                    ),
                    if (bottom != null) bottom!,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassBarRow extends StatelessWidget {
  final Widget? title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool centerTitle;

  const _GlassBarRow({
    required this.title,
    required this.leading,
    required this.actions,
    required this.centerTitle,
  });

  /// Wraps an [IconButton] icon in a glass button, keeping its callback and tooltip.
  Widget _glassify(Widget w) {
    if (w is! IconButton || w.onPressed == null) return w;
    final button = lg.GlassButton(
      icon: w.icon,
      onTap: w.onPressed!,
      width: 40,
      height: 40,
      iconSize: 20,
    );
    final tip = w.tooltip;
    return tip == null ? button : Tooltip(message: tip, child: button);
  }

  @override
  Widget build(BuildContext context) {
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    final lead = leading != null
        ? _glassify(leading!)
        : (canPop
            ? _glassify(IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                tooltip: '返回',
                onPressed: () => Navigator.maybePop(context),
              ))
            : null);
    final trail = <Widget>[
      for (final a in actions ?? const <Widget>[]) _glassify(a),
    ];

    final titleWidget = title == null
        ? const SizedBox.shrink()
        : DefaultTextStyle.merge(
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppThemeColors.text,
            ),
            child: title!,
          );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          SizedBox(width: 44, child: lead),
          Expanded(
            child: Align(
              alignment: centerTitle ? Alignment.center : Alignment.centerLeft,
              child: titleWidget,
            ),
          ),
          for (final t in trail) ...[const SizedBox(width: 6), t],
          if (trail.isEmpty) const SizedBox(width: 44),
        ],
      ),
    );
  }
}

class ControlChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? tint;
  final bool compact;
  final bool iconOnly;

  const ControlChip({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.tint,
    this.compact = false,
    this.iconOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = tint ?? Theme.of(context).colorScheme.primary;
    final bg = selected
        ? c.withValues(alpha: AppThemeColors.dark ? 0.28 : 0.12)
        : AppThemeColors.control;
    final border = selected ? Colors.transparent : AppThemeColors.controlBorder;
    final fg = selected ? c : AppThemeColors.text;

    final chip = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: compact
            ? const EdgeInsets.symmetric(horizontal: 10)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        constraints: iconOnly ? const BoxConstraints(minWidth: 44) : null,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border, width: 0.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: fg),
            if (!iconOnly) ...[
              SizedBox(width: compact ? 5 : 6),
              ConstrainedBox(
                constraints: compact
                    ? const BoxConstraints(maxWidth: 96)
                    : const BoxConstraints(),
                child: Text(
                  label,
                  maxLines: compact ? 1 : null,
                  overflow: compact ? TextOverflow.ellipsis : null,
                  style: TextStyle(
                    color: fg,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    return iconOnly ? Tooltip(message: label, child: chip) : chip;
  }
}

class TopActionMenuItem<T> {
  final T value;
  final IconData icon;
  final String label;

  const TopActionMenuItem({
    required this.value,
    required this.icon,
    required this.label,
  });
}

class TopActionMenu<T> extends StatelessWidget {
  final List<TopActionMenuItem<T>> items;
  final ValueChanged<T> onSelected;
  final String tooltip;

  const TopActionMenu({
    super.key,
    required this.items,
    required this.onSelected,
    this.tooltip = '更多',
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      tooltip: tooltip,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final it in items)
          PopupMenuItem<T>(
            value: it.value,
            child: Row(
              children: [
                Icon(it.icon, size: 18),
                const SizedBox(width: 8),
                Text(it.label),
              ],
            ),
          ),
      ],
      child: Container(
        height: 36,
        width: 36,
        decoration: BoxDecoration(
          color: AppThemeColors.chipBackground,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.more_horiz, size: 20, color: AppThemeColors.text),
      ),
    );
  }
}

class FilterBar extends StatelessWidget {
  static const double height = 52;
  final List<Widget> children;

  const FilterBar({
    super.key,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
        itemBuilder: (_, i) => children[i],
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: children.length,
      ),
    );
  }
}

class SelectionBarAction {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const SelectionBarAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

class SelectionBar extends StatelessWidget {
  final String title;
  final List<SelectionBarAction> actions;

  const SelectionBar({
    super.key,
    required this.title,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: AppThemeColors.selectionBar,
          border: Border(
            top: BorderSide(
              color: AppThemeColors.controlBorder,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: AppThemeColors.shadow,
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppThemeColors.text,
                  ),
                ),
              ),
              for (final a in actions) ...[
                const SizedBox(width: 6),
                FilledButton.tonalIcon(
                  onPressed: a.onTap,
                  icon: Icon(a.icon, size: 18),
                  label: Text(a.label),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Default page padding that looks good with glass cards.
class PagePadding extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const PagePadding({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) => Padding(padding: padding, child: child);
}

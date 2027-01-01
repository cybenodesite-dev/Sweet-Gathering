import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:firebase_core/firebase_core.dart';

import 'data/firebase_repository.dart';
import 'data/repository.dart';
import 'design/seasonal_theme.dart';
import 'screens/home_screens.dart';
import 'state/app_state.dart';
import 'widgets/common.dart';
import 'widgets/update_dialog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GatheringRepository repository;
  try {
    await Firebase.initializeApp();
    repository = FirebaseRepository();
  } catch (_) {
    // Safe fallback: the app still opens with bundled content if Firebase
    // configuration is unavailable on this device/build.
    repository = DemoRepository();
  }
  runApp(SweetGatheringApp(state: AppState(repository)));
}

class SweetGatheringApp extends StatefulWidget {
  const SweetGatheringApp({super.key, required this.state});

  final AppState state;

  @override
  State<SweetGatheringApp> createState() => _SweetGatheringAppState();
}

class _SweetGatheringAppState extends State<SweetGatheringApp> {
  @override
  void initState() {
    super.initState();
    widget.state.load();
    WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) checkForUpdates(context); });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final palette = widget.state.palette;
        final brightness = palette.season == GatheringSeason.ramadan
            ? Brightness.dark
            : Brightness.light;
        final colorScheme = ColorScheme.fromSeed(
          seedColor: palette.primary,
          brightness: brightness,
          primary: palette.primary,
          secondary: palette.accent,
          surface: palette.surface,
          error: palette.danger,
        ).copyWith(
          onSurface: palette.ink,
          outline: palette.border,
        );

        return MaterialApp(
          title: 'اللمة الحلوة',
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar', 'EG'),
          supportedLocales: const [Locale('ar', 'EG'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            useMaterial3: true,
            brightness: brightness,
            colorScheme: colorScheme,
            scaffoldBackgroundColor: palette.background,
            // Android's Arabic system font is used deliberately. Bundling a
            // downloaded font would add licensing and supply-chain risk; the
            // type scale and weights below carry the identity consistently.
            fontFamilyFallback: const ['Noto Sans Arabic', 'Roboto'],
            textTheme: TextTheme(
              displaySmall: TextStyle(
                color: palette.ink,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
              headlineSmall: TextStyle(
                color: palette.ink,
                fontWeight: FontWeight.w800,
                height: 1.3,
              ),
              titleLarge: TextStyle(
                color: palette.ink,
                fontWeight: FontWeight.w800,
                height: 1.35,
              ),
              titleMedium: TextStyle(
                color: palette.ink,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
              bodyLarge: TextStyle(color: palette.ink, height: 1.6),
              bodyMedium: TextStyle(color: palette.ink, height: 1.55),
              bodySmall: TextStyle(color: palette.muted, height: 1.5),
            ),
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.transparent,
              foregroundColor: palette.ink,
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: false,
              titleTextStyle: TextStyle(
                color: palette.ink,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            cardTheme: CardThemeData(
              color: palette.surface,
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: palette.border),
              ),
            ),
            chipTheme: ChipThemeData(
              backgroundColor: palette.surface,
              selectedColor: palette.primary,
              secondarySelectedColor: palette.primary,
              labelStyle: TextStyle(color: palette.ink, fontWeight: FontWeight.w700),
              secondaryLabelStyle:
                  TextStyle(color: palette.onHero, fontWeight: FontWeight.w800),
              side: BorderSide(color: palette.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
              showCheckmark: false,
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: palette.surface,
              hintStyle: TextStyle(color: palette.muted),
              labelStyle: TextStyle(color: palette.muted),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: palette.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: palette.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: palette.primary, width: 1.6),
              ),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: palette.primary,
                foregroundColor: palette.onHero,
                textStyle: const TextStyle(fontWeight: FontWeight.w800),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.primary,
                side: BorderSide(color: palette.border),
                textStyle: const TextStyle(fontWeight: FontWeight.w800),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            snackBarTheme: SnackBarThemeData(
              backgroundColor: palette.primaryDark,
              contentTextStyle: TextStyle(color: palette.onHero),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          builder: (context, child) {
            return PaletteScope(
              palette: palette,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: SeasonalBackdrop(
                  palette: palette,
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            );
          },
          home: widget.state.loading
              ? Scaffold(
                  backgroundColor: Colors.transparent,
                  body: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const BrandMark(size: 82),
                        const SizedBox(height: 20),
                        CircularProgressIndicator(color: palette.primary),
                        const SizedBox(height: 14),
                        Text(
                          'بنجهز اللمة الحلوة…',
                          style: TextStyle(
                            color: palette.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : !widget.state.signedIn
                  ? LoginScreen(state: widget.state)
                  : MainShell(state: widget.state),
        );
      },
    );
  }
}

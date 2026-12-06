import 'package:flutter/material.dart';

import '../data/ward_data.dart';
import 'auth_screens.dart';
import 'ward_theme.dart';

class WardApp extends StatelessWidget {
  const WardApp({super.key, required this.data});
  final WardData data;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: darkModeNotifier,
      builder: (_, isDark, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'General Surgery Ward',
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
        builder: (context, child) => Container(
          color: isDark ? const Color(0xFF0B1424) : kBg,
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: child ?? SizedBox.shrink(),
          ),
        ),
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: kBg,
          colorScheme: ColorScheme.fromSeed(
            seedColor: kBlue,
            primary: kBlue,
            secondary: kTeal,
            surface: kBg,
          ),
          fontFamily: 'Roboto',
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF0E1726),
          colorScheme: ColorScheme.fromSeed(
            seedColor: kBlue,
            brightness: Brightness.dark,
            primary: const Color(0xFF38A5DB),
            secondary: kTeal,
            surface: const Color(0xFF152238),
          ),
          fontFamily: 'Roboto',
        ),
        home: SplashPage(data: data),
      ),
    );
  }
}

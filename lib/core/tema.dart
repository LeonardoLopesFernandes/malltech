import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TemaApp extends ChangeNotifier {
  static const _kCor = 'tema_cor';
  static const _kEscuro = 'tema_escuro';

  static const List<Map<String, dynamic>> opcoes = [
    {'nome': 'Malltech', 'cor': Color(0xFFFF2D55)},
    {'nome': 'Azul', 'cor': Color(0xFF2563EB)},
    {'nome': 'Verde', 'cor': Color(0xFF16A34A)},
    {'nome': 'Roxo', 'cor': Color(0xFF7C3AED)},
    {'nome': 'Laranja', 'cor': Color(0xFFEA580C)},
  ];

  int _indice = 0;
  bool _escuro = false;

  int get indice => _indice;
  bool get escuro => _escuro;
  Color get cor => (opcoes[_indice]['cor'] as Color);

  ThemeData get theme {
    final brightness = _escuro ? Brightness.dark : Brightness.light;
    final baseScheme = ColorScheme.fromSeed(
      seedColor: cor,
      brightness: brightness,
    );
    final scheme = _escuro
        ? baseScheme.copyWith(
            surface: const Color(0xFF0F1115),
            surfaceContainerLowest: Colors.black,
            surfaceContainerLow: const Color(0xFF0F1115),
            surfaceContainer: const Color(0xFF15181E),
            surfaceContainerHigh: const Color(0xFF1B1F26),
            surfaceContainerHighest: const Color(0xFF222731),
            surfaceTint: Colors.transparent,
            outlineVariant: const Color(0xFF2A2D36),
          )
        : baseScheme.copyWith(
            surface: Colors.white,
            surfaceContainerLowest: Colors.white,
            surfaceContainerLow: Colors.white,
            surfaceContainer: const Color(0xFFF7F8FA),
            surfaceContainerHigh: const Color(0xFFF1F3F6),
            surfaceContainerHighest: const Color(0xFFECEFF3),
            surfaceTint: Colors.transparent,
            outlineVariant: const Color(0xFFE2E5EC),
          );
    final fundo = _escuro ? Colors.black : Colors.white;
    final campo = _escuro ? const Color(0xFF14171D) : Colors.white;
    final borda = _escuro ? const Color(0xFF2A2D36) : const Color(0xFFE2E5EC);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      primaryColor: cor,
      colorScheme: scheme,
      scaffoldBackgroundColor: fundo,
      appBarTheme: AppBarTheme(
        backgroundColor: fundo,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      dividerTheme: DividerThemeData(color: borda, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: campo,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        hintStyle: TextStyle(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borda),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borda),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cor, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: cor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: borda),
        ),
        labelStyle: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
        selectedColor: cor.withValues(alpha: 0.16),
        secondarySelectedColor: cor.withValues(alpha: 0.16),
        checkmarkColor: cor,
        backgroundColor: campo,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  static Future<TemaApp> carregar() async {
    final t = TemaApp();
    final prefs = await SharedPreferences.getInstance();
    t._indice = prefs.getInt(_kCor) ?? 0;
    if (t._indice < 0 || t._indice >= opcoes.length) t._indice = 0;
    t._escuro = prefs.getBool(_kEscuro) ?? false;
    return t;
  }

  Future<void> definirCor(int i) async {
    if (i < 0 || i >= opcoes.length || i == _indice) return;
    _indice = i;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kCor, i);
    notifyListeners();
  }

  Future<void> definirEscuro(bool v) async {
    if (v == _escuro) return;
    _escuro = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kEscuro, v);
    notifyListeners();
  }
}

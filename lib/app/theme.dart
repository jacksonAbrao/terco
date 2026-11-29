import 'package:material_ui/material_ui.dart';

/// Cores das 5 dezenas (índice 0 = 1ª dezena).
class DecadeColors extends ThemeExtension<DecadeColors> {
  const DecadeColors(this.colors);

  final List<Color> colors;

  @override
  DecadeColors copyWith({List<Color>? colors}) => DecadeColors(colors ?? this.colors);

  @override
  DecadeColors lerp(DecadeColors? other, double t) {
    if (other == null) return this;
    return DecadeColors([
      for (var i = 0; i < colors.length; i++) Color.lerp(colors[i], other.colors[i], t)!,
    ]);
  }
}

const _darkDecades = DecadeColors([
  Color(0xFF6F8CFF), Color(0xFF5FD0A0), Color(0xFFFFB23E), Color(0xFFEE8CCB), Color(0xFFB79CFF),
]);
const _lightDecades = DecadeColors([
  Color(0xFF2F4FB3), Color(0xFF1F9D6E), Color(0xFFD98400), Color(0xFFC2418F), Color(0xFF7A52D6),
]);

ThemeData lightTheme() => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2F4FB3), brightness: Brightness.light),
      scaffoldBackgroundColor: const Color(0xFFFAF7F2),
      extensions: const [_lightDecades],
    );

ThemeData darkTheme() => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6F8CFF), brightness: Brightness.dark),
      scaffoldBackgroundColor: const Color(0xFF12141C),
      extensions: const [_darkDecades],
    );

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Importar el paquete necesario

class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: const Color(0xFF42A5F5), // Azul claro
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFF42A5F5), // Azul claro
      foregroundColor: Colors.white,
      elevation: 0, // Eliminar el separador
      titleTextStyle: const TextStyle(
        color: Colors.white,
        fontFamily: 'Poppins', // Cambiar la fuente a Poppins
        fontWeight: FontWeight.bold,
        fontSize: 20,
        letterSpacing: 1.5, // Espaciado entre letras para un estilo más elegante
      ),
      systemOverlayStyle: SystemUiOverlayStyle.light, // Asegurar que los íconos de la barra de estado sean visibles
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF66BB6A), // Verde menta
      foregroundColor: Colors.white,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.black87, fontFamily: 'Poppins'), // Cambiar la fuente a Poppins
      bodyMedium: TextStyle(color: Colors.black87, fontFamily: 'Poppins'), // Cambiar la fuente a Poppins
      headlineSmall: TextStyle(color: Colors.black87, fontFamily: 'Poppins', fontWeight: FontWeight.bold), // Cambiar la fuente a Poppins
    ),
    buttonTheme: ButtonThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.0)),
      buttonColor: const Color(0xFF66BB6A), // Verde menta
    ),
    cardTheme: CardTheme(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      elevation: 5,
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: const Color(0xFF42A5F5), // Azul claro
    scaffoldBackgroundColor: const Color(0xFF121212),
    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFF42A5F5), // Azul claro
      foregroundColor: Colors.white,
      elevation: 0, // Eliminar el separador
      titleTextStyle: const TextStyle(
        color: Colors.white,
        fontFamily: 'Poppins', // Cambiar la fuente a Poppins
        fontWeight: FontWeight.bold,
        fontSize: 20,
        letterSpacing: 1.5, // Espaciado entre letras para un estilo más elegante
      ),
      systemOverlayStyle: SystemUiOverlayStyle.light, // Asegurar que los íconos de la barra de estado sean visibles
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF66BB6A), // Verde menta
      foregroundColor: Colors.white,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white70, fontFamily: 'Poppins'), // Cambiar la fuente a Poppins
      bodyMedium: TextStyle(color: Colors.white70, fontFamily: 'Poppins'), // Cambiar la fuente a Poppins
      headlineSmall: TextStyle(color: Colors.white70, fontFamily: 'Poppins', fontWeight: FontWeight.bold), // Cambiar la fuente a Poppins
    ),
    buttonTheme: ButtonThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.0)),
      buttonColor: const Color(0xFF66BB6A), // Verde menta
    ),
    cardTheme: CardTheme(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      elevation: 5,
      color: const Color(0xFF1E1E1E),
    ),
  );
}
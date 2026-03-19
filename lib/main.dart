import 'package:flutter/material.dart';
import 'screen/pantalla_principal.dart';

void main() => runApp(const LomitosApp());

class LomitosApp extends StatelessWidget {
  const LomitosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner:
          false, // Quitamos la tirita de debug de la esquina
      title: 'Random Dogs',
      // Activamos Material 3 para que los botones y tarjetas se vean más modernos por defecto
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const PantallaPerritos(),
    );
  }
}

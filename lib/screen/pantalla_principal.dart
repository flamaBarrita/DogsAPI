import 'dart:convert'; // Para transformar el texto plano de internet a un JSON manejable
import 'package:flutter/material.dart';
import 'package:http/http.dart'
    as http; // Nuestro puente para pedir cosas a la API

class PantallaPerritos extends StatefulWidget {
  const PantallaPerritos({super.key});

  @override
  State<PantallaPerritos> createState() => _PantallaPerritosState();
}

class _PantallaPerritosState extends State<PantallaPerritos> {
  // --- Variables de estado ---
  String? _fotoActual; // Puede ser nula al principio porque aún no pedimos nada
  bool _estaCargando = false; // Bandera para mostrar la rueda de carga

  // Función que manda la petición al API
  Future<void> _buscarPerrito() async {
    // Avisamos a la UI que empezamos a cargar para que redibuje la pantalla
    setState(() => _estaCargando = true);

    try {
      // Hacemos la llamada HTTP
      final respuesta = await http.get(
        Uri.parse('https://dog.ceo/api/breeds/image/random'),
      );

      // Si el servidor responde un OK
      if (respuesta.statusCode == 200) {
        final datos = json.decode(respuesta.body);

        setState(() {
          // Extraemos la URL de la imagen que viene en la llave 'message'
          _fotoActual = datos['message'];
        });
      } else {
        // Si el server se falla lanzamos error visual
        _mostrarAlerta('Uy, error en el servidor: ${respuesta.statusCode}');
      }
    } catch (e) {
      // Cayó aquí porque no hay internet
      _mostrarAlerta('Sin conexión: $e');
    } finally {
      // Pase lo que pase (éxito o error), apagamos la rueda de carga
      setState(() => _estaCargando = false);
    }
  }

  // Un helper chiquito para no repetir código del SnackBar por todos lados
  void _mostrarAlerta(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.grey[200], // Fondo gris para que resalte la tarjeta blanca
      appBar: AppBar(
        title: const Text(
          '🐶 Lomitos Random',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent, // AppBar limpia y sin sombra
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          // Usamos un Card para darle ese efecto de cuadro
          child: Card(
            elevation: 10,
            shadowColor: Colors.black26,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize
                    .min, // Que la tarjeta abarque solo lo necesario
                children: [
                  // --- Zona de la Imagen ---
                  Container(
                    height: 300,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[100], // Color de fondo temporal
                      borderRadius: BorderRadius.circular(16),
                    ),
                    clipBehavior: Clip
                        .antiAlias, // Evita que la foto se salga de las esquinas redondas
                    child: _construirContenidoImagen(),
                  ),

                  const SizedBox(height: 24),

                  // --- Zona del Botón ---
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: FilledButton.icon(
                      // Si está cargando, pasamos 'null' para deshabilitar el botón y evitar spam de clicks
                      onPressed: _estaCargando ? null : _buscarPerrito,
                      icon: _estaCargando
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.pets),
                      label: Text(
                        _fotoActual == null
                            ? 'Ver mi primer perrito'
                            : '¡Otro lomito, por favor!',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirContenidoImagen() {
    // Estado: Cargando por primera vez
    if (_estaCargando && _fotoActual == null) {
      return const Center(child: CircularProgressIndicator());
    }
    // Estado: Ya tenemos la URL de la foto
    else if (_fotoActual != null) {
      return Image.network(
        _fotoActual!,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        // Por si la imagen de la API viene rota
        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: Text('Ocurrió un error al pintar la foto.'),
          );
        },
      );
    }
    // Estado: Inicial (no hay foto, no está cargando)
    else {
      return const Center(
        child: Text(
          'Aún no hay perritos.\n¡Toca el botón de abajo!',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54, fontSize: 16),
        ),
      );
    }
  }
}

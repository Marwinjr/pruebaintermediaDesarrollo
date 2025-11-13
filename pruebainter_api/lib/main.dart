/*
 * APP MÓVIL (FLUTTER) - VERSIÓN FINAL
 *
 * ======================================================
 * CAMBIOS EN ESTA VERSIÓN:
 * - Agregada la pantalla `AddFrutaPage` (un formulario).
 * - Agregado el método `createFruta` al `ApiService`.
 * - El FloatingActionButton (botón '+') ahora navega
 * a la nueva pantalla `AddFrutaPage`.
 * - La lista principal se recarga automáticamente al
 * volver de la pantalla de agregar.
 * ======================================================
 */

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Para el control de inputs
import 'dart:convert'; // Para jsonDecode
import 'package:http/http.dart' as http; // Para peticiones HTTP
import 'dart:async'; // Para manejo de errores async

// --- MODELO ---
class Fruta {
  final String id;
  String nombre;
  String imagenURL; // ej: "assets/manzana.png"
  double precio;
  int existencia;

  Fruta({
    required this.id,
    required this.nombre,
    required this.imagenURL,
    required this.precio,
    required this.existencia,
  });

  // Factory para crear una Fruta desde JSON
  factory Fruta.fromJson(Map<String, dynamic> json) {
    return Fruta(
      id: json['id'],
      nombre: json['nombre'],
      imagenURL: json['imagenURL'],
      precio: (json['precio'] as num).toDouble(),
      existencia: (json['existencia'] as num).toInt(),
    );
  }
}

// --- SERVICIO (Para hablar con la API) ---
class ApiService {
  // !! IMPORTANTE !! Sigue usando la IP de tu PC
  // (La IP que encontramos con ipconfig, ej: 192.168.1.14)
  final String baseUrl = "http://192.168.1.14:3000"; // ¡PON TU IP LOCAL AQUÍ!

  // CREATE: Crear una nueva fruta
  Future<Fruta> createFruta(String nombre, double precio, int existencia) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/frutas'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        // El servidor asignará la imagen, solo enviamos esto
        body: jsonEncode({
          'nombre': nombre,
          'precio': precio,
          'existencia': existencia,
        }),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 201) { // 201 = Creado
        return Fruta.fromJson(jsonDecode(response.body));
      } else {
        var errorBody = jsonDecode(response.body);
        throw Exception(errorBody['error'] ?? 'Error al crear la fruta');
      }
    } catch (e) {
      rethrow;
    }
  }

  // READ: Obtener todas las frutas
  Future<List<Fruta>> getFrutas() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/frutas'))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        List<dynamic> jsonResponse = jsonDecode(response.body);
        return jsonResponse.map((json) => Fruta.fromJson(json)).toList();
      } else {
        throw Exception('Error del servidor: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Tiempo de espera agotado. ¿El servidor está corriendo?');
    } catch (e) {
      rethrow;
    }
  }

  // UPDATE: Actualizar una fruta (para sumar/restar existencia)
  Future<Fruta> updateFruta(String id, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/frutas/$id'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return Fruta.fromJson(jsonDecode(response.body));
      } else {
        var errorBody = jsonDecode(response.body);
        throw Exception(errorBody['error'] ?? 'Error al actualizar');
      }
    } catch (e) {
      rethrow;
    }
  }
}

// --- INICIO DE LA APP ---
void main() {
  runApp(const FrutasApp());
}

class FrutasApp extends StatelessWidget {
  const FrutasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventario de Frutas',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFCFAFF),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.black,
          centerTitle: true,
        ),
      ),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// --- PANTALLA PRINCIPAL (HomePage) ---
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Fruta>> futureFrutas;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    futureFrutas = apiService.getFrutas();
  }

  // Función para recargar los datos
  void _recargarFrutas() {
    setState(() {
      futureFrutas = apiService.getFrutas();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Inventario de Frutas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<List<Fruta>>(
        future: futureFrutas,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 60),
                    const SizedBox(height: 20),
                    const Text('Error al cargar datos:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Text('${snapshot.error}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 14)),
                    const SizedBox(height: 30),
                    Text(
                      'Asegúrate de que la IP en ApiService sea la correcta (${apiService.baseUrl}) y que el servidor Node.js esté corriendo.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                      onPressed: _recargarFrutas,
                    )
                  ],
                ),
              ),
            );
          }
          if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            final frutas = snapshot.data!;
            return ListView.builder(
              itemCount: frutas.length,
              itemBuilder: (context, index) {
                final fruta = frutas[index];
                return FrutaListItem(
                  fruta: fruta,
                  onUpdate: _recargarFrutas,
                );
              },
            );
          }
          return const Center(child: Text('No hay frutas en el inventario.'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // --- ¡CAMBIO AQUÍ! ---
          // Ya no mostramos un SnackBar, navegamos a la nueva pantalla
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddFrutaPage()),
          ).then((_) {
            // Cuando volvamos de AddFrutaPage, recargamos la lista
            // por si se agregó una fruta nueva.
            _recargarFrutas();
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

// --- WIDGET: Item de la Lista (FrutaListItem) ---
class FrutaListItem extends StatelessWidget {
  final Fruta fruta;
  final VoidCallback onUpdate;

  const FrutaListItem({
    super.key,
    required this.fruta,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white.withOpacity(0.5),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: Colors.purple.shade50,
          backgroundImage: AssetImage(fruta.imagenURL), // Carga desde assets
          onBackgroundImageError: (exception, stackTrace) {
            debugPrint('Error cargando asset: ${fruta.imagenURL}');
          },
        ),
        title: Text(
          fruta.nombre,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Existencia: ${fruta.existencia}'),
        trailing: Text(
          '\$${fruta.precio.toStringAsFixed(2)}',
          style: TextStyle(
            color: Colors.green.shade700,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetalleFrutaPage(
                frutaId: fruta.id,
              ),
            ),
          ).then((_) => onUpdate()); // Refresca al volver del detalle
        },
      ),
    );
  }
}

// --- PANTALLA DE DETALLE (DetalleFrutaPage) ---
// (Esta pantalla no tiene cambios, pero la incluimos)
class DetalleFrutaPage extends StatefulWidget {
  final String frutaId;
  const DetalleFrutaPage({super.key, required this.frutaId});

  @override
  State<DetalleFrutaPage> createState() => _DetalleFrutaPageState();
}

class _DetalleFrutaPageState extends State<DetalleFrutaPage> {
  Fruta? _fruta;
  bool _isLoading = true;
  String? _errorMessage;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _cargarFruta();
  }

  Future<void> _cargarFruta() async {
    try {
      final frutas = await _apiService.getFrutas();
      setState(() {
        _fruta = frutas.firstWhere((f) => f.id == widget.frutaId);
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _actualizarExistencia(int cantidad) async {
    if (_fruta == null) return;
    final nuevaExistencia = _fruta!.existencia + cantidad;
    if (nuevaExistencia < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: No se puede tener existencia negativa.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    try {
      final frutaActualizada = await _apiService.updateFruta(
        _fruta!.id,
        {'existencia': nuevaExistencia},
      );
      setState(() {
        _fruta = frutaActualizada;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Existencia actualizada a: ${frutaActualizada.existencia}'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error de API: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_fruta?.nombre ?? 'Cargando...'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return Center(child: Text('Error: $_errorMessage'));
    }
    if (_fruta == null) {
      return const Center(child: Text('Fruta no encontrada.'));
    }
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              height: 250,
              color: Colors.purple.shade50,
              child: Image.asset(
                _fruta!.imagenURL,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.broken_image, size: 100, color: Colors.grey);
                },
              ),
            ),
          ),
          const SizedBox(height: 30),
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  InfoRow(
                    label: 'Precio:',
                    value: '\$${_fruta!.precio.toStringAsFixed(2)}',
                    valueColor: Colors.green.shade700,
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'Existencia Actual:',
                    value: '${_fruta!.existencia}',
                    valueColor: Colors.black,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          const Text(
            'Actualizar Existencia',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              BotonControl(
                icono: Icons.remove,
                color: Colors.red,
                onPressed: () => _actualizarExistencia(-1),
              ),
              BotonControl(
                icono: Icons.add,
                color: Colors.green,
                onPressed: () => _actualizarExistencia(1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- *NUEVA* PANTALLA: AddFrutaPage (Formulario) ---
class AddFrutaPage extends StatefulWidget {
  const AddFrutaPage({super.key});

  @override
  State<AddFrutaPage> createState() => _AddFrutaPageState();
}

class _AddFrutaPageState extends State<AddFrutaPage> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();

  // Controladores para los campos de texto
  final _nombreController = TextEditingController();
  final _precioController = TextEditingController();
  final _existenciaController = TextEditingController();

  bool _isLoading = false;

  // Lógica para guardar
  Future<void> _guardarFruta() async {
    // 1. Validar el formulario
    if (!_formKey.currentState!.validate()) {
      return; // Si hay errores, no hacer nada
    }

    setState(() {
      _isLoading = true; // Mostrar indicador de carga
    });

    try {
      // 2. Convertir los valores
      final nombre = _nombreController.text;
      final precio = double.parse(_precioController.text);
      final existencia = int.parse(_existenciaController.text);

      // 3. Llamar a la API
      await _apiService.createFruta(nombre, precio, existencia);

      // 4. Si todo sale bien, cerrar la pantalla
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Fruta creada con éxito!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Volver a la lista
      }
    } catch (e) {
      // 5. Si hay un error, mostrarlo
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false; // Ocultar indicador de carga
      });
    }
  }

  @override
  void dispose() {
    // Limpiar los controladores
    _nombreController.dispose();
    _precioController.dispose();
    _existenciaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agregar Nueva Fruta'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Campo Nombre
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.apple),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, ingrese un nombre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Campo Precio
              TextFormField(
                controller: _precioController,
                decoration: const InputDecoration(
                  labelText: 'Precio (ej: 1.25)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, ingrese un precio';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Por favor, ingrese un número válido';
                  }
                  if (double.parse(value) < 0) {
                    return 'El precio no puede ser negativo';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Campo Existencia
              TextFormField(
                controller: _existenciaController,
                decoration: const InputDecoration(
                  labelText: 'Existencia (ej: 50)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Solo números enteros
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, ingrese la existencia';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Por favor, ingrese un número entero';
                  }
                  if (int.parse(value) < 0) {
                    return 'La existencia no puede ser negativa';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 40),

              // Botón de Guardar
              ElevatedButton(
                onPressed: _isLoading ? null : _guardarFruta, // Desactivar si está cargando
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Guardar Fruta',
                        style: TextStyle(fontSize: 18),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


// --- WIDGETS AUXILIARES (Sin cambios) ---

// Fila de Info (Label + Valor)
class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: valueColor ?? Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

// Botón circular para sumar/restar
class BotonControl extends StatelessWidget {
  final IconData icono;
  final Color color;
  final VoidCallback onPressed;

  const BotonControl({
    super.key,
    required this.icono,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        shape: const CircleBorder(),
        padding: const EdgeInsets.all(20),
        backgroundColor: color.withOpacity(0.1),
        foregroundColor: color,
        elevation: 0,
      ),
      child: Icon(icono, size: 30),
    );
  }
}
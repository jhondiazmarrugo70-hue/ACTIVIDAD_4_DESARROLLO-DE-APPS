import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../modelo/producto.dart';

class ProductoController {
  final List<Producto> _listaProductos = [];
  final List<Map<String, dynamic>> _historial = [];

  static const String keyLista = 'listaProductos';
  static const String keyHistorial = 'historialProductos';

  // 🔹 Guardar lista y historial en SharedPreferences
  Future<void> _guardarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _listaProductos.map((p) => p.toMap()).toList();
    await prefs.setString(keyLista, jsonEncode(jsonList));
    await prefs.setString(keyHistorial, jsonEncode(_historial));
  }

  // 🔹 Cargar lista e historial desde SharedPreferences
  Future<void> _cargarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(keyLista);
    final historialString = prefs.getString(keyHistorial);

    if (jsonString != null) {
      final List<dynamic> decoded = jsonDecode(jsonString);
      _listaProductos
        ..clear()
        ..addAll(decoded.map((map) => Producto.fromMap(map)));
    }

    if (historialString != null) {
      final List<dynamic> decodedHistorial = jsonDecode(historialString);
      _historial
        ..clear()
        ..addAll(decodedHistorial.cast<Map<String, dynamic>>());
    }
  }

  // 🔹 Agregar producto
  Future<String> agregarProducto(
    String nombre,
    String cantidadStr,
    String precioStr,
  ) async {
    if (nombre.isEmpty || cantidadStr.isEmpty || precioStr.isEmpty) {
      return "Faltan datos";
    }

    final cantidad = int.tryParse(cantidadStr);
    final precio = double.tryParse(precioStr);

    if (cantidad == null || cantidad <= 0) return "Cantidad inválida";
    if (precio == null || precio <= 0) return "Precio inválido";

    final producto = Producto(
      nombre: nombre,
      cantidad: cantidad,
      precio: precio,
    );
    _listaProductos.add(producto);

    _historial.add({
      "accion": "Agregado",
      "producto": producto.toMap(),
      "fecha": DateTime.now().toIso8601String(),
    });

    await _guardarDatos();
    return "Producto agregado correctamente";
  }

  // 🔹 Obtener productos
  Future<List<Producto>> obtenerProductos() async {
    await _cargarDatos();
    return List.unmodifiable(_listaProductos);
  }

  // 🔹 Eliminar producto
  Future<String> eliminarProducto(int index) async {
    if (index >= 0 && index < _listaProductos.length) {
      final eliminado = _listaProductos[index];
      _listaProductos.removeAt(index);

      _historial.add({
        "accion": "Eliminado",
        "producto": eliminado.toMap(),
        "fecha": DateTime.now().toIso8601String(),
      });

      await _guardarDatos();
      return "Producto eliminado";
    }
    return "Índice inválido";
  }

  // 🔹 Limpiar lista
  Future<String> limpiarLista() async {
    if (_listaProductos.isNotEmpty) {
      _historial.add({
        "accion": "Lista limpiada",
        "producto": {},
        "fecha": DateTime.now().toIso8601String(),
      });
    }

    _listaProductos.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(keyLista);
    await prefs.setString(keyHistorial, jsonEncode(_historial));

    return "Lista limpiada";
  }

  // 🔹 Obtener historial
  Future<List<Map<String, dynamic>>> obtenerHistorial() async {
    await _cargarDatos();
    return List.unmodifiable(_historial);
  }
}

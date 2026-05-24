import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../modelo/producto.dart';

class ProductoStorage {
  static const String keyLista = 'listaProductos';

  Future<void> guardarLista(List<Producto> lista) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = lista.map((p) => p.toMap()).toList();
    await prefs.setString(keyLista, jsonEncode(jsonList));
  }

  Future<List<Producto>> leerLista() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(keyLista);
    if (jsonString == null) return [];

    final List<dynamic> decoded = jsonDecode(jsonString);
    return decoded.map((map) => Producto.fromMap(map)).toList();
  }

  Future<void> limpiarLista() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(keyLista);
  }
}

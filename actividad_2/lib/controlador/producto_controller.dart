import '../modelo/producto.dart';

class ProductoController {
  List<Map<String, dynamic>> listaProductos = [];

  String agregarProducto(String nombre, String cantidadStr, String precioStr) {
    if (nombre.isEmpty || cantidadStr.isEmpty || precioStr.isEmpty) {
      return "Faltan datos";
    }

    int? cantidad = int.tryParse(cantidadStr);
    int? precio = int.tryParse(precioStr);

    if (cantidad == null || cantidad <= 0) {
      return "Cantidad inválida";
    }

    if (precio == null || precio <= 0) {
      return "Precio inválido";
    }

    Producto producto = Producto(
      nombre: nombre,
      cantidad: cantidad,
      precio: precio,
    );

    listaProductos.add(producto.toMap());
    return "Producto agregado correctamente";
  }

  List<Map<String, dynamic>> obtenerProductos() => listaProductos;

  String eliminarProducto(int index) {
    if (index >= 0 && index < listaProductos.length) {
      listaProductos.removeAt(index);
      return "Producto eliminado";
    }
    return "Índice inválido";
  }

  String limpiarLista() {
    listaProductos.clear();
    return "Lista limpiada";
  }
}

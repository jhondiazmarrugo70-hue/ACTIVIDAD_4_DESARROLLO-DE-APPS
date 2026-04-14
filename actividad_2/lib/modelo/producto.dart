class Producto {
  String nombre;
  int cantidad;
  int precio;

  Producto({
    required this.nombre,
    required this.cantidad,
    required this.precio,
  });

  Map<String, dynamic> toMap() {
    return {'nombre': nombre, 'cantidad': cantidad, 'precio': precio};
  }

  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      nombre: map['nombre'],
      cantidad: map['cantidad'],
      precio: map['precio'],
    );
  }
}

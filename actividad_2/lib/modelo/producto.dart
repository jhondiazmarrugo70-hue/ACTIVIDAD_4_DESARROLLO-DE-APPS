class Producto {
  final String nombre;
  final int cantidad;
  final double precio;

  Producto({
    required this.nombre,
    required this.cantidad,
    required this.precio,
  });

  // Getter para el total
  double get total => cantidad * precio;

  Map<String, dynamic> toMap() {
    return {'nombre': nombre, 'cantidad': cantidad, 'precio': precio};
  }

  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      nombre: map['nombre'],
      cantidad: map['cantidad'],
      precio: (map['precio'] as num).toDouble(),
    );
  }

  Producto copyWith({String? nombre, int? cantidad, double? precio}) {
    return Producto(
      nombre: nombre ?? this.nombre,
      cantidad: cantidad ?? this.cantidad,
      precio: precio ?? this.precio,
    );
  }

  @override
  String toString() =>
      'Producto(nombre: $nombre, cantidad: $cantidad, precio: $precio, total: $total)';
}

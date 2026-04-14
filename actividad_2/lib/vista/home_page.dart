import 'package:flutter/material.dart';
import '../controlador/producto_controller.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ProductoController controller = ProductoController();

  final TextEditingController nombreController = TextEditingController();
  final TextEditingController cantidadController = TextEditingController();
  final TextEditingController precioController = TextEditingController();

  void mostrarAlerta(String mensaje) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  void agregar() {
    // Validación: todos los campos deben estar llenos
    if (nombreController.text.isEmpty ||
        cantidadController.text.isEmpty ||
        precioController.text.isEmpty) {
      mostrarAlerta("Todos los campos son obligatorios");
      return;
    }

    String mensaje = controller.agregarProducto(
      nombreController.text,
      cantidadController.text,
      precioController.text,
    );

    setState(() {});
    mostrarAlerta(mensaje);

    nombreController.clear();
    cantidadController.clear();
    precioController.clear();
  }

  void eliminar(int index) {
    String mensaje = controller.eliminarProducto(index);
    setState(() {});
    mostrarAlerta(mensaje);
  }

  void limpiar() {
    String mensaje = controller.limpiarLista();
    setState(() {});
    mostrarAlerta(mensaje);
  }

  @override
  Widget build(BuildContext context) {
    var lista = controller.obtenerProductos();

    return Scaffold(
      appBar: AppBar(
        title: const Text("🛒 Lista de Compras"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: limpiar,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.blue.shade200,
              const Color.fromARGB(255, 114, 170, 255),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      TextField(
                        controller: nombreController,
                        decoration: const InputDecoration(
                          labelText: "Producto",
                          prefixIcon: Icon(Icons.shopping_cart),
                        ),
                        onSubmitted: (_) => agregar(), // Enter guarda
                      ),
                      TextField(
                        controller: cantidadController,
                        decoration: const InputDecoration(
                          labelText: "Cantidad",
                          prefixIcon: Icon(Icons.format_list_numbered),
                        ),
                        keyboardType: TextInputType.number,
                        onSubmitted: (_) => agregar(), // Enter guarda
                      ),
                      TextField(
                        controller: precioController,
                        decoration: const InputDecoration(
                          labelText: "Precio",
                          prefixIcon: Icon(Icons.attach_money),
                        ),
                        keyboardType: TextInputType.number,
                        onSubmitted: (_) => agregar(), // Enter guarda
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: agregar,
                        icon: const Icon(Icons.add),
                        label: const Text("Agregar"),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 45),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: lista.isEmpty
                    ? const Center(
                        child: Text(
                          "No hay productos 🧾",
                          style: TextStyle(fontSize: 18),
                        ),
                      )
                    : ListView.builder(
                        itemCount: lista.length,
                        itemBuilder: (context, index) {
                          int total =
                              lista[index]['cantidad'] * lista[index]['precio'];

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              title: Text(
                                lista[index]['nombre'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                "Cant: ${lista[index]['cantidad']} | Precio: \$${lista[index]['precio'].toStringAsFixed(2)} \nTotal: \$${total.toStringAsFixed(2)}",
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Color.fromARGB(255, 46, 50, 241),
                                ),
                                onPressed: () => eliminar(index),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

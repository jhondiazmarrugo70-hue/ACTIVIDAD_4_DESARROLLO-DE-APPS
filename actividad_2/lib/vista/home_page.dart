import 'package:flutter/material.dart';
import '../controlador/producto_controller.dart';
import '../modelo/producto.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  final void Function(bool) onThemeChanged;
  final String usuario;

  const HomePage({
    super.key,
    required this.onThemeChanged,
    required this.usuario,
  });

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ProductoController controller = ProductoController();

  final TextEditingController nombreController = TextEditingController();
  final TextEditingController cantidadController = TextEditingController();
  final TextEditingController precioController = TextEditingController();

  // 🔹 Usamos ValueNotifier para mejorar rendimiento
  final ValueNotifier<List<Producto>> listaNotifier = ValueNotifier([]);

  @override
  void initState() {
    super.initState();
    cargarLista();
  }

  @override
  void dispose() {
    nombreController.dispose();
    cantidadController.dispose();
    precioController.dispose();
    listaNotifier.dispose();
    super.dispose();
  }

  Future<void> cargarLista() async {
    final productos = await controller.obtenerProductos();
    listaNotifier.value = productos;
  }

  void mostrarAlerta(String mensaje) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  Future<void> agregar() async {
    final cantidad = int.tryParse(cantidadController.text);
    final precio = double.tryParse(precioController.text);

    if (nombreController.text.isEmpty) {
      mostrarAlerta("El nombre es obligatorio");
      return;
    }
    if (cantidad == null || cantidad <= 0) {
      mostrarAlerta("Cantidad inválida");
      return;
    }
    if (precio == null || precio <= 0) {
      mostrarAlerta("Precio inválido");
      return;
    }

    String mensaje = await controller.agregarProducto(
      nombreController.text,
      cantidadController.text,
      precioController.text,
    );

    listaNotifier.value = [
      ...listaNotifier.value,
      Producto(
        nombre: nombreController.text,
        cantidad: cantidad,
        precio: precio,
      ),
    ];

    mostrarAlerta(mensaje);
    nombreController.clear();
    cantidadController.clear();
    precioController.clear();
  }

  Future<void> eliminar(int index) async {
    String mensaje = await controller.eliminarProducto(index);
    listaNotifier.value = [
      for (int i = 0; i < listaNotifier.value.length; i++)
        if (i != index) listaNotifier.value[i],
    ];
    mostrarAlerta(mensaje);
  }

  Future<void> limpiar() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmar"),
        content: const Text("¿Seguro que deseas limpiar toda la lista?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Sí, limpiar"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      String mensaje = await controller.limpiarLista();
      listaNotifier.value = [];
      mostrarAlerta(mensaje);
    }
  }

  void mostrarHistorial() async {
    final historial = await controller.obtenerHistorial();
    Navigator.pop(context); // cerrar drawer
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text("Historial de productos")),
          body: historial.isEmpty
              ? const Center(child: Text("No hay historial registrado 📜"))
              : ListView.builder(
                  itemCount: historial.length,
                  itemBuilder: (context, index) {
                    final item = historial[index];
                    final producto = item["producto"];
                    DateTime? fecha;
                    try {
                      fecha = DateTime.parse(item["fecha"]);
                    } catch (_) {
                      fecha = null;
                    }
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 10,
                      ),
                      child: ListTile(
                        leading: Icon(
                          item["accion"] == "Agregado"
                              ? Icons.add_circle
                              : item["accion"] == "Eliminado"
                              ? Icons.remove_circle
                              : Icons.delete_sweep,
                          color: item["accion"] == "Agregado"
                              ? Colors.green
                              : item["accion"] == "Eliminado"
                              ? Colors.red
                              : Colors.orange,
                        ),
                        title: Text(
                          "${item["accion"]}: ${producto["nombre"] ?? ''}",
                        ),
                        subtitle: Text(
                          "Cant: ${producto["cantidad"] ?? '-'}, Precio: \$${producto["precio"] ?? '-'}\nFecha: ${fecha?.toLocal() ?? '---'}",
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }

  void cerrarSesion() {
    Navigator.pop(context); // cerrar drawer si está abierto
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => LoginPage(onThemeChanged: widget.onThemeChanged),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Bienvenido ${widget.usuario} 🛒"),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'limpiar') limpiar();
              if (value == 'recargar') cargarLista();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'limpiar',
                child: Text("Limpiar lista"),
              ),
              const PopupMenuItem(value: 'recargar', child: Text("Recargar")),
            ],
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 0, 60, 255),
              ),
              child: Text(
                "Menú de ${widget.usuario}",
                style: const TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text("Historial"),
              onTap: mostrarHistorial,
            ),
            ListTile(
              leading: const Icon(Icons.exit_to_app, color: Colors.red),
              title: const Text("Cerrar sesión"),
              onTap: cerrarSesion,
            ),
            SwitchListTile(
              title: const Text("Modo oscuro"),
              secondary: const Icon(Icons.brightness_6),
              value: Theme.of(context).brightness == Brightness.dark,
              onChanged: widget.onThemeChanged,
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 95, 171, 233),
              Color.fromARGB(255, 59, 111, 189),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // Formulario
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
                        onSubmitted: (_) => agregar(),
                      ),
                      TextField(
                        controller: cantidadController,
                        decoration: const InputDecoration(
                          labelText: "Cantidad",
                          prefixIcon: Icon(Icons.format_list_numbered),
                        ),
                        keyboardType: TextInputType.number,
                        onSubmitted: (_) => agregar(),
                      ),
                      TextField(
                        controller: precioController,
                        decoration: const InputDecoration(
                          labelText: "Precio",
                          prefixIcon: Icon(Icons.attach_money),
                        ),
                        keyboardType: TextInputType.number,
                        onSubmitted: (_) => agregar(),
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
              // Lista con ValueNotifier
              Expanded(
                child: ValueListenableBuilder<List<Producto>>(
                  valueListenable: listaNotifier,
                  builder: (context, lista, _) {
                    if (lista.isEmpty) {
                      return const Center(
                        child: Text(
                          "No hay productos 🧾",
                          style: TextStyle(fontSize: 18),
                        ),
                      );
                    }
                    return ListView.builder(
                      itemCount: lista.length,
                      itemBuilder: (context, index) {
                        final producto = lista[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            title: Text(
                              producto.nombre,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              "Cant: ${producto.cantidad} | Precio: \$${producto.precio.toStringAsFixed(2)} \nTotal: \$${producto.total.toStringAsFixed(2)}",
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => eliminar(index),
                              tooltip: 'Eliminar',
                            ),
                          ),
                        );
                      },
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

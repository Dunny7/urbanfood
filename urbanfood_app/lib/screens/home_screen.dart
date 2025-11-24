import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../services/auth_service.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../config.dart';

class HomeScreen extends StatefulWidget {
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  IO.Socket? socket;
  @override
  void initState() {
    super.initState();
    final prov = Provider.of<ProductProvider>(context, listen:false);
    prov.fetchProducts();
    _connectSocket();
  }

  void _connectSocket(){
    try {
      socket = IO.io(BASE_URL, <String,dynamic>{
        'transports': ['websocket'],
        'autoConnect': true,
      });
      socket?.on('connect', (_) => print('socket connected'));
      socket?.on('new_sale', (data) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Nueva venta: COP \${data['total']}')));
      });
    } catch(e){
      print('socket error: \$e');
    }
  }

  @override void dispose(){
    socket?.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<ProductProvider>(context);
    final auth = Provider.of<AuthService>(context, listen:false);
    return Scaffold(
      appBar: AppBar(
        title: Text('Urban Food'),
        actions: [
          IconButton(icon: Icon(Icons.inventory_2), onPressed: () => Navigator.pushNamed(context, '/inventory')),
          IconButton(icon: Icon(Icons.logout), onPressed: () async { await auth.logout(); Navigator.pushReplacementNamed(context, '/login'); })
        ],
      ),
      body: prov.products.isEmpty ? Center(child: Text('Cargando...')) :
      GridView.builder(
        padding: EdgeInsets.all(12),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 3/2, crossAxisSpacing: 12, mainAxisSpacing: 12),
        itemCount: prov.products.length,
        itemBuilder: (_, i){
          final p = prov.products[i];
          return GestureDetector(
            onTap: () => _showAddDialog(context, p),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 6,
              child: Container(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: TextStyle(fontWeight: FontWeight.bold)),
                    Spacer(),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('COP \${p.price}', style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold)),
                      Chip(label: Text('Stock: \${p.quantity}'))
                    ])
                  ],
                ),
              ),
            ),
          );
        }
      ),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _showCart(context), label: Text('Carrito')),
    );
  }

  void _showAddDialog(BuildContext context, dynamic product){
    final qtyCtrl = TextEditingController(text: '1');
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text('Agregar \$ {product.name}'),
      content: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Cantidad')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancelar')),
        ElevatedButton(onPressed: (){
          final q = int.tryParse(qtyCtrl.text) ?? 1;
          Provider.of<ProductProvider>(context, listen:false).addToCart(product.id, q);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Agregado al carrito')));
        }, child: Text('Agregar'))
      ],
    ));
  }

  void _showCart(BuildContext context){
    // Muestra un carrito simple y registra venta
    final prov = Provider.of<ProductProvider>(context, listen:false);
    final cart = prov.products.where((p) => p.quantity < 999999).where((p) => true).toList(); // placeholder
    showModalBottomSheet(context: context, builder: (_) => Container(
      padding: EdgeInsets.all(12),
      height: 400,
      child: Column(
        children: [
          Text('Carrito', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Expanded(child: ListView.builder(itemCount: 0, itemBuilder: (_,i) => SizedBox())),
          ElevatedButton(onPressed: () async {
            // Nota: aquí deberías construir items reales. Este skeleton envía un ejemplo.
            final prefs = await SharedPreferences.getInstance();
            final token = prefs.getString('token') ?? '';
            final api = ApiService();
            final body = {'items': [{'product_id':1,'quantity':1}]};
            final res = await api.postSale(token, body);
            Navigator.pop(context);
            if (res.statusCode==200) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Venta registrada')));
            else ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al registrar')));
          }, child: Text('Registrar venta'))
        ],
      ),
    ));
  }
}

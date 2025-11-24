import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InventoryScreen extends StatefulWidget {
  @override State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final ApiService api = ApiService();
  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<ProductProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Inventario')),
      body: prov.products.isEmpty ? Center(child: Text('Cargando...')) :
      ListView.builder(
        itemCount: prov.products.length,
        itemBuilder: (_,i){
          final p = prov.products[i];
          final ctrl = TextEditingController(text: p.quantity.toString());
          return ListTile(
            title: Text(p.name),
            subtitle: Text('Precio: COP \${p.price}'),
            trailing: SizedBox(width:120, child: Row(children: [
              Expanded(child: TextField(controller: ctrl, keyboardType: TextInputType.number)),
              IconButton(icon: Icon(Icons.save), onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                final token = prefs.getString('token') ?? '';
                final res = await api.updateInventory(token, p.id, {'quantity': int.tryParse(ctrl.text) ?? p.quantity});
                if (res.statusCode==200) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Actualizado')));
                else ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error')));
              })
            ])),
          );
        }
      ),
    );
  }
}

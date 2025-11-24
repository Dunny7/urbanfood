import 'package:flutter/material.dart';

class ProductCard extends StatelessWidget {
  final String name;
  final int price;
  final int stock;
  final VoidCallback onTap;
  const ProductCard({required this.name, required this.price, required this.stock, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: TextStyle(fontWeight: FontWeight.bold)),
              Spacer(),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('COP \$price', style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold)),
                Chip(label: Text('Stock: \$stock'))
              ])
            ],
          ),
        ),
      ),
    );
  }
}

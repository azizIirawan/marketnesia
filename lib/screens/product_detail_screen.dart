import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import 'payment_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int quantity = 1;

  void increment() {
    if (quantity < widget.product.stock) {
      setState(() => quantity++);
    }
  }

  void decrement() {
    if (quantity > 1) {
      setState(() => quantity--);
    }
  }

  void addToCart() {
    Provider.of<CartProvider>(context, listen: false)
        .add(widget.product, quantity);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Produk ditambahkan ke keranjang')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final priceFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MARKETNESIA',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Image.asset(p.imageUrl, height: 160),
            const SizedBox(height: 16),
            Text(
              p.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              priceFormat.format(p.price),
              style: const TextStyle(
                fontSize: 18,
                color: Colors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text('Stok: ${p.stock}', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),

            // ================= JUMLAH =================
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: decrement,
                ),
                Container(
                  width: 50,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('$quantity'),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: increment,
                ),
              ],
            ),

            const SizedBox(height: 30),

            // ================= TOMBOL =================
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // BELI SEKARANG
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PaymentScreen(
                          product: p,
                          quantity: quantity,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  ),
                  child: const Text('Beli sekarang'),
                ),

                const SizedBox(width: 10),

                // KERANJANG
                ElevatedButton(
                  onPressed: addToCart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.all(14),
                  ),
                  child: const Icon(Icons.shopping_cart, color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

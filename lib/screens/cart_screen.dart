import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../models/cart_item.dart';
import 'payment_screen.dart'; // ✅ gunakan PaymentScreen, bukan CheckoutScreen

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    // ✅ total hanya dari item yang dipilih
    int total = cart.selectedItems.fold(
      0,
      (sum, item) => sum + (item.product.price * item.quantity),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Keranjang"),
        backgroundColor: Colors.green,
      ),
      body: cart.items.isEmpty
          ? const Center(child: Text("Keranjang kosong"))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      final CartItem item = cart.items[index];
                      return ListTile(
                        leading: Image.asset(item.product.imageUrl, width: 50),
                        title: Text(item.product.name),
                        subtitle: Text("Jumlah: ${item.quantity}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(currencyFormat.format(
                              item.product.price * item.quantity,
                            )),
                            Checkbox(
                              value: item.isSelected,
                              onChanged: (val) {
                                cart.toggleSelection(item, val ?? false);
                              },
                            ),
                          ],
                        ),
                        onLongPress: () => cart.remove(item),
                        // ✅ klik item langsung ke PaymentScreen
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PaymentScreen(
                                product: item.product,
                                quantity: item.quantity,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    border: const Border(top: BorderSide(color: Colors.black12)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        "Total: ${currencyFormat.format(total)}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: cart.selectedItems.isEmpty
                            ? null
                            : () {
                                // ✅ arahkan ke PaymentScreen dengan produk pertama terpilih
                                final firstItem = cart.selectedItems.first;
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PaymentScreen(
                                      product: firstItem.product,
                                      quantity: firstItem.quantity,
                                    ),
                                  ),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text("Bayar Produk Terpilih"),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

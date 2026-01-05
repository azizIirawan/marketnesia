import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ConfirmCheckoutScreen extends StatelessWidget {
  final String productId;
  final String productName;
  final int price;
  final int quantity;
  final String paymentMethod;
  final String? bank;

  const ConfirmCheckoutScreen({
    super.key,
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.paymentMethod,
    this.bank,
  });

  Future<void> _saveTransaction(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan login terlebih dahulu')),
      );
      return;
    }

    final total = price * quantity;
    await FirebaseFirestore.instance.collection('transactions').add({
      'user_id': user.uid,
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'price': price,
      'total': total,
      'payment_method': paymentMethod,
      'bank': bank,
      'status': paymentMethod == 'cod' ? 'cod' : 'pending',
      'created_at': FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Transaksi berhasil dibuat')),
    );
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final total = price * quantity;

    return Scaffold(
      appBar: AppBar(title: const Text('Ringkasan Pesanan')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(productName, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('Qty: $quantity'),
            Text('Harga: Rp $price'),
            const Divider(),
            Text('Metode: $paymentMethod'),
            if (paymentMethod == 'transfer' && bank != null)
              Text('Bank: $bank'),
            const SizedBox(height: 12),
            Text('Total: Rp $total'),
            const Spacer(),
            ElevatedButton(
              onPressed: () => _saveTransaction(context),
              child: const Text('Buat Transaksi'),
            ),
          ],
        ),
      ),
    );
  }
}

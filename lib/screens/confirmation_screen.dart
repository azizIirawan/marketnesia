import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product.dart';
import 'success_screen.dart';

class ConfirmationScreen extends StatelessWidget {
  final Product product;
  final int quantity;
  final String paymentMethod;
  final String? bank;
  final String address;

  const ConfirmationScreen({
    super.key,
    required this.product,
    required this.quantity,
    required this.paymentMethod,
    this.bank,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    final totalPrice = product.price * quantity;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Konfirmasi Pembayaran", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("ALAMAT:", style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(address),
                    const SizedBox(height: 12),
                    const Text("METODE PEMBAYARAN:", style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(paymentMethod + (bank != null ? " - $bank" : "")),
                    const SizedBox(height: 12),
                    const Text("TOTAL:", style: TextStyle(fontWeight: FontWeight.bold)),
                    Text("Rp $totalPrice", style: const TextStyle(color: Colors.green)),
                  ],
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: 200,
              child: ElevatedButton(
                onPressed: () async {
                  final user = FirebaseAuth.instance.currentUser;
                  if (user == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Anda belum login")),
                    );
                    return;
                  }

                  // ✅ Simpan transaksi ke Firestore
                  await FirebaseFirestore.instance.collection('transactions').add({
                    'userId': user.uid,
                    'items': [
                      {
                        'name': product.name,
                        'quantity': quantity,
                        'price': product.price,
                      }
                    ],
                    'total': totalPrice,
                    'paymentMethod': paymentMethod,
                    'bank': bank,
                    'address': address,
                    'status': 'Menunggu Pembayaran',
                    'timestamp': Timestamp.now(),
                  });

                  // ✅ Arahkan ke halaman sukses
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const SuccessScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text("Konfirmasi", style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

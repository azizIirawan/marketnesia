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
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Konfirmasi Pembayaran",
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.green.shade700,
        elevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 6,
                  shadowColor: Colors.green.shade200,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _infoRow(Icons.location_on, "Alamat", address),
                        const Divider(height: 28),
                        _infoRow(Icons.payment, "Metode Pembayaran",
                            paymentMethod + (bank != null ? " - $bank" : "")),
                        const Divider(height: 28),
                        _infoRow(Icons.attach_money, "Total",
                            "Rp $totalPrice", highlight: true),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                ElevatedButton.icon(
                  onPressed: () async {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Anda belum login")),
                      );
                      return;
                    }

                    await FirebaseFirestore.instance
                        .collection('transactions')
                        .add({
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

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SuccessScreen()),
                    );
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text("Konfirmasi Pembayaran",
                      style: TextStyle(fontSize: 18)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String title, String value,
      {bool highlight = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.green.shade700),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  color: highlight ? Colors.green.shade700 : Colors.black87,
                  fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

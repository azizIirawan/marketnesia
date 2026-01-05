import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class TransactionScreen extends StatelessWidget {
  final String transactionId;

  const TransactionScreen({super.key, required this.transactionId});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final dateFormat = DateFormat('dd MMMM yyyy, HH:mm'); // aman tanpa 'id_ID'

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Transaksi"),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('transactions')
            .doc(transactionId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Transaksi tidak ditemukan."));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
          final items = (data['items'] ?? []) as List<dynamic>;

          final total = data['total'] ?? 0;
          final status = data['status'] ?? '-';
          final paymentMethod = data['paymentMethod'] ?? '-';
          final timestamp = (data['timestamp'] as Timestamp?)?.toDate();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Total: ${currencyFormat.format(total)}",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text("Status: $status"),
                Text("Metode Pembayaran: $paymentMethod"),
                Text("Tanggal: ${timestamp != null ? dateFormat.format(timestamp) : '-'}"),
                const Divider(height: 32),
                const Text("Item:", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (items.isEmpty)
                  const Text("Tidak ada item dalam transaksi ini."),
                ...items.map((i) {
                  final name = i['name'] ?? '-';
                  final qty = i['quantity'] ?? 0;
                  final price = i['price'] ?? 0;
                  final subtotal = price * qty;

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(name),
                    subtitle: Text("Jumlah: $qty"),
                    trailing: Text(currencyFormat.format(subtotal)),
                  );
                }).toList(),
              ],
            ),
          );
        },
      ),
    );
  }
}

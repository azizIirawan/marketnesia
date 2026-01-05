import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Silakan login untuk melihat riwayat transaksi")),
      );
    }

    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final dateFormat = DateFormat("dd MMM yyyy HH:mm", "id_ID");

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('transactions')
            .where('userId', isEqualTo: user.uid)
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Belum ada transaksi'));
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final items = (data['items'] ?? []) as List<dynamic>;
              final total = (data['total'] ?? 0) as int;
              final status = data['status'] ?? 'tidak diketahui';
              final paymentMethod = data['paymentMethod'] ?? 'tidak diketahui';
              final timestamp = data['timestamp'];

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(currencyFormat.format(total)),
                  subtitle: Text(
                    "Status: $status | Metode: $paymentMethod\n" +
                        items.map((i) {
                          final name = i['name'] ?? 'Produk';
                          final qty = i['quantity'] ?? 0;
                          return "$name x$qty";
                        }).join(", "),
                  ),
                  trailing: Text(
                    (timestamp != null && timestamp is Timestamp)
                        ? dateFormat.format(timestamp.toDate())
                        : '',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  // ❌ Tidak ada onTap → History hanya overview
                ),
              );
            },
          );
        },
      ),
    );
  }
}

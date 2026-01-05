import 'package:flutter/material.dart';
import '../models/product.dart';
import 'confirmation_screen.dart';

class PaymentScreen extends StatefulWidget {
  final Product product;
  final int quantity;

  const PaymentScreen({
    super.key,
    required this.product,
    required this.quantity,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String? selectedMethod;
  String? selectedBank;
  final TextEditingController addressController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final totalPrice = widget.product.price * widget.quantity;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Payment", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Ringkasan transaksi
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        widget.product.imageUrl,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.product.name,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text("Jumlah: ${widget.quantity}"),
                          Text("Total: Rp $totalPrice",
                              style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.green,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Input alamat
            TextField(
              controller: addressController,
              decoration: const InputDecoration(
                labelText: "Alamat Pengiriman",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            // COD
            Container(
              decoration: BoxDecoration(
                color: Colors.lightGreen,
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListTile(
                leading: const Icon(Icons.delivery_dining, color: Colors.white),
                title: const Text("Cash on Delivery",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                trailing: selectedMethod == "COD"
                    ? const Icon(Icons.check_circle, color: Colors.white)
                    : null,
                onTap: () {
                  setState(() {
                    selectedMethod = "COD";
                    selectedBank = null;
                  });
                },
              ),
            ),
            const SizedBox(height: 12),

            // Transfer Bank
            Container(
              decoration: BoxDecoration(
                color: Colors.lightGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ExpansionTile(
                leading: const Icon(Icons.account_balance, color: Colors.white),
                title: const Text("Transfer Bank",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                initiallyExpanded: selectedMethod == "Transfer",
                onExpansionChanged: (expanded) {
                  if (expanded) {
                    setState(() => selectedMethod = "Transfer");
                  }
                },
                children: [
                  RadioListTile<String>(
                    title: const Text("BANK BRI"),
                    value: "BRI",
                    groupValue: selectedBank,
                    onChanged: (val) => setState(() => selectedBank = val),
                  ),
                  RadioListTile<String>(
                    title: const Text("Mandiri"),
                    value: "Mandiri",
                    groupValue: selectedBank,
                    onChanged: (val) => setState(() => selectedBank = val),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Tombol Konfirmasi
            SizedBox(
              width: 200,
              child: ElevatedButton.icon(
                onPressed: () {
                  if (selectedMethod == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Pilih metode pembayaran dulu")),
                    );
                    return;
                  }
                  if (selectedMethod == "Transfer" && selectedBank == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Pilih bank dulu")),
                    );
                    return;
                  }
                  if (addressController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Isi alamat pengiriman dulu")),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ConfirmationScreen(
                        product: widget.product,
                        quantity: widget.quantity,
                        paymentMethod: selectedMethod!,
                        bank: selectedBank,
                        address: addressController.text,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text("Konfirmasi", style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

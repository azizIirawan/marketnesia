import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import '../screens/cart_screen.dart';
import '../screens/history_screen.dart';
import '../screens/transaction_list_screen.dart';
import '../screens/login_screen.dart';
import '../screens/profile_screen.dart';
import '../providers/cart_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<Product> allProducts = [
    Product(id: '1', name: 'Keripik Pisang', price: 10000, imageUrl: 'assets/images/pisang.png', stock: 40),
    Product(id: '2', name: 'Beras Organik', price: 20000, imageUrl: 'assets/images/beras.png', stock: 50),
    Product(id: '3', name: 'Tas Ecoprint', price: 48000, imageUrl: 'assets/images/tas.png', stock: 100),
    Product(id: '4', name: 'Donat Ubi', price: 14000, imageUrl: 'assets/images/donat.png', stock: 20),
    Product(id: '5', name: 'Kopi Gayo', price: 15000, imageUrl: 'assets/images/kopi.png', stock: 50),
    Product(id: '6', name: 'Tenun NTT', price: 80000, imageUrl: 'assets/images/tenun_NTT.png', stock: 50),
    Product(id: '7', name: 'Keripik Tempe', price: 10000, imageUrl: 'assets/images/tempe.png', stock: 10),
    Product(id: '8', name: 'Martabak Manis', price: 40000, imageUrl: 'assets/images/martabak.png', stock: 20),
    Product(id: '9', name: 'Roti', price: 15000, imageUrl: 'assets/images/roti.png', stock: 100),
    Product(id: '10', name: 'Es Kopi', price: 10000, imageUrl: 'assets/images/es_kopi.png', stock: 10),
    Product(id: '11', name: 'Sambal Kemasan', price: 10000, imageUrl: 'assets/images/sambel.png', stock: 50),
    Product(id: '12', name: 'Teh Herbal', price: 10000, imageUrl: 'assets/images/teh.png', stock: 10),
    Product(id: '13', name: 'Abon', price: 10000, imageUrl: 'assets/images/abon.png', stock: 10),
    Product(id: '14', name: 'Kue Kering Kacang', price: 10000, imageUrl: 'assets/images/kue_kacang.png', stock: 10),

  ];

  List<Product> filteredProducts = [];

  @override
  void initState() {
    super.initState();
    filteredProducts = allProducts;
  }

  void updateSearch(String query) {
    setState(() {
      filteredProducts = allProducts
          .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xffF4F6F8),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              "assets/images/logo.png",
              height: 40,
            ),
            const SizedBox(width: 1),
            const Text(
              'MARKETNESIA',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green, Colors.teal],
            ),
          ),
        ),
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, _) => Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CartScreen()),
                    );
                  },
                ),
                if (cart.totalItems > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${cart.totalItems}',
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
            icon: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: Colors.green),
            ),
          ),
        ],
      ),

      drawer: _buildDrawer(user),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSearchBox(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(
              "Produk Unggulan",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: _buildProductGrid()),
        ],
      ),
    );
  }

  Widget _buildSearchBox() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 8),
          ],
        ),
        child: TextField(
          onChanged: updateSearch,
          decoration: const InputDecoration(
            hintText: 'Cari produk...',
            prefixIcon: Icon(Icons.search),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildProductGrid() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        childAspectRatio: 0.75,
      ),
      itemCount: filteredProducts.length,
      itemBuilder: (context, index) {
        return ProductCard(product: filteredProducts[index]);
      },
    );
  }

  Widget _buildDrawer(User? user) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green, Colors.teal],
              ),
            ),
            accountName: const Text("Pengguna Marketnesia"),
            accountEmail: Text(user?.email ?? "-"),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 40, color: Colors.green),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Beranda'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Riwayat'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('Transaksi'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const TransactionListScreen(),
              ),
            ),
          ),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout'),
            onTap: () => logout(context),
          ),
        ],
      ),
    );
  }
}

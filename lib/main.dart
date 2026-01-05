import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart'; // ✅ penting
import 'providers/cart_provider.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';

const firebaseConfig = FirebaseOptions(
  apiKey: "AIzaSyAdk5tgYf1h2GfC9Vf36Bja6lhhqbOJ9lw",
  authDomain: "marketnesia-86df3.firebaseapp.com",
  projectId: "marketnesia-86df3",
  storageBucket: "marketnesia-86df3.appspot.com",
  messagingSenderId: "425080217826",
  appId: "1:425080217826:web:a3656d52ed58a888f3febb",
  measurementId: "G-P5NX11VC03",
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await Firebase.initializeApp(options: firebaseConfig);

  runApp(const MarketnesiaApp());
}

class MarketnesiaApp extends StatelessWidget {
  const MarketnesiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()), // ✅ tidak merah lagi
      ],
      child: MaterialApp(
        title: 'MARKETNESIA',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(primarySwatch: Colors.green),
        home: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasData) {
              return const DashboardScreen();
            }
            return const LoginScreen();
          },
        ),
      ),
    );
  }
}

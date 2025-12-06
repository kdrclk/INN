
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:myapp/firebase_options.dart';
import 'package:myapp/providers/theme_provider.dart'; // Doğru ThemeProvider'ı içe aktar
import 'package:myapp/screens/dashboard_screen.dart';
import 'package:myapp/theme/app_theme.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(), // lib/providers içindeki sınıfı kullan
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Provider'dan gelen tema verisini dinle
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Endüstriyel IoT Takip',
      theme: AppTheme.lightTheme,       // Açık tema olarak ayarla
      darkTheme: AppTheme.darkTheme,      // Koyu tema olarak ayarla
      themeMode: themeProvider.themeMode, // Tema modunu provider'dan al
      home: const DashboardScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/providers/lead_provider.dart';
import '/screens/lead_list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MiniLeadApp());
}

class MiniLeadApp extends StatelessWidget {
  const MiniLeadApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LeadProvider(),
      child: Consumer<LeadProvider>(
        builder: (context, provider, _) {
          return MaterialApp(
            title: 'Mini Lead Manager',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorSchemeSeed: Colors.indigo,
              brightness: Brightness.light,
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorSchemeSeed: Colors.indigo,
              brightness: Brightness.dark,
            ),
            themeMode: provider.isDark ? ThemeMode.dark : ThemeMode.light,
            home: const LeadListScreen(),
          );
        },
      ),
    );
  }
}

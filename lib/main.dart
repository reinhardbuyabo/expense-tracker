import 'package:expense_tracker/database/expense_database.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await FinanceDatabase.initialize();
  runApp(
    ChangeNotifierProvider(
      create: (context) => FinanceDatabase(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Excalifont',
      ),
      home: const HomePage(),
    );
  }
}

import 'package:flutter/material.dart';

import 'screen/contact_form.dart';
import 'screen/contact_list.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const ContactList(),
      debugShowCheckedModeBanner: false,
      title: 'Aplikasi Kontak',
      theme: ThemeData(
        useMaterial3: true,
      )
    );
  }
}

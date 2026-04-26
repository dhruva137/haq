import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:haq/app/router.dart';
import 'package:haq/app/theme.dart';
import 'package:google_fonts/google_fonts.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: HAQApp()));
}

class HAQApp extends StatelessWidget {
  const HAQApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'HAQ — Gig Worker Rights',
      debugShowCheckedModeBanner: false,
      theme: HaqTheme.theme,
      routerConfig: RakshakRouter.router,
    );
  }
}

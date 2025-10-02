import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: GestureDetector(
          onTap: () async {
            await SessionData.logout();
            context.goNamed('login-page');
          } ,
          child: const Text('Logout'),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../presentation/authentication_screen/authentication_screen.dart';
import '../presentation/home_page/home_page.dart'; // or your main screen with navbar

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const AuthenticationScreen(); // NO NAVBAR
    } else {
      return const HomePage(); // WITH NAVBAR
    }
  }
}
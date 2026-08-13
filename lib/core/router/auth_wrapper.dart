import 'package:diet_cure/core/models/app_user.dart';
import 'package:diet_cure/core/providers/auth_provider.dart';
import 'package:diet_cure/screens/client_onboarding_page.dart';
import 'package:diet_cure/screens/client_screen.dart';
import 'package:diet_cure/screens/dietitian_screen.dart';
import 'package:diet_cure/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AuthWrapper extends StatelessWidget{
    const AuthWrapper({super.key});

    @override
    Widget build(BuildContext context){
        return Consumer<AuthProvider>(
            builder: (context, authProvider, _){
                if(authProvider.status == AuthStatus.initial || 
                    authProvider.status == AuthStatus.unauthenticated ||
                    authProvider.currentUser == null ||
                    authProvider.currentUser!.role == UserRole.unknown){
                  return const LoginScreen();
                }
                
                return switch(authProvider.currentUser!.role){
                  UserRole.dietitian => const DietitianScreen(),
                  UserRole.client => const ClientOnboardingPage(),
                  UserRole.unknown => const LoginScreen(),
                };
            }
        );
    }
}
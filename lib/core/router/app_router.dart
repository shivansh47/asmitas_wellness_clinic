import 'package:diet_cure/core/models/app_user.dart';
import 'package:diet_cure/core/providers/auth_provider.dart';
import 'package:diet_cure/screens/client_onboarding_page.dart';
import 'package:diet_cure/screens/diet_plan_screen.dart';
import 'package:diet_cure/screens/dietitian_screen.dart';
import 'package:diet_cure/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class AppRouter {
  static GoRouter router(BuildContext context){
    final auth = Provider.of<AuthProvider>(context, listen: false);

     return GoRouter(
      refreshListenable: auth,
      redirect: (context, state){
        final auth = Provider.of<AuthProvider>(context, listen: false);
        final isLogin = state.fullPath == '/login';

        if(auth.status == AuthStatus.unauthenticated || auth.currentUser == null){
          return isLogin ? null : '/login';
        }

        if(auth.currentUser!.role == UserRole.unknown){
          return isLogin ? null : '/login';
        }

        if(isLogin){
          return auth.currentUser!.role == UserRole.dietitian ? '/dietitian' : '/client';
        }

        return null;
      },
      routes: [
        GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
        GoRoute(path: '/dietitian', builder: (context, state) => const DietitianScreen()),
        GoRoute(path: '/client', builder: (context, state) => const DietPlanScreen()),
        GoRoute(path: '/client/:uid', builder: (context, state) {
          final uid = state.pathParameters['uid'];
          return DietPlanScreen(uid: uid);
        })
      ]
    );
  }
}
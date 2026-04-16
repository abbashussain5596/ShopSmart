import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/repository/auth_repository.dart';
import 'features/auth/screen/login_screen.dart';
import 'features/products/screens/product_list_screen.dart';
import 'home_screen.dart';

void main() {
  runApp(
    ProviderScope(                    // Riverpod — manages products feature
      child: MultiBlocProvider(
        providers: [
          BlocProvider(               // BLoC — manages auth feature
            create: (_) => AuthBloc(
              authRepository: AuthRepository(),
            ),
          ),
          // 🔜 Add CartBloc here when you build the cart feature (Provider)
          // BlocProvider(create: (_) => CartBloc()),
        ],
        child: const ShopSmartApp(),
      ),
    ),
  );
}

class ShopSmartApp extends StatelessWidget {
  const ShopSmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        title: 'ShopSmart',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        initialRoute: '/login',
        routes: {
          '/login': (_) => const LoginScreen(),
          '/home': (_) => const HomeScreen()
        },
    );
  }
}
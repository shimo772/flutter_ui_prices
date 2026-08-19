import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_ui_prices/cubit/cubit.dart';
import 'package:flutter_ui_prices/network/dio_helper.dart';
import 'package:flutter_ui_prices/main_screen.dart';

// إنشاء المفتاح العالمي
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  DioHelper.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'أسعار الذهب والفضة',
      theme: ThemeData.dark(),
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey, 
      home: BlocProvider(
        create: (context) => MainCubit()..getBothPrices(),
        child: const MainScreen(),
      ),
    );
  }
}

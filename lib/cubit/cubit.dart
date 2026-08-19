// lib/cubit/cubit.dart

import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_ui_prices/cubit/state.dart';
import 'package:flutter_ui_prices/details_screen.dart';
import 'package:flutter_ui_prices/main.dart';
import 'package:flutter_ui_prices/network/dio_helper.dart';

class MainCubit extends Cubit<States> {
  MainCubit() : super(InitState()) {
    _startAutoRefresh(); // بدء التحديث التلقائي عند الإنشاء
  }

  static MainCubit get(BuildContext context) => BlocProvider.of(context);

  // ============================================================
  //  المتغيرات
  // ============================================================

  double? goldD;
  int? goldI;
  double? silverD;
  int? silverI;

  String? _goldError;
  String? _silverError;
  bool _isLoadingGold = false;
  bool _isLoadingSilver = false;

  // ✅ متغيرات التحديث التلقائي
  Timer? _autoRefreshTimer;
  bool _isAutoRefreshEnabled = true;

  // ============================================================
  //  Getters
  // ============================================================

  String? get goldError => _goldError;
  String? get silverError => _silverError;
  bool get isLoadingGold => _isLoadingGold;
  bool get isLoadingSilver => _isLoadingSilver;
  bool get isAutoRefreshEnabled => _isAutoRefreshEnabled;

  // ============================================================
  //  دوال التنقل ✅
  // ============================================================

  /// ✅ التنقل إلى شاشة التفاصيل
  void navigateToDetails(String metal, double price) {
    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (context) => DetailsScreen(metal: metal, price: price),
      ),
    );
  }

  /// ✅ التنقل إلى شاشة التفاصيل مع إزالة الشاشة الحالية
  void navigateToDetailsReplacement(String metal, double price) {
    navigatorKey.currentState?.pushReplacement(
      MaterialPageRoute(
        builder: (context) => DetailsScreen(metal: metal, price: price),
      ),
    );
  }

  /// ✅ العودة إلى الشاشة السابقة
  void goBack() {
    navigatorKey.currentState?.pop();
  }

  // ============================================================
  //  دوال عرض الـ SnackBar و Dialog
  // ============================================================

  /// ✅ عرض SnackBar من الـ Cubit
  void showSnackBar(String message, {Color? color}) {
    final context = navigatorKey.currentContext;
    if (context == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color ?? Colors.blue,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  /// ✅ عرض Dialog من الـ Cubit
  void showPriceDialog(String metal, double price) {
    final context = navigatorKey.currentContext;
    if (context == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('💰 سعر $metal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '\$${price.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.orangeAccent,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'آخر تحديث: ${DateTime.now().toLocal().toString().substring(0, 19)}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  /// ✅ بدء التحديث التلقائي كل دقيقة
  void _startAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (_isAutoRefreshEnabled) {
        print('🔄 تحديث تلقائي للأسعار: ${DateTime.now()}');
        getBothPrices();
      }
    });
    print('✅ تم تفعيل التحديث التلقائي (كل دقيقة)');
  }

  /// ✅ تشغيل التحديث التلقائي
  void enableAutoRefresh() {
    if (!_isAutoRefreshEnabled) {
      _isAutoRefreshEnabled = true;
      print('✅ تم تشغيل التحديث التلقائي');
      getBothPrices(); // تحديث فوري عند التشغيل
    }
  }

  /// ✅ إيقاف التحديث التلقائي
  void disableAutoRefresh() {
    if (_isAutoRefreshEnabled) {
      _isAutoRefreshEnabled = false;
      print('⏸️ تم إيقاف التحديث التلقائي');
    }
  }

  /// ✅ تبديل حالة التحديث التلقائي (تشغيل/إيقاف)
  void toggleAutoRefresh() {
    if (_isAutoRefreshEnabled) {
      disableAutoRefresh();
    } else {
      enableAutoRefresh();
    }
  }

  // ============================================================
  //  دوال جلب الأسعار
  // ============================================================

  Future<void> getGoldPrice() async {
    if (_isLoadingGold) return;

    try {
      _isLoadingGold = true;
      _goldError = null;
      emit(LoadingGoldState());

      final value = await DioHelper.getData('XAU/USD');

      if (value.data != null && value.data['price'] != null) {
        goldD = (value.data['price'] as num).toDouble();
        goldI = goldD?.round();
        print('💰 سعر الذهب: \$ $goldI');
        emit(GoldPriceLoadedState(price: goldD!, priceInt: goldI!));
      } else {
        throw Exception('بيانات غير صالحة');
      }
      
    } catch (error) {
      _goldError = error.toString().replaceAll('Exception: ', '');
      print('❌ خطأ الذهب: $_goldError');
      emit(GoldPriceErrorState(_goldError!));
    } finally {
      _isLoadingGold = false;
    }
  }

  Future<void> getSilverPrice() async {
    if (_isLoadingSilver) return;

    try {
      _isLoadingSilver = true;
      _silverError = null;
      emit(LoadingSilverState());

      final value = await DioHelper.getData('XAG/USD');

      if (value.data != null && value.data['price'] != null) {
        silverD = (value.data['price'] as num).toDouble();
        silverI = silverD?.round();
        print('🥈 سعر الفضة: \$ $silverI');
        emit(SilverPriceLoadedState(price: silverD!, priceInt: silverI!));
      } else {
        throw Exception('بيانات غير صالحة');
      }
    } catch (error) {
      _silverError = error.toString().replaceAll('Exception: ', '');
      print('❌ خطأ الفضة: $_silverError');
      emit(SilverPriceErrorState(_silverError!));
    } finally {
      _isLoadingSilver = false;
    }
  }

  Future<void> getBothPrices() async {
    try {
      emit(LoadingBothPricesState());
      await Future.wait([getGoldPrice(), getSilverPrice()]);

      if (goldI != null && silverI != null) {
        emit(
          BothPricesLoadedState(
            goldPrice: goldD ?? 0,
            silverPrice: silverD ?? 0,
          ),
        );
      }
    } catch (error) {
      emit(PriceErrorState(error.toString()));
    }
  }

  // ============================================================
  //  دورة الحياة
  // ============================================================

  @override
  Future<void> close() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = null;
    print('🛑 تم إيقاف التحديث التلقائي');
    return super.close();
  }
}

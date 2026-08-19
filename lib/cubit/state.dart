
// ============================================================
//  الحالة الأساسية
// ============================================================

abstract class States {}

class InitState extends States {}

// ============================================================
//  حالات التحميل
// ============================================================

class LoadingGoldState extends States {}

class LoadingSilverState extends States {}

class LoadingBothPricesState extends States {}

// ============================================================
//  حالات النجاح
// ============================================================

class GoldPriceLoadedState extends States {
  final double price;
  final int priceInt;

  GoldPriceLoadedState({required this.price, required this.priceInt});
}

class SilverPriceLoadedState extends States {
  final double price;
  final int priceInt;

  SilverPriceLoadedState({required this.price, required this.priceInt});
}

class BothPricesLoadedState extends States {
  final double goldPrice;
  final double silverPrice;

  BothPricesLoadedState({required this.goldPrice, required this.silverPrice});
}

// ============================================================
//  حالات الخطأ
// ============================================================

class GoldPriceErrorState extends States {
  final String message;

  GoldPriceErrorState(this.message);
}

class SilverPriceErrorState extends States {
  final String message;

  SilverPriceErrorState(this.message);
}

class PriceErrorState extends States {
  final String message;

  PriceErrorState(this.message);
}


class NoDataState extends States {}

// ✅ حالة تغيير التحديث التلقائي
class AutoRefreshToggledState extends States {
  final bool enabled;
  final String message;

  AutoRefreshToggledState({required this.enabled, required this.message});
}


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_ui_prices/cubit/cubit.dart';
import 'package:flutter_ui_prices/cubit/state.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MainCubit()..getBothPrices(),
      child: BlocConsumer<MainCubit, States>(
        listener: _handleStates,
        builder: _buildScreen,
      ),
    );
  }

  void _handleStates(BuildContext context, States state) {
    if (state is GoldPriceErrorState) {
      _showErrorSnackBar(context, '❌ الذهب: ${state.message}');
    }
    if (state is SilverPriceErrorState) {
      _showErrorSnackBar(context, '❌ الفضة: ${state.message}');
    }
  }

  Widget _buildScreen(BuildContext context, States state) {
    final cubit = MainCubit.get(context);

    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: _buildAppBar(context, cubit),
      body: _buildBody(context, cubit, state),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, MainCubit cubit) {
    return AppBar(
      backgroundColor: Colors.black,
      elevation: 0,
      title: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(width: 50),
          Text(
            "TODAY",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 24,
              shadows: [
                Shadow(
                  color: Colors.white24,
                  offset: Offset(0, 0),
                  blurRadius: 5,
                ),
              ],
            ),
          ),
          Text(
            " PRICE",
            style: TextStyle(
              color: Colors.orangeAccent,
              fontWeight: FontWeight.bold,
              fontSize: 24,
              shadows: [
                Shadow(
                  color: Colors.orange,
                  offset: Offset(1, 1),
                  blurRadius: 5,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // زر التحديث التلقائي
        IconButton(
          icon: Icon(
            cubit.isAutoRefreshEnabled ? Icons.timer : Icons.timer_off,
            color: cubit.isAutoRefreshEnabled
                ? Colors.green
                : Colors.red, 
            size: 24,
          ),
          tooltip: cubit.isAutoRefreshEnabled
              ? 'إيقاف التحديث التلقائي'
              : 'تشغيل التحديث التلقائي',
          onPressed: () {
            cubit.toggleAutoRefresh(); 
            final message = cubit.isAutoRefreshEnabled
                ? '✅ التحديث التلقائي مفعل'
                : '⏸️ التحديث التلقائي متوقف';
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(message),
                backgroundColor: cubit.isAutoRefreshEnabled
                    ? Colors.green[800]
                    : Colors.red[800],
                duration: const Duration(seconds: 2),
              ),
            );
          },
        ),
        //  زر التحديث اليدويهنا 
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: () => MainCubit.get(context).getBothPrices(),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context, MainCubit cubit, States state) {
    if (state is LoadingBothPricesState ||
        state is LoadingGoldState ||
        state is LoadingSilverState) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.orangeAccent),
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12.0),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildPriceCard(
                        context: context,
                        title: "Gold",
                        imagePath: "images/gold.png",
                        color: Colors.orangeAccent,
                        price: cubit.goldI,
                        isLoading: state is LoadingGoldState,
                        error: cubit.goldError,
                        onTap: () {
                          // التنقل إلى شاشة التفاصيل عند النقر
                          if (cubit.goldD != null) {
                            cubit.navigateToDetails('Gold', cubit.goldD!);
                          }
                        },
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 280,
                      color: Colors.grey[800],
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    Expanded(
                      child: _buildPriceCard(
                        context: context,
                        title: "Silver",
                        imagePath: "images/silver.webp",
                        color: Colors.white,
                        price: cubit.silverI,
                        isLoading: state is LoadingSilverState,
                        error: cubit.silverError,
                        onTap: () {
                          //  التنقل إلى شاشة التفاصيل عند النقر
                          if (cubit.silverD != null) {
                            cubit.navigateToDetails('Silver', cubit.silverD!);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () {
                    cubit.getSilverPrice();
                    cubit.getGoldPrice();
                  },
                  icon: Icon(
                    Icons.refresh,
                    color: Colors.white.withOpacity(0.7),
                    size: 17,
                  ),
                  label: Text(
                    'تحديث',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPriceCard({
    required BuildContext context,
    required String title,
    required String imagePath,
    required Color color,
    required int? price,
    required bool isLoading,
    required String? error,
    VoidCallback? onTap, 
  }) {
    final screenWidth = MediaQuery.of(context).size.width;

    return GestureDetector(
      onTap: onTap, 
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            imagePath,
            height: 100,
            width: screenWidth * 0.3,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                height: 100,
                width: screenWidth * 0.3,
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  title == "Gold" ? Icons.emoji_events : Icons.circle,
                  color: color,
                  size: 50,
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          FittedBox(
            child: Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 36,
                shadows: [
                  Shadow(
                    color: color.withOpacity(0.3),
                    offset: const Offset(1, 1),
                    blurRadius: 5,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildPriceText(
            context: context,
            price: price,
            isLoading: isLoading,
            error: error,
            color: color,
          ),
        ],
      ),
    );
  }

  Widget _buildPriceText({
    required BuildContext context,
    required int? price,
    required bool isLoading,
    required String? error,
    required Color color,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (isLoading) {
      return const SizedBox(
        height: 30,
        width: 30,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Colors.orangeAccent,
        ),
      );
    }

    if (error != null) {
      return GestureDetector(
        onTap: () {
          final cubit = MainCubit.get(context);
          final isGold = color == Colors.orangeAccent;
          isGold ? cubit.getGoldPrice() : cubit.getSilverPrice();
        },
        child: Tooltip(
          message: 'انقر لإعادة المحاولة',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: 20),
              const SizedBox(width: 4),
              Text(
                'خطأ',
                style: TextStyle(color: Colors.red, fontSize: screenWidth / 20),
              ),
            ],
          ),
        ),
      );
    }

    return FittedBox(
      child: Text(
        price != null ? "$price 💲" : "---",
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 28,
          shadows: [
            Shadow(
              color: color.withOpacity(0.3),
              offset: const Offset(1, 1),
              blurRadius: 5,
            ),
          ],
        ),
      ),
    );
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red[900],
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taxi_booking/components/drawer_component.dart';
import 'package:taxi_booking/screens/DashBoardVehicles.dart';
import 'package:taxi_booking/screens/EditProfileScreen.dart';
import 'package:taxi_booking/screens/RideListScreen.dart';
import 'package:taxi_booking/screens/WalletScreen.dart';
import 'package:taxi_booking/utils/Colors.dart';
import 'package:taxi_booking/utils/provider.dart';
import 'nav_bar.dart';

class HomeView extends ConsumerWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pageController = ref.watch(homeTabControllerProvider);
    final currentIndex = ref.watch(currentTabIndexProvider);
    DateTime? currentBackPressTime;

    Future<bool> _onWillPop() async {
      final now = DateTime.now();

      // If not on home screen, navigate to home
      if (currentIndex != 0) {
        ref.read(currentTabIndexProvider.notifier).state = 0;
        pageController.jumpToPage(0);
        return false;
      }

      // If on home screen, check for double tap to exit
      if (currentBackPressTime == null ||
          now.difference(currentBackPressTime!) > const Duration(seconds: 2)) {
        currentBackPressTime = now;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Press back again to exit'),
            duration: Duration(seconds: 2),
          ),
        );
        return false;
      }
      return true;
    }

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: primaryColor,
        body: Column(
          children: [
            Expanded(
              child: PageView(
                controller: pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  DashboardVehicles(),
                  RideListScreen(),
                  WalletScreen(),
                  DrawerComponent(),
                ],
              ),
            ),
            NavBar(
              currentIndex: currentIndex,
              onTap: (index) {
                ref.read(currentTabIndexProvider.notifier).state = index;
                pageController.jumpToPage(index);
              },
            ),
          ],
        ),
      ),
    );
  }
}

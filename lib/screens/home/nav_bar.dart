import 'package:flutter/material.dart';
import 'package:taxi_booking/utils/Colors.dart';
import 'package:taxi_booking/utils/Constants.dart';
import 'nav_item.dart';

class NavBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;

  const NavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  _NavBarState createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      child: Container(
        color: Colors.black,
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              color: white,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 0.4,
                    width: double.infinity,
                    color: navIconDefaultColor,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12), // 16
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Stack(
                          children: [
                            // Nav Items
                            Padding(
                              padding: const EdgeInsets.only(top: 7), // 12
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  _buildNavItem(
                                    0,
                                    'Home',
                                    'assets/NavIcons/home-sel.svg',
                                    'assets/NavIcons/home.svg',
                                  ),
                                  _buildNavItem(
                                    1,
                                    'Orders',
                                    'assets/NavIcons/orders-sel.svg',
                                    'assets/NavIcons/orders.svg',
                                  ),
                                  // _buildShopItem(),
                                  _buildNavItem(
                                    2,
                                    'Wallet',
                                    'assets/NavIcons/wallet-sel.svg',
                                    'assets/NavIcons/wallet.svg',
                                  ),
                                  _buildNavItem(
                                    3,
                                    'Account',
                                    'assets/NavIcons/user-sel.svg',
                                    'assets/NavIcons/user.svg',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    String label,
    String icon,
    String unSelectedIcon,
  ) {
    return Flexible(
      child: Semantics(
        button: true,
        label: '$label Navigation',
        child: NavItem(
          iconData: icon,
          unSelectedIcon: unSelectedIcon,
          label: label,
          isHighlighted: widget.currentIndex == index,
          onTap: () => widget.onTap(index),
        ),
      ),
    );
  }

  Widget _buildShopItem() {
    return Flexible(
      child: Semantics(
        button: true,
        label: 'Shop Navigation',
        child: GestureDetector(
          onTap: () => widget.onTap(2),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'SHOP',
              style: TextStyle(
                color: widget.currentIndex == 2 ? primaryColor : white,
                fontSize: 16,
                fontFamily: fontFamily,
                fontWeight: widget.currentIndex == 2
                    ? FontWeight.w600
                    : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:taxi_booking/utils/Colors.dart';
import 'package:taxi_booking/utils/Constants.dart';

class NavItem extends ConsumerStatefulWidget {
  final String iconData;
  final String unSelectedIcon;
  final String label;
  final bool isHighlighted;
  final VoidCallback onTap;

  const NavItem({
    super.key,
    required this.iconData,
    required this.unSelectedIcon,
    required this.label,
    this.isHighlighted = false,
    required this.onTap,
  });

  @override
  _NavItemState createState() => _NavItemState();
}

class _NavItemState extends ConsumerState<NavItem> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.translucent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ColorFiltered(
            colorFilter: ColorFilter.mode(
              widget.isHighlighted ? primaryColor : navIconDefaultColor,
              BlendMode.srcIn,
            ),
            child: SvgPicture.asset(
              widget.isHighlighted ? widget.iconData : widget.unSelectedIcon,
            ),
          ),
          SizedBox(height: 2),
          Text(
            widget.label,
            style: TextStyle(
              color: widget.isHighlighted ? primaryColor : navIconDefaultColor,
              fontSize: 12,
              fontFamily: fontFamily,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

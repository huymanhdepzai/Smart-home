import 'package:flutter/material.dart';
import 'package:domus/config/size_config.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:domus/config/app_colors.dart'; // chỉnh đúng đường dẫn AppColors của bạn

class MenuListItems extends StatelessWidget {
  final String iconPath;
  final String itemName;
  final VoidCallback function;

  const MenuListItems({
    Key? key,
    required this.iconPath,
    required this.itemName,
    required this.function,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isLogout = itemName == 'Đăng xuất';

    return Material(
      color: isLogout ? AppColors.mainColor : Colors.transparent,
      borderRadius: BorderRadius.circular(0),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: function,
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: getProportionateScreenHeight(8),
            horizontal: getProportionateScreenWidth(8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (!isLogout)
                SvgPicture.asset(
                  iconPath,
                  width: 18,
                  height: 18,
                  // Nếu icon SVG của bạn là 1 màu và muốn đổi màu theo logout:
                  // colorFilter: isLogout
                  //     ? const ColorFilter.mode(Colors.white, BlendMode.srcIn)
                  //     : null,
                )
              else
                const Icon(
                  Icons.logout_rounded,
                  size: 18,
                  color: Colors.white,
                ),

              SizedBox(width: getProportionateScreenWidth(10)),
              Expanded(
                child: Text(
                  itemName,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    color: isLogout ? Colors.white : null,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

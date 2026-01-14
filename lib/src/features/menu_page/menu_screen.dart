import 'package:flutter/material.dart';
import 'package:domus/src/features/menu_page/components/body.dart';

import '../../../config/app_colors.dart';

class Menu extends StatelessWidget {
  static String routeName = '/menu-component';
  const Menu({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Drawer(
      backgroundColor: AppColors.backgroundColor,
      child: SafeArea(
        child: Body(),
      ),
    );
  }
}

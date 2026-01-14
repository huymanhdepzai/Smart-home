import 'package:domus/config/size_config.dart';
import 'package:domus/src/features/login_screen/login_screen.dart';
import 'package:flutter/material.dart';

import '../../../../config/app_colors.dart';

class Body extends StatelessWidget {
  const Body({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          SizedBox(
            height: getProportionateScreenHeight(20),
          ),
          Material(
            child: Image.asset('assets/images/splash_img.png'),
            color: Colors.transparent,
          ),
          Text(
            'Sweet & Smart Home',
            style: Theme.of(context).textTheme.displayLarge!.copyWith(
                  color: AppColors.mainColor,
                ),
          ),
          Text(
            'Smart Home có thể thay đổi\ncách bạn sống trong tương lai',
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  color: AppColors.mainColor,
                ),
          ),
          ElevatedButton(
            onPressed: () {
	            Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mainColor, // ✅ màu nền nút
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: Size(
                getProportionateScreenWidth(180),   // ✅ rộng
                getProportionateScreenHeight(40),   // ✅ cao
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30), // <-- Radius
              ),
            ),
            child: Text(
              'Bắt đầu',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white),
            ),
          )
        ],
      ),
    );
  }
}

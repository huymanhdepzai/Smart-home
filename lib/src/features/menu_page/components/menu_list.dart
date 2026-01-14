import 'package:domus/config/app_notice.dart';
import 'package:domus/src/features/login_screen/login_screen.dart';
import 'package:domus/src/features/stats_screen/stats_screen.dart';
import 'package:domus/src/features/savings_screen/savings_screen.dart';
import 'package:flutter/material.dart';
import 'package:domus/config/size_config.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../devices/presentation/devices_screen.dart';
import '../../user/presentation/cubit/user_cubit.dart';
import 'list_tile.dart';
import '../../edit_profile/edit_profile.dart';
import 'members_screen.dart';
import 'notifications_screen.dart';

class MenuList extends StatelessWidget {
  const MenuList({Key? key}) : super(key: key);

  Future<void> _logout(BuildContext context) async {
    context.read<UserCubit>().reset();
    const storage = FlutterSecureStorage();
    await storage.delete(key: 'selected_house');
    await storage.delete(key: 'access_token');
    await storage.delete(key: 'token_type');

    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }

    Navigator.of(context).pushNamedAndRemoveUntil(
      LoginScreen.routeName,
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        MenuListItems(
          iconPath: 'assets/icons/menu_icons/settings.svg',
          itemName: 'Thông tin cá nhân',
          function: () {
            Navigator.pop(context); // đóng drawer
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EditProfile()),
            );
          },
        ),

        SizedBox(height: getProportionateScreenHeight(10)),
        MenuListItems(
          iconPath: 'assets/icons/menu_icons/devices.svg',
          itemName: 'Danh sách thiết bị',
          function: () {
            final selectedHouseId = context.read<UserCubit>().state.maybeWhen(
              loaded: (u) => u.selectedHouse?.id,
              loading: (cached) => cached?.selectedHouse?.id,
              failure: (_, cached) => cached?.selectedHouse?.id,
              orElse: () => null,
            );

            if (selectedHouseId == null) {
              AppNotice.error(context, 'Bạn chưa chọn nhà');
              return;
            }

            Navigator.pop(context); // đóng drawer
            // Navigator.push(
            //   context,
            //   MaterialPageRoute(
            //     builder: (_) => DevicesScreen(houseId: selectedHouseId),
            //   ),
            // );
          },
        ),
        SizedBox(height: getProportionateScreenHeight(10)),
        MenuListItems(
          iconPath: 'assets/icons/menu_icons/faq.svg',
          itemName: 'Thành viên',
          function: () {
            final selectedHouseId = context.read<UserCubit>().state.maybeWhen(
              loaded: (u) => u.selectedHouse?.id,
              loading: (cached) => cached?.selectedHouse?.id,
              failure: (_, cached) => cached?.selectedHouse?.id,
              orElse: () => null,
            );

            if (selectedHouseId == null) {
              AppNotice.error(context, 'Bạn chưa chọn nhà');
              return;
            }

            Navigator.pop(context); // đóng drawer
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MembersScreen(houseId: selectedHouseId),
              ),
            );
          },
        ),
        SizedBox(height: getProportionateScreenHeight(20)),

        MenuListItems(
          iconPath: 'assets/icons/menu_icons/faq.svg', // dùng tạm icon có sẵn
          itemName: 'Đăng xuất',
          function: () async => _logout(context),
        ),
      ],
    );
  }
}

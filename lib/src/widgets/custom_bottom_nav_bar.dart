import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:domus/view/home_screen_view_model.dart';
import '../../../../config/app_colors.dart';

import '../../di.dart';
import '../features/menu_page/components/bloc/members_cubit.dart';
import '../features/rooms/data/presentations/bloc/room_cubit.dart';
import '../features/rooms/data/presentations/components/rooms_management_screen.dart';
import '../features/user/presentation/cubit/user_cubit.dart';

class CustomBottomNavBar extends StatelessWidget {
  const CustomBottomNavBar({
    Key? key,
    required this.model,
  }) : super(key: key);

  final HomeScreenViewModel model;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              blurRadius: 18,
              offset: const Offset(0, 8),
              color: Colors.black.withOpacity(0.10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BottomNavigationBar(
            currentIndex: model.selectedIndex,
            type: BottomNavigationBarType.fixed,
            elevation: 0,
            backgroundColor: Colors.white,
            showSelectedLabels: false,
            showUnselectedLabels: false,
            selectedItemColor: AppColors.mainColor,
            unselectedItemColor: Colors.black45,
            onTap: (index) {
              if (index == 1) {
                final roomsCubit = context.read<RoomsCubit>();

                final userCubit = context.read<UserCubit>();
                final houseId = userCubit.houseIdFromUserState(userCubit.state) ?? '';

                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => MultiBlocProvider(
                      providers: [
                        BlocProvider.value(value: roomsCubit),
                        BlocProvider(create: (_) => sl<MembersCubit>()..fetch(houseId)),
                      ],
                      child: RoomsManagementScreen(houseId: houseId),
                    ),
                  ),
                );
                return;
              }
              model.onItemTapped(index);
            },
            items: const [
              BottomNavigationBarItem(
                label: '',
                icon: _NavIcon(icon: Icons.home_outlined, active: false),
                activeIcon: _NavIcon(icon: Icons.home_rounded, active: true),
              ),
              BottomNavigationBarItem(
                label: '',
                icon: _NavIcon(icon: Icons.apartment_outlined, active: false),
                activeIcon: _NavIcon(icon: Icons.apartment_outlined, active: true),
              ),
              BottomNavigationBarItem(
                label: '',
                icon: _NavIcon(icon: Icons.history_outlined, active: false),
                activeIcon: _NavIcon(icon: Icons.history_rounded, active: true),
              ),
              BottomNavigationBarItem(
                label: '',
                icon: _NavIcon(icon: Icons.person_outline_rounded, active: false),
                activeIcon: _NavIcon(icon: Icons.person_rounded, active: true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final IconData icon;
  final bool active;

  const _NavIcon({required this.icon, required this.active});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.symmetric(horizontal: active ? 14 : 10, vertical: 10),
      decoration: BoxDecoration(
        color: active ? AppColors.mainColor.withOpacity(0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, size: active ? 26 : 24),
    );
  }
}

import 'package:domus/config/size_config.dart';
import 'package:domus/di.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_notice.dart';
import '../menu_page/components/notifications_screen.dart';
import '../menu_page/menu_screen.dart';
import '../notifications/presentation/bloc/invitations_count_cubit.dart';
import '../user/presentation/cubit/user_cubit.dart';
import '../menu_page/components/bloc/members_cubit.dart';
import '../rooms/data/presentations/bloc/room_cubit.dart';
import 'components/room_management_body.dart';

class HomeScreen extends StatelessWidget {
  static String routeName = '/home-component';
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<RoomsCubit>(create: (_) => sl<RoomsCubit>()),
        BlocProvider<MembersCubit>(create: (_) => sl<MembersCubit>()),
        BlocProvider<InvitationsCountCubit>(
          create: (_) => sl<InvitationsCountCubit>(),
        ),
      ],
      child: const _HomeScreenView(),
    );
  }
}

class _HomeScreenView extends StatefulWidget {
  const _HomeScreenView({Key? key}) : super(key: key);

  @override
  State<_HomeScreenView> createState() => _HomeScreenViewState();
}

class _HomeScreenViewState extends State<_HomeScreenView> {
  String? _lastHouseId;

  String? _houseIdFromUserState(UserState state) {
    return state.maybeWhen(
      loaded: (u) => u.selectedHouse?.id,
      loading: (cached) => cached?.selectedHouse?.id,
      failure: (_, cached) => cached?.selectedHouse?.id,
      orElse: () => null,
    );
  }

  Future<void> _fetchAllForHouseIfNeed() async {
    final houseId = _houseIdFromUserState(context.read<UserCubit>().state);
    if (houseId == null || houseId.trim().isEmpty) return;
    if (houseId == _lastHouseId) return;

    _lastHouseId = houseId;

    await context.read<RoomsCubit>().fetch(houseId);
    await context.read<MembersCubit>().fetch(houseId);
    context.read<InvitationsCountCubit>().fetchCount(houseId: houseId);
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final st = context.read<UserCubit>().state;

      final hasUser = st.maybeWhen(
        loaded: (_) => true,
        loading: (c) => c != null,
        failure: (_, c) => c != null,
        orElse: () => false,
      );

      if (!hasUser) {
        await context.read<UserCubit>().loadMe();
      }
      if (!mounted) return;

      await _fetchAllForHouseIfNeed();
    });
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return BlocListener<UserCubit, UserState>(
      listenWhen: (prev, curr) {
        final p = _houseIdFromUserState(prev);
        final c = _houseIdFromUserState(curr);
        return p != c;
      },
      listener: (context, state) async {
        await _fetchAllForHouseIfNeed();

        final houseId = _houseIdFromUserState(state);
        if (houseId == null || houseId.isEmpty) {
          context.read<InvitationsCountCubit>().reset();
        }
      },
      child: Builder(
        builder: (context) {
          final houseId =
              _houseIdFromUserState(context.watch<UserCubit>().state) ?? '';

          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            appBar: AppBar(
              backgroundColor: AppColors.mainColor,
              toolbarHeight: getProportionateScreenHeight(50),
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.white),
              title: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: getProportionateScreenWidth(4),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: BlocBuilder<UserCubit, UserState>(
                        builder: (context, state) {
                          final name = state.maybeWhen(
                            loaded: (u) => u.fullName,
                            loading: (cached) => cached?.fullName,
                            failure: (_, cached) => cached?.fullName,
                            orElse: () => null,
                          );

                          return Text(
                            'Chào, ${name ?? "..."}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(color: Colors.white),
                          );
                        },
                      ),
                    ),
                    BlocBuilder<InvitationsCountCubit, InvitationsCountState>(
                      builder: (context, st) {
                        final count = st.count;

                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            SizedBox(
                              width: 42,
                              height: 42,
                              child: IconButton(
                                splashRadius: 25,
                                icon: const Icon(
                                  CupertinoIcons.bell_fill,
                                  color: Colors.white,
                                  size: 24,
                                ),
                                onPressed: () async {
                                  final selectedHouseId =
                                  _houseIdFromUserState(
                                      context.read<UserCubit>().state);

                                  if (selectedHouseId == null) {
                                    AppNotice.error(
                                        context, 'Bạn chưa chọn nhà');
                                    return;
                                  }

                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                      const NotificationsScreen(),
                                    ),
                                  );

                                  if (!mounted) return;
                                  context
                                      .read<InvitationsCountCubit>()
                                      .fetchCount(houseId: selectedHouseId);
                                },
                              ),
                            ),
                            if (count > 0)
                              Positioned(
                                right: 2,
                                top: 3,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: Colors.redAccent,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                        color: Colors.white, width: 0.8),
                                  ),
                                  constraints: const BoxConstraints(
                                      minWidth: 14, minHeight: 14),
                                  child: Text(
                                    count > 99 ? '99+' : '$count',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            drawer: SizedBox(
              width: MediaQuery.of(context).size.width * 3 / 4,
              child: const Menu(),
            ),

            // ✅ Body = Rooms Management (không push)
            body: houseId.isEmpty
                ? const Center(
              child: Text('Bạn chưa chọn nhà'),
            )
                : RoomManagementBody(
              key: ValueKey('room_mgmt_$houseId'),
              houseId: houseId,
            ),

            // ✅ bỏ bottomNavigationBar
            // bottomNavigationBar: null,
          );
        },
      ),
    );
  }
}

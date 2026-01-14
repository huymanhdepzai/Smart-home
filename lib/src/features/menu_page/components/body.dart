import 'package:domus/config/size_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:domus/src/features/menu_page/components/menu_list.dart';
import 'package:domus/di.dart';
import 'package:domus/src/features/user/presentation/cubit/user_cubit.dart';

import '../../../../config/app_colors.dart';
import '../../home_screen/components/house_detail_screen.dart';
import '../../home_screen/presentation/cubit/house_cubit.dart';
import '../../home_screen/data/models/house_model.dart';
import 'bloc/create_house_cubit.dart';
import 'add_house_screen.dart';

class Body extends StatelessWidget {
  const Body({Key? key}) : super(key: key);

  Future<void> _openHousePicker(BuildContext context) async {
    final pickedHouse = await showModalBottomSheet<HouseModel>(
      backgroundColor: AppColors.backgroundColor,
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) {
        return BlocProvider(
          create: (_) => sl<HouseCubit>()..fetch(),
          child: const _HouseBottomSheet(),
        );
      },
    );

    if (pickedHouse == null) return;
    if (!context.mounted) return;

    context.read<UserCubit>().setSelectedHouse(pickedHouse);
    await context.read<UserCubit>().loadMe();
    if (context.mounted) {
      Navigator.pop(context);
    }

    // Nếu bạn có cubit load dữ liệu theo house (devices/rooms),
    // bạn gọi thêm ở đây: context.read<SomeCubit>().fetchByHouse(pickedHouse.id);
  }

  @override
  Widget build(BuildContext context) {
    final selectedHouse = context.select(
          (UserCubit c) => c.state.maybeWhen(
        loaded: (u) => u.selectedHouse,
        loading: (cached) => cached?.selectedHouse,
        failure: (_, cached) => cached?.selectedHouse,
        orElse: () => null,
      ),
    );


    return Padding(
      padding: EdgeInsets.only(
        left: getProportionateScreenWidth(0),
        right: getProportionateScreenWidth(0),
        bottom: getProportionateScreenHeight(12),
      ),
      child: Column(
        children: [
          SizedBox(height: getProportionateScreenHeight(20)),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: Column(
              children: [
                const Row(
                  children: [
                    Text(
                      'Menu',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: AppColors.mainColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: getProportionateScreenHeight(12)),

                _HouseMenuItem(
                  title: selectedHouse?.name ?? 'Nhà của tôi',
                  onTap: () => _openHousePicker(context),
                ),
              ],
            ),
          ),

          SizedBox(height: getProportionateScreenHeight(18)),

          const MenuList(),
        ],
      ),
    );
  }
}

class _HouseMenuItem extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _HouseMenuItem({
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(0),
        child: Row(
          children: [
            SizedBox(width: getProportionateScreenWidth(8)),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w300,
                  color: AppColors.mainColor
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down, color: AppColors.mainColor,),
          ],
        ),
      ),
    );
  }
}

class _HouseBottomSheet extends StatefulWidget {
  const _HouseBottomSheet();

  @override
  State<_HouseBottomSheet> createState() => _HouseBottomSheetState();
}

class _HouseBottomSheetState extends State<_HouseBottomSheet> {
  final _searchCtl = TextEditingController();

  @override
  void dispose() {
    _searchCtl.dispose();
    super.dispose();
  }

  Future<void> _createHouse(BuildContext context) async {
    final createdHouse = await Navigator.of(context).push<HouseModel>(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => sl<CreateHouseCubit>(),
          child: const AddHouseScreen(),
        ),
      ),
    );

    if (createdHouse == null) return;
    if (!context.mounted) return;

    Navigator.pop(context, createdHouse);
  }

  @override
  Widget build(BuildContext context) {
    final selectedId = context.select(
          (UserCubit c) => c.state.maybeWhen(
        loaded: (u) => u.selectedHouse?.id,
        loading: (cached) => cached?.selectedHouse?.id,
        failure: (_, cached) => cached?.selectedHouse?.id,
        orElse: () => null,
      ),
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ===== Drag handle “đẹp” =====
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.12),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 12),

            // ===== Header + Create =====
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Danh sách nhà hiện tại',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.mainColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mainColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => _createHouse(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Tạo nhà', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ===== Search =====
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.mainColor.withOpacity(0.14)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: TextField(
                controller: _searchCtl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Nhập tên nhà/địa chỉ...',
                  hintStyle: const TextStyle(color: Color(0xFF9A9A9A)),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.mainColor),
                  suffixIcon: _searchCtl.text.isEmpty
                      ? null
                  // IconButton(
                  //   tooltip: 'Tải lại',
                  //   onPressed: () => context.read<HouseCubit>().fetch(),
                  //   icon: const Icon(Icons.refresh_rounded, color: AppColors.mainColor),
                  // )
                      : IconButton(
                    tooltip: 'Xoá',
                    onPressed: () {
                      _searchCtl.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ===== List =====
            BlocBuilder<HouseCubit, HouseState>(
              builder: (context, state) {
                return state.when(
                  initial: () => const SizedBox.shrink(),
                  loading: () => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  failure: (msg) => Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Text('Lỗi tải danh sách nhà: $msg'),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => context.read<HouseCubit>().fetch(),
                            child: const Text('Thử lại'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  loaded: (houses) {
                    final q = _searchCtl.text.trim().toLowerCase();
                    final filtered = q.isEmpty
                        ? houses
                        : houses.where((h) {
                      final s = '${h.name} ${h.address}'.toLowerCase();
                      return s.contains(q);
                    }).toList();

                    if (filtered.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            const Icon(Icons.home_work_outlined,
                                size: 42, color: AppColors.mainColor),
                            const SizedBox(height: 10),
                            Text(
                              q.isEmpty ? 'Chưa có nhà nào' : 'Không tìm thấy nhà phù hợp',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 10),
                          ],
                        ),
                      );
                    }

                    // chiều cao sheet tối đa (đỡ tràn)
                    final maxH = MediaQuery.of(context).size.height * 0.68;

                    return ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: maxH),
                      child: RefreshIndicator(
                        onRefresh: () => context.read<HouseCubit>().fetch(),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final h = filtered[i];
                            final isSelected = selectedId == h.id;

                            return InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () async {
                                context.read<UserCubit>().setSelectedHouse(h);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.mainColor
                                        : AppColors.mainColor.withOpacity(0.12),
                                    width: isSelected ? 1.6 : 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.06),
                                      blurRadius: 14,
                                      offset: const Offset(0, 7),
                                    )
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppColors.mainColor.withOpacity(0.12)
                                            : const Color(0xFFF5F5F5),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Icon(
                                        isSelected
                                            ? Icons.check_rounded
                                            : Icons.home_outlined,
                                        color: AppColors.mainColor,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            h.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF2B2B2B),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Icon(Icons.location_on_outlined,
                                                  size: 16, color: Color(0xFF7A7A7A)),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  h.address,
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    color: Color(0xFF7A7A7A),
                                                    height: 1.25,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    // Info
                                    IconButton(
                                      icon: const Icon(Icons.info_outline,
                                          color: AppColors.mainColor),
                                      onPressed: () async {
                                        final deleted = await Navigator.of(context).push<bool>(
                                          MaterialPageRoute(
                                            builder: (_) => HouseDetailScreen(house: h),
                                          ),
                                        );

                                        if (deleted == true) {
                                          final selected = context.read<UserCubit>().state.maybeWhen(
                                            loaded: (u) => u.selectedHouse,
                                            loading: (c) => c?.selectedHouse,
                                            failure: (_, c) => c?.selectedHouse,
                                            orElse: () => null,
                                          );

                                          if (selected?.id == h.id) {
                                            context.read<UserCubit>().clearSelectedHouse();
                                          }

                                          if (!context.mounted) return;
                                          Navigator.pop(context);
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}



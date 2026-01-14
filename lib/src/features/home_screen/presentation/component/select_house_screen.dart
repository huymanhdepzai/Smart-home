import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../config/app_colors.dart';
import '../../../../../di.dart';
import '../../../menu_page/components/add_house_screen.dart';
import '../../../menu_page/components/bloc/create_house_cubit.dart';
import '../../../user/presentation/cubit/user_cubit.dart';
import '../../data/models/house_model.dart';
import '../cubit/house_cubit.dart';

class SelectHouseScreen extends StatefulWidget {
  const SelectHouseScreen({super.key});

  @override
  State<SelectHouseScreen> createState() => _SelectHouseScreenState();
}

class _SelectHouseScreenState extends State<SelectHouseScreen> {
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

    context.read<UserCubit>().setSelectedHouse(createdHouse);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HouseCubit>()..fetch(),
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              // ===== Header đẹp =====
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Row(
                  children: [
                    // Container(
                    //   width: 44,
                    //   height: 44,
                    //   decoration: BoxDecoration(
                    //     color: Colors.white,
                    //     borderRadius: BorderRadius.circular(14),
                    //     boxShadow: [
                    //       BoxShadow(
                    //         color: Colors.black.withOpacity(0.06),
                    //         blurRadius: 14,
                    //         offset: const Offset(0, 6),
                    //       )
                    //     ],
                    //   ),
                    //   child: const Icon(Icons.home_rounded, color: AppColors.mainColor),
                    // ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Danh sách nhà hiện tại',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.mainColor,
                            ),
                          ),
                          // SizedBox(height: 2),
                          // Text(
                          //   'Chọn 1 ngôi nhà để quản lý thiết bị và phòng',
                          //   style: TextStyle(
                          //     fontSize: 13,
                          //     color: Color(0xFF7A7A7A),
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Builder(
                      builder: (ctx) => IconButton(
                        tooltip: 'Tải lại',
                        onPressed: () => ctx.read<HouseCubit>().fetch(),
                        icon: const Icon(Icons.refresh_rounded, color: AppColors.mainColor),
                      ),
                    ),

                  ],
                ),
              ),

              // ===== Search bar =====
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: Container(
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
                      hintText: 'Tìm kiếm',
                      hintStyle: const TextStyle(color: Color(0xFF9A9A9A)),
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.mainColor),
                      suffixIcon: _searchCtl.text.isEmpty
                          ? null
                          : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchCtl.clear();
                          setState(() {});
                        },
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    ),
                  ),
                ),
              ),

              // ===== List =====
              Expanded(
                child: BlocBuilder<HouseCubit, HouseState>(
                  builder: (context, state) {
                    return state.when(
                      initial: () => const SizedBox.shrink(),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      failure: (msg) => _EmptyState(
                        title: 'Không tải được danh sách',
                        subtitle: msg,
                        primaryText: 'Thử lại',
                        onPrimary: () => context.read<HouseCubit>().fetch(),
                        secondaryText: 'Tạo nhà mới',
                        onSecondary: () => _createHouse(context),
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
                          return _EmptyState(
                            title: 'Không tìm thấy',
                            subtitle: q.isEmpty
                                ? 'Chưa có nhà nào. Hãy tạo nhà mới nhé.'
                                : 'Không có nhà nào khớp từ khoá “$q”.',
                            // primaryText: 'Tạo nhà mới',
                            // onPrimary: () => _createHouse(context),
                            // secondaryText: q.isEmpty ? null : 'Xoá tìm kiếm',
                            // onSecondary: q.isEmpty
                            //     ? null
                            //     : () {
                            //   _searchCtl.clear();
                            //   setState(() {});
                            // },
                          );
                        }

                        final selectedId = context.select((UserCubit c) => c.state.maybeWhen(
                          loaded: (u) => u.selectedHouse?.id,
                          loading: (cached) => cached?.selectedHouse?.id,
                          failure: (_, cached) => cached?.selectedHouse?.id,
                          orElse: () => null,
                        ));

                        return ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 90),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, i) {
                            final h = filtered[i];
                            final isSelected = selectedId == h.id;

                            return _HouseCard(
                              house: h,
                              selected: isSelected,
                              onTap: () => context.read<UserCubit>().setSelectedHouse(h),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        // ===== FAB create =====
        floatingActionButton: FloatingActionButton.extended(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          backgroundColor: AppColors.mainColor,
          foregroundColor: Colors.white,
          onPressed: () => _createHouse(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Tạo nhà'),
        ),
      ),
    );
  }
}

class _HouseCard extends StatelessWidget {
  final HouseModel house;
  final bool selected;
  final VoidCallback onTap;

  const _HouseCard({
    required this.house,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.mainColor : AppColors.mainColor.withOpacity(0.12),
            width: selected ? 1.6 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 8),
            )
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // icon
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.mainColor.withOpacity(0.12)
                    : const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                selected ? Icons.check_rounded : Icons.home_outlined,
                color: AppColors.mainColor,
              ),
            ),
            const SizedBox(width: 12),

            // info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    house.name,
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
                      const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF7A7A7A)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          house.address,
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

            const SizedBox(width: 10),

            // badge
            // AnimatedContainer(
            //   duration: const Duration(milliseconds: 180),
            //   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            //   decoration: BoxDecoration(
            //     color: selected ? AppColors.mainColor : const Color(0xFFF3F3F3),
            //     borderRadius: BorderRadius.circular(999),
            //   ),
            //   child: Text(
            //     selected ? 'Đang chọn' : 'Chọn',
            //     style: TextStyle(
            //       fontSize: 12,
            //       fontWeight: FontWeight.w700,
            //       color: selected ? Colors.white : const Color(0xFF5C5C5C),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? primaryText;
  final VoidCallback? onPrimary;
  final String? secondaryText;
  final VoidCallback? onSecondary;

  const _EmptyState({
    required this.title,
    required this.subtitle,
    this.primaryText,
    this.onPrimary,
    this.secondaryText,
    this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.mainColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(Icons.home_work_outlined, color: AppColors.mainColor, size: 34),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2B2B2B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Color(0xFF7A7A7A), height: 1.3),
            ),
            const SizedBox(height: 18),
            if (primaryText != null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mainColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: onPrimary,
                  child: Text(primaryText!, style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            if (secondaryText != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.mainColor,
                    side: BorderSide(color: AppColors.mainColor.withOpacity(0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: onSecondary,
                  child: Text(secondaryText!, style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

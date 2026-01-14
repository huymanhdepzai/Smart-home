import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/app_colors.dart';
import '../../../../../../config/app_notice.dart';
import '../../../../../../di.dart';
import '../../devices/data/models/device_model.dart';
import '../../devices/data/repositories/device_repository.dart';
import '../../devices/presentation/component/device_provision_screen.dart';
import '../../menu_page/components/bloc/members_cubit.dart';
import '../../menu_page/data/models/member_model.dart';
import '../../rooms/data/models/room_model.dart';
import '../../rooms/data/presentations/bloc/room_cubit.dart';
import '../../rooms/data/presentations/components/add_endpoint_screen.dart';
import '../../user/presentation/cubit/user_cubit.dart';

class RoomManagementBody extends StatefulWidget {
  final String houseId;
  const RoomManagementBody({super.key, required this.houseId});

  @override
  State<RoomManagementBody> createState() => _RoomManagementBodyState();
}

class _RoomManagementBodyState extends State<RoomManagementBody> {
  final _searchCtl = TextEditingController();
  String _keyword = '';
  final _scrollCtl = ScrollController();
  final Map<int, GlobalKey> _floorKeys = {};

  int? _focusFloor;
  String? _focusRoomName;

  bool _isManagerRole(String role) => role == 'OWNER' || role == 'ADMIN';

  int _floorOf(RoomModel r) {
    final f = r.floor;
    return (f == null || f <= 0) ? 1 : f;
  }

  Map<int, List<RoomModel>> _groupByFloor(List<RoomModel> rooms) {
    final map = <int, List<RoomModel>>{};
    for (final r in rooms) {
      final floor = _floorOf(r);
      map.putIfAbsent(floor, () => []).add(r);
    }
    for (final e in map.entries) {
      e.value.sort((a, b) => a.name.compareTo(b.name));
    }
    return map;
  }

  String _roleInCurrentHouse({
    required MembersState membersState,
    required String currentUserId,
  }) {
    final members = membersState.maybeWhen(
      loaded: (m) => m,
      loading: (cached) => cached ?? const <MemberModel>[],
      failure: (_, cached) => cached ?? const <MemberModel>[],
      orElse: () => const <MemberModel>[],
    );

    final accepted = members
        .where((m) => (m.status ?? '').toUpperCase() == 'ACCEPTED')
        .toList();

    final me = accepted.where((m) => m.userId == currentUserId).toList();
    if (me.isEmpty) return '';

    final role = (me.first.role ?? '').toUpperCase();
    if (role.isNotEmpty) return role;

    if (me.first.isOwner == true) return 'OWNER';
    return 'MEMBER';
  }

  void _handleRoomDeviceAction(RoomModel room, String currentUserId) async {
    final deviceRepo = sl<DeviceRepository>();

    try {
      final devices = await deviceRepo.getDevicesByRoom(room.id!);

      if (!mounted) return;

      if (devices.isEmpty) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DeviceProvisionScreen(
              userId: currentUserId,
              houseId: widget.houseId,
              room: room,
            ),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DeviceControlScreen(device: devices.first),
          ),
        );
      }
    } catch (e) {
      AppNotice.error(context, 'Lỗi kiểm tra thiết bị: $e');
    }
  }

  void _showAddEndpointSheet(DeviceModel device) {
    final nameCtl = TextEditingController();
    int selectedId = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Thêm Endpoint',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: selectedId,
                items: const [
                  DropdownMenuItem(value: 0, child: Text('Endpoint 0')),
                  DropdownMenuItem(value: 1, child: Text('Endpoint 1')),
                ],
                onChanged: (v) => setLocal(() => selectedId = v ?? 0),
                decoration: InputDecoration(
                  labelText: 'Chọn ID (0 hoặc 1)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtl,
                decoration: InputDecoration(
                  labelText: 'Tên Endpoint (Ví dụ: Đèn trần)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mainColor,
                  ),
                  onPressed: () async {
                    try {
                      final repo = sl<DeviceRepository>();
                      await repo.addEndpoint(
                        deviceId: device.id,
                        endpointId: selectedId,
                        name: nameCtl.text.trim(),
                        type: (selectedId == 4) ? 'SENSOR' : 'SWITCH',

                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                      AppNotice.success(context, 'Thêm Endpoint thành công!');
                    } catch (e) {
                      AppNotice.error(context, 'Thêm thất bại: $e');
                    }
                  },
                  child: const Text('LƯU',
                      style: TextStyle(color: Colors.white)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openEditRoomSheet(RoomModel room) async {
    final nameCtl = TextEditingController(text: room.name);
    final floorCtl = TextEditingController(text: (_floorOf(room)).toString());

    String? errName;
    String? errFloor;
    bool submitting = false;

    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            Future<void> submit() async {
              final name = nameCtl.text.trim();
              final floorRaw = floorCtl.text.trim();
              final floor = int.tryParse(floorRaw);

              setLocal(() {
                errName = name.isEmpty ? 'Vui lòng nhập tên phòng' : null;
                errFloor = (floor == null || floor <= 0)
                    ? 'Tầng phải là số > 0'
                    : null;
              });

              if (errName != null || errFloor != null) return;

              setLocal(() => submitting = true);

              final err = await context.read<RoomsCubit>().updateRoom(
                houseId: widget.houseId,
                roomId: room.id,
                name: name,
                floor: floor!,
              );

              setLocal(() => submitting = false);

              if (!ctx.mounted) return;

              if (err == null) {
                Navigator.pop(ctx, {'floor': floor, 'name': name});
              } else {
                AppNotice.error(context, 'Lỗi $err');
              }
            }

            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;

            return Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 16 + bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Sửa phòng',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.mainColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameCtl,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      labelText: 'Tên phòng',
                      errorText: errName,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: AppColors.mainColor.withOpacity(0.25),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.mainColor,
                          width: 1.6,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: floorCtl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      labelText: 'Tầng',
                      hintText: '1, 2, 3...',
                      errorText: errFloor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: AppColors.mainColor.withOpacity(0.25),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.mainColor,
                          width: 1.6,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: submitting ? null : submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mainColor,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: submitting
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                          : const Text(
                        'Lưu thay đổi',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (!mounted || result == null) return;

    final f = result['floor'] as int?;
    final n = result['name'] as String?;
    if (f == null || n == null) return;

    setState(() {
      _focusFloor = f;
      _focusRoomName = n;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final key = _floorKeys[_focusFloor];
      final c = key?.currentContext;
      if (c != null) {
        Scrollable.ensureVisible(
          c,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          alignment: 0.08,
        );
      }
    });
  }

  Future<void> _confirmDeleteRoom({
    required RoomModel room,
    required String userEmail,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final emailCtl = TextEditingController();
        Timer? timer;
        int secondsLeft = 3;
        bool isCounting = false;
        bool isLoading = false;
        String? errorText;

        void disposeTimer() {
          timer?.cancel();
          timer = null;
        }

        Future<void> startCountdownAndDelete(StateSetter setState) async {
          final typed = emailCtl.text.trim().toLowerCase();
          final expected = userEmail.trim().toLowerCase();

          if (typed.isEmpty || typed != expected) {
            setState(() =>
            errorText = 'Email không khớp. Vui lòng nhập đúng email của bạn.');
            return;
          }

          setState(() {
            errorText = null;
            isCounting = true;
            secondsLeft = 3;
          });

          disposeTimer();
          timer = Timer.periodic(const Duration(seconds: 1), (t) async {
            if (!ctx.mounted) {
              disposeTimer();
              return;
            }

            if (secondsLeft <= 1) {
              t.cancel();

              setState(() {
                isCounting = false;
                isLoading = true;
              });

              final err = await context.read<RoomsCubit>().deleteRoom(
                houseId: widget.houseId,
                roomId: room.id,
              );

              if (!ctx.mounted) return;

              if (err == null) {
                Navigator.of(ctx).pop(true);
              } else {
                setState(() {
                  isLoading = false;
                  errorText = 'Xóa phòng thất bại. $err';
                });
              }
            } else {
              setState(() => secondsLeft -= 1);
            }
          });
        }

        return StatefulBuilder(
          builder: (ctx, setState) {
            return AlertDialog(
              backgroundColor: AppColors.backgroundColor,
              title: const Text(
                'Xác nhận xóa phòng',
                style: TextStyle(
                  color: AppColors.mainColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                      'Bạn đang xóa phòng ${room.name}. Toàn bộ dữ liệu liên quan có thể bị xóa. Vui lòng xác nhận.'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailCtl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      fillColor: Colors.white,
                      filled: true,
                      hintStyle: const TextStyle(color: Colors.grey),
                      hintText: userEmail.isEmpty
                          ? 'Nhập email của bạn'
                          : userEmail,
                      labelText: 'Nhập lại email để xác nhận',
                      errorText: errorText,
                      labelStyle: const TextStyle(color: Colors.black),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                            color: AppColors.mainColor.withOpacity(0.25)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                            color: AppColors.mainColor, width: 1.6),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                        const BorderSide(color: Colors.red, width: 1.2),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                        const BorderSide(color: Colors.red, width: 1.6),
                      ),
                    ),
                    onChanged: (_) {
                      if (errorText != null) setState(() => errorText = null);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  style: TextButton.styleFrom(
                      backgroundColor: AppColors.mainColor),
                  onPressed: (isCounting || isLoading)
                      ? null
                      : () {
                    disposeTimer();
                    Navigator.of(ctx).pop(false);
                  },
                  child: const Text('Hủy',
                      style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: (isCounting || isLoading)
                      ? null
                      : () => startCountdownAndDelete(setState),
                  child: isLoading
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                      : Text(isCounting ? 'Xác nhận ($secondsLeft)' : 'Xác nhận'),
                ),
              ],
            );
          },
        );
      },
    );

    if (ok == true && mounted) {
      AppNotice.success(context, 'Đã xóa phòng');

      if (_focusRoomName == room.name && _focusFloor == _floorOf(room)) {
        setState(() {
          _focusRoomName = null;
          _focusFloor = null;
        });
      }
    }
  }

  Future<void> _openAddRoomSheet() async {
    final nameCtl = TextEditingController();
    final floorCtl = TextEditingController(text: '1');

    String? errName;
    String? errFloor;
    bool submitting = false;

    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            Future<void> submit() async {
              final name = nameCtl.text.trim();
              final floorRaw = floorCtl.text.trim();
              final floor = int.tryParse(floorRaw);

              setLocal(() {
                errName = name.isEmpty ? 'Vui lòng nhập tên phòng' : null;
                errFloor = (floor == null || floor <= 0)
                    ? 'Tầng phải là số > 0'
                    : null;
              });

              if (errName != null || errFloor != null) return;

              setLocal(() => submitting = true);

              final err = await context.read<RoomsCubit>().createRoom(
                houseId: widget.houseId,
                name: name,
                floor: floor!,
              );

              setLocal(() => submitting = false);

              if (!ctx.mounted) return;

              if (err == null) {
                Navigator.pop(ctx, {'floor': floor, 'name': name});
              } else {
                AppNotice.error(context, 'Lỗi $err');
              }
            }

            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;

            return Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 16 + bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Thêm phòng',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.mainColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameCtl,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      labelText: 'Tên phòng',
                      hintText: 'Ví dụ: Phòng ngủ',
                      errorText: errName,
                      border:
                      OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                            color: AppColors.mainColor.withOpacity(0.25)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                        const BorderSide(color: AppColors.mainColor, width: 1.6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: floorCtl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      labelText: 'Tầng',
                      hintText: '1, 2, 3...',
                      errorText: errFloor,
                      border:
                      OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                            color: AppColors.mainColor.withOpacity(0.25)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                        const BorderSide(color: AppColors.mainColor, width: 1.6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: submitting ? null : submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mainColor,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: submitting
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                          : const Text(
                        'Tạo phòng',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (!mounted || result == null) return;

    final f = result['floor'] as int?;
    final n = result['name'] as String?;
    if (f == null || n == null) return;

    setState(() {
      _focusFloor = f;
      _focusRoomName = n;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final key = _floorKeys[_focusFloor];
      final ctx = key?.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          alignment: 0.08,
        );
      }
    });
  }

  @override
  void initState() {
    super.initState();

    // standalone: tự fetch (Home cũng fetch thì vẫn ok)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RoomsCubit>().fetch(widget.houseId);
      context.read<MembersCubit>().fetch(widget.houseId);
    });
  }

  @override
  void dispose() {
    _searchCtl.dispose();
    _scrollCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserCubit>().state.maybeWhen(
      loaded: (u) => u,
      loading: (cached) => cached,
      failure: (_, cached) => cached,
      orElse: () => null,
    );

    final currentUserId = user?.id ?? '';

    return BlocBuilder<MembersCubit, MembersState>(
      builder: (context, membersState) {
        final isLoadingNoCache = membersState.maybeWhen(
          loading: (cached) => cached == null,
          orElse: () => false,
        );

        if (isLoadingNoCache) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.mainColor),
          );
        }

        final roleRaw = _roleInCurrentHouse(
          membersState: membersState,
          currentUserId: currentUserId,
        );

        final role = roleRaw.isEmpty ? 'MEMBER' : roleRaw;
        final isManager = _isManagerRole(role);

        return Container(
          color: AppColors.backgroundColor,
          child: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                    child: TextField(
                      controller: _searchCtl,
                      onChanged: (v) =>
                          setState(() => _keyword = v.trim().toLowerCase()),
                      decoration: InputDecoration(
                        hintText: 'Tìm phòng...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                          BorderSide(color: Colors.black.withOpacity(0.08)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                          BorderSide(color: Colors.black.withOpacity(0.08)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: AppColors.mainColor.withOpacity(0.8),
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: BlocBuilder<RoomsCubit, RoomsState>(
                      builder: (context, state) {
                        final rooms =
                        state is RoomsLoaded ? state.rooms : <RoomModel>[];

                        final filtered = _keyword.isEmpty
                            ? rooms
                            : rooms
                            .where((r) =>
                            r.name.toLowerCase().contains(_keyword))
                            .toList();

                        final grouped = _groupByFloor(filtered);
                        final floors = grouped.keys.toList()..sort();

                        final isFullLoading =
                            state is RoomsLoading && rooms.isEmpty;

                        if (isFullLoading) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }

                        return RefreshIndicator(
                          onRefresh: () async {
                            await context
                                .read<RoomsCubit>()
                                .fetch(widget.houseId);
                            await context
                                .read<MembersCubit>()
                                .fetch(widget.houseId);
                          },
                          child: ListView(
                            controller: _scrollCtl,
                            padding:
                            const EdgeInsets.fromLTRB(16, 6, 16, 90),
                            children: [
                              if (state is RoomsLoading) ...[
                                const SizedBox(height: 8),
                                const LinearProgressIndicator(minHeight: 2),
                                const SizedBox(height: 12),
                              ],
                              if (filtered.isEmpty) ...[
                                const SizedBox(height: 30),
                                Center(
                                  child: Text(
                                    'Chưa có phòng nào',
                                    style: TextStyle(
                                      color: Colors.black.withOpacity(0.5),
                                    ),
                                  ),
                                ),
                              ],
                              ...floors.map((floor) {
                                _floorKeys.putIfAbsent(floor, () => GlobalKey());

                                final list = grouped[floor]!;
                                final bool expanded = (_focusFloor == floor);

                                return Container(
                                  key: _floorKeys[floor],
                                  child: _FloorSection(
                                    key: ValueKey(
                                      'floor_${floor}_${expanded ? 1 : 0}',
                                    ),
                                    floor: floor,
                                    rooms: list,
                                    isManager: isManager,
                                    initiallyExpanded: expanded,
                                    highlightRoomName:
                                    expanded ? _focusRoomName : null,
                                    onRoomTap: (room) =>
                                        _handleRoomDeviceAction(
                                            room, currentUserId),
                                    onEditRoom: isManager
                                        ? (room) => _openEditRoomSheet(room)
                                        : null,
                                    onDeleteRoom: isManager
                                        ? (room) => _confirmDeleteRoom(
                                      room: room,
                                      userEmail: user?.email ?? '',
                                    )
                                        : null,
                                    onConnectDevice: (room) =>
                                        _handleRoomDeviceAction(
                                            room, currentUserId),
                                  ),
                                );
                              }),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              // FAB nổi (không cần Scaffold)
              if (isManager)
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: FloatingActionButton.extended(
                    backgroundColor: AppColors.mainColor,
                    onPressed: _openAddRoomSheet,
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const Text(
                      'Thêm phòng',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _FloorSection extends StatelessWidget {
  final int floor;
  final List<RoomModel> rooms;
  final bool isManager;

  final bool initiallyExpanded;
  final String? highlightRoomName;

  final void Function(RoomModel room) onRoomTap;
  final void Function(RoomModel room)? onEditRoom;
  final void Function(RoomModel room)? onDeleteRoom;
  final void Function(RoomModel room)? onConnectDevice;

  const _FloorSection({
    super.key,
    required this.floor,
    required this.rooms,
    required this.isManager,
    required this.onRoomTap,
    this.onEditRoom,
    this.onDeleteRoom,
    this.initiallyExpanded = true,
    this.highlightRoomName,
    this.onConnectDevice,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            blurRadius: 16,
            offset: const Offset(0, 6),
            color: Colors.black.withOpacity(0.06),
          )
        ],
      ),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.mainColor.withOpacity(0.10),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Tầng $floor',
                style: const TextStyle(
                  color: AppColors.mainColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${rooms.length} phòng',
              style: TextStyle(color: Colors.black.withOpacity(0.5)),
            ),
          ],
        ),
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: rooms.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.35,
            ),
            itemBuilder: (context, i) {
              final room = rooms[i];
              final isHighlight =
              (highlightRoomName != null && room.name == highlightRoomName);

              return _RoomCard(
                room: room,
                isManager: isManager,
                highlight: isHighlight,
                onTap: () => onRoomTap(room),
                onEdit: onEditRoom == null ? null : () => onEditRoom!(room),
                onDelete: onDeleteRoom == null ? null : () => onDeleteRoom!(room),
                onConnectTap: onConnectDevice == null
                    ? null
                    : () => onConnectDevice!(room),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  final RoomModel room;
  final bool isManager;
  final bool highlight;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onConnectTap;

  const _RoomCard({
    super.key,
    required this.room,
    required this.isManager,
    required this.onTap,
    this.onEdit,
    this.onDelete,
    this.highlight = false,
    this.onConnectTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: AppColors.backgroundColor,
          border: Border.all(
            color: highlight ? AppColors.mainColor : Colors.transparent,
            width: highlight ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black.withOpacity(0.06)),
                  ),
                  child: const Icon(Icons.meeting_room_rounded,
                      color: AppColors.mainColor),
                ),
                const Spacer(),
                if (isManager)
                  PopupMenuButton<String>(
                    color: AppColors.backgroundColor,
                    padding: EdgeInsets.zero,
                    onSelected: (v) {
                      if (v == 'edit') onEdit?.call();
                      if (v == 'delete') onDelete?.call();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Sửa')),
                      PopupMenuItem(value: 'delete', child: Text('Xoá')),
                    ],
                    child: const Icon(Icons.more_horiz, color: Colors.black45),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                room.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style:
                const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onConnectTap,
              child: Padding(
                padding:
                const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.wifi,
                        size: 16, color: Colors.black.withOpacity(0.55)),
                    const SizedBox(width: 6),
                    Text(
                      'Xem thiết bị',
                      style: TextStyle(
                          color: Colors.black.withOpacity(0.55), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

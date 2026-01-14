import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';

import '../../../../config/app_colors.dart';
import '../../../../config/app_notice.dart';
import '../../../../di.dart';
import '../../home_screen/presentation/component/select_house_screen.dart';
import '../../user/presentation/cubit/user_cubit.dart';
import '../data/models/member_model.dart';
import 'add_member_screen.dart';
import 'bloc/members_cubit.dart';

enum _SelectMode { editRole, deleteMember }

class MembersScreen extends StatelessWidget {
  final String houseId;
  const MembersScreen({super.key, required this.houseId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MembersCubit>()..fetch(houseId),
      child: _MembersView(houseId: houseId),
    );
  }
}

class _MembersView extends StatefulWidget {
  final String houseId;
  const _MembersView({required this.houseId});

  @override
  State<_MembersView> createState() => _MembersViewState();
}

class _MembersViewState extends State<_MembersView> {
  _SelectMode? _mode; // null = bình thường
  String? _selectedMemberId;

  void _exitMode() {
    setState(() {
      _mode = null;
      _selectedMemberId = null;
    });
  }

  void _enterMode(_SelectMode mode) {
    setState(() {
      _mode = mode;
      _selectedMemberId = null;
    });
    AppNotice.warning(
      context,
      mode == _SelectMode.editRole
          ? 'Chọn 1 thành viên để chỉnh sửa quyền'
          : 'Chọn 1 thành viên để xoá khỏi nhà',
      duration: const Duration(seconds: 2),
    );

  }

  bool _isEmail(String s) {
    final v = s.trim();
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);
  }

  Future<void> _confirmEditRole({
    required MembersCubit cubit,
    required MemberModel member,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xác nhận'),
        content: RichText(
          text: TextSpan(
            style: const TextStyle(color: Colors.black87, fontSize: 14),
            children: [
              const TextSpan(text: 'Thành viên '),
              TextSpan(
                text: member.fullName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: ' sẽ được chuyển thành vai trò '),
              const TextSpan(
                text: 'Quản trị',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: '.'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Huỷ')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Đồng ý')),
        ],
      ),
    );

    if (ok != true) return;

    final err = await cubit.updateRole(
      memberId: member.id!,
      houseId: widget.houseId,
      role: 'ADMIN',
    );

    if (!mounted) return;
    if (err == null) {
      AppNotice.success(context, 'Cập nhật vai trò thành công');

    } else {
      AppNotice.error(context, err);
    }

    _exitMode();
  }

  Future<void> _confirmDeleteMember({
    required MembersCubit cubit,
    required MemberModel member,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xác nhận'),
        content: Text('Thành viên ${member.fullName} sẽ rời khỏi nhà hiện tại.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Huỷ')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Đồng ý')),
        ],
      ),
    );

    if (ok != true) return;

    final err = await cubit.deleteMember(
      memberId: member.id!,
      houseId: widget.houseId, // backend bạn đang ghi /members/member_id/house_id
    );

    if (!mounted) return;
    if (err == null) {
      AppNotice.success(context, 'Xóa thành viên thành công');
    } else {
      AppNotice.error(context, err);
    }
    _exitMode();
  }

  Future<void> _confirmLeaveHouse({
    required MembersCubit cubit,
    required String currentEmail,
  }) async {
    final ctl = TextEditingController();
    String? errorText;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: AppColors.backgroundColor,
          title: const Text('Rời nhà', style: TextStyle(fontWeight: FontWeight.bold,color: AppColors.mainColor),textAlign: TextAlign.center,),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Bạn sẽ rời khỏi nhà hiện tại. Vui '
                  'lòng nhập xác nhận.'),
              const SizedBox(height: 12),
              TextField(
                controller: ctl,
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  filled: true,
                  hintStyle: const TextStyle(color: Colors.grey),
                  hintText: currentEmail,
                  labelText: 'Nhập email của bạn',
                  errorText: errorText,
                  floatingLabelStyle: WidgetStateTextStyle.resolveWith((Set<WidgetState> states) {
                    if (states.contains(WidgetState.error)) {
                      return const TextStyle(color: Colors.red, fontWeight: FontWeight.w600);
                    }
                    if (states.contains(WidgetState.focused)) {
                      return const TextStyle(color: AppColors.mainColor, fontWeight: FontWeight.w600);
                    }
                    return const TextStyle(color: Colors.black);
                  }),
                  labelStyle: const TextStyle(color: Colors.black),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppColors.mainColor.withOpacity(0.25)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppColors.mainColor.withOpacity(0.25)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.mainColor, width: 1.6),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Colors.red, width: 1.2),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Colors.red, width: 1.6),
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                style: TextButton.styleFrom(backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.mainColor, width: 1),),
                child: const Text('Huỷ', style: TextStyle(color: AppColors.mainColor),)),
            ElevatedButton(
              onPressed: () {
                final v = ctl.text.trim();
                if (!_isEmail(v)) {
                  setLocal(() => errorText = 'Email không hợp lệ');
                  return;
                }
                if (v != currentEmail.trim()) {
                  setLocal(() => errorText = 'Email xác nhận không khớp');
                  return;
                }
                Navigator.pop(ctx, true);
              },
              style: TextButton.styleFrom(backgroundColor: AppColors.mainColor),
              child: const Text('Đồng ý'),
            ),
          ],
        ),
      ),
    );

    if (ok != true) return;

    final err = await cubit.leaveHouse(houseId: widget.houseId);


    if (!mounted) return;
    if (err == null) {
      AppNotice.success(context, 'Rời nhà thành công');
      context.read<UserCubit>().clearSelectedHouse();
      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const SelectHouseScreen()),
            (route) => false,
      );
    } else {
      AppNotice.error(context, err);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MembersCubit>();

    final user = context.watch<UserCubit>().state.maybeWhen(
      loaded: (u) => u,
      loading: (cached) => cached,
      failure: (_, cached) => cached,
      orElse: () => null,
    );

    final currentUserId = user?.id ?? '';
    final currentEmail  = user?.email ?? '';


    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        foregroundColor: AppColors.backgroundColor,
        backgroundColor: AppColors.mainColor,
        title: Text(
          _mode == null ? 'Thành viên' : (_mode == _SelectMode.editRole ? 'Chỉnh sửa quyền' : 'Xóa thành viên'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          if (_mode != null)
            TextButton(
              onPressed: _exitMode,
              child: const Text('Huỷ', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: BlocBuilder<MembersCubit, MembersState>(
        builder: (context, state) {
          final members = state.maybeWhen(
            loaded: (m) => m,
            loading: (cached) => cached ?? const <MemberModel>[],
            failure: (_, cached) => cached ?? const <MemberModel>[],
            orElse: () => const <MemberModel>[],
          );
          final acceptedMembers = members
              .where((m) => (m.status ?? '').toUpperCase() == 'ACCEPTED')
              .toList();

          final isFullLoading = state.maybeWhen(
            loading: (cached) => (cached == null || cached.isEmpty),
            orElse: () => false,
          );

          final errorText = state.maybeWhen(
            failure: (msg, _) => msg,
            orElse: () => null,
          );

          if (isFullLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (members.isEmpty && errorText != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Lỗi: $errorText'),
              ),
            );
          }

          final bool isOwnerCurrentHouse = acceptedMembers.any(
                (m) => m.isOwner && m.userId == currentUserId,
          );

          return Stack(
            children: [
              RefreshIndicator(
                onRefresh: () => cubit.fetch(widget.houseId),
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: acceptedMembers.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final member = acceptedMembers[i];
                    final bool isMe = member.userId == currentUserId;
                    final isAdmin = member.role == 'ADMIN';
                    final bool showSelector = _mode != null;
                    final bool disabled = showSelector && isMe || isAdmin; // disable chính mình
                    final bool selected = _selectedMemberId == member.id;

                    return _MemberCard(
                      member: member,
                      showSelector: showSelector,
                      selected: selected,
                      disabled: disabled,
                      onSelect: disabled
                          ? null
                          : () async {
                        setState(() => _selectedMemberId = member.id);

                        if (_mode == _SelectMode.editRole) {
                          await _confirmEditRole(cubit: cubit, member: member);
                        } else if (_mode == _SelectMode.deleteMember) {
                          await _confirmDeleteMember(cubit: cubit, member: member);
                        }
                      },
                    );
                  },
                ),
              ),

              // Floating SpeedDial
              Positioned(
                right: 16,
                bottom: 16,
                child: SpeedDial(
                  icon: Icons.add,
                  activeIcon: Icons.close,
                  backgroundColor: AppColors.mainColor,
                  overlayOpacity: 0.2,
                  spacing: 10,
                  children: [
                    if (isOwnerCurrentHouse)
                      SpeedDialChild(
                        backgroundColor: AppColors.mainColor,
                        shape: const CircleBorder(),
                        child: const Icon(Icons.admin_panel_settings,color: Colors.white,),
                        label: 'Chỉnh sửa quyền',
                        labelBackgroundColor: AppColors.backgroundColor,
                        onTap: () => _enterMode(_SelectMode.editRole),
                      ),
                    if (isOwnerCurrentHouse)
                      SpeedDialChild(
                        backgroundColor: AppColors.mainColor,
                        shape: const CircleBorder(),
                        child: const Icon(Icons.delete,color: Colors.white,),
                        label: 'Xóa thành viên',
                        labelBackgroundColor: AppColors.backgroundColor,
                        onTap: () => _enterMode(_SelectMode.deleteMember),
                      ),
                    if (!isOwnerCurrentHouse)
                      SpeedDialChild(
                      backgroundColor: AppColors.mainColor,
                      shape: const CircleBorder(),
                      child: const Icon(Icons.logout,color: Colors.white,),
                      label: 'Rời nhà',
                        labelBackgroundColor: AppColors.backgroundColor,
                      onTap: () => _confirmLeaveHouse(cubit: cubit, currentEmail: currentEmail),
                    ),
                    if (isOwnerCurrentHouse)
                      SpeedDialChild(
                        backgroundColor: AppColors.mainColor,
                        shape: const CircleBorder(),
                        child: const Icon(Icons.person_add,color: Colors.white,),
                        label: 'Thêm thành viên',
                        labelBackgroundColor: AppColors.backgroundColor,
                        onTap: () async {
                          final ok = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BlocProvider.value(
                                value: cubit,
                                child: AddMemberScreen(houseId: widget.houseId),
                              ),
                            ),
                          );
                          if (ok == true) {
                            // đã invite xong -> cubit.fetch đã gọi trong invite()
                          }
                        },
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final MemberModel member;

  final bool showSelector;
  final bool selected;
  final bool disabled;
  final VoidCallback? onSelect;

  const _MemberCard({
    required this.member,
    required this.showSelector,
    required this.selected,
    required this.disabled,
    required this.onSelect,
  });

  String _statusText(String status) {
    switch (status) {
      case 'OWNER':
        return 'Chủ nhà';
      case 'ADMIN':
        return 'Quản trị';
      case 'MEMBER':
        return 'Thành viên';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final firstChar = member.fullName.trim().isNotEmpty ? member.fullName.trim()[0].toUpperCase() : '?';

    return Card(
      color: Colors.white,
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showSelector) ...[
              InkWell(
                onTap: onSelect,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: disabled
                          ? Colors.grey
                          : (selected ? AppColors.mainColor : Colors.black45),
                      width: 2,
                    ),
                    color: selected
                        ? (disabled ? Colors.grey.shade300 : AppColors.mainColor)
                        : Colors.transparent,
                  ),
                  child: selected
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 10),
            ],
            CircleAvatar(backgroundColor: AppColors.mainColor, child: Text(firstChar)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          member.fullName,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (member.isOwner)
                        const Tooltip(
                          message: 'Chủ nhà',
                          child: Icon(Icons.workspace_premium, size: 20, color: Colors.green),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(member.email, style: const TextStyle(fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(
                    'Vai trò: ${_statusText(member.role)}',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:domus/config/app_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/app_colors.dart';
import 'bloc/members_cubit.dart';

class AddMemberScreen extends StatefulWidget {
  final String houseId;
  const AddMemberScreen({super.key, required this.houseId});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final _emailCtl = TextEditingController();
  String _role = 'MEMBER'; // default
  bool _loading = false;

  bool _isEmail(String s) {
    final v = s.trim();
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);
  }

  Future<void> _pickRole() async {
    final picked = await showModalBottomSheet<String>(
      backgroundColor: AppColors.backgroundColor,
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Quản trị'),
              onTap: () => Navigator.pop(context, 'ADMIN'),
            ),
            ListTile(
              title: const Text('Thành viên'),
              onTap: () => Navigator.pop(context, 'MEMBER'),
            ),
          ],
        ),
      ),
    );

    if (picked != null) setState(() => _role = picked);
  }

  @override
  void dispose() {
    _emailCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MembersCubit>();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        foregroundColor: AppColors.backgroundColor,
        backgroundColor: AppColors.mainColor,
        title: const Text('Thêm thành viên', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _emailCtl,
              textInputAction: TextInputAction.done,
              style: const TextStyle(fontSize: 14),
              minLines: 1,
              maxLines: 2, // địa chỉ dài thì tự xuống dòng nhẹ
              decoration: InputDecoration(
                labelText: 'Email',
                // hintText: 'Số nhà, đường, phường/xã, quận/huyện...',
                prefixIcon: const Icon(Icons.email),
                filled: true,
                fillColor: Colors.white,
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
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Vui lòng nhập email' : null,
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pickRole,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelStyle: const TextStyle(color: Colors.black),
                  prefixIcon: const Icon(Icons.person_pin),
                  fillColor: Colors.white,
                  filled: true,
                  labelText: 'Vai trò',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                    borderSide: BorderSide(color: AppColors.mainColor),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(_role == 'ADMIN' ? 'Quản trị' : 'Thành viên'),
                    ),
                    const Icon(Icons.keyboard_arrow_down),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.mainColor),
                onPressed: _loading
                    ? null
                    : () async {
                  final email = _emailCtl.text.trim();
                  if (!_isEmail(email)) {
                    AppNotice.error(context, 'Email không hợp lệ');
                    return;
                  }

                  setState(() => _loading = true);
                  final err = await cubit.invite(
                    houseId: widget.houseId,
                    email: email,
                    role: _role, // ADMIN or MEMBER
                  );
                  if (!mounted) return;
                  setState(() => _loading = false);

                  if (err == null) {
                    AppNotice.success(context, 'Gửi lời mời thành công');
                    Navigator.pop(context, true);
                  } else {
                    AppNotice.error(context, err);
                  }
                },
                child: _loading
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text('Gửi lời mời', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

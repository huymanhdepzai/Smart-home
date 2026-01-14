import 'package:domus/config/app_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/app_colors.dart';
import '../../../../di.dart';
import '../../notifications/data/models/invitation_model.dart';
import '../../notifications/presentation/bloc/invitation_decision_cubit.dart';

class InvitationDetailScreen extends StatefulWidget {
  final InvitationModel invitation;
  const InvitationDetailScreen({super.key, required this.invitation});

  @override
  State<InvitationDetailScreen> createState() => _InvitationDetailScreenState();
}

class _InvitationDetailScreenState extends State<InvitationDetailScreen> {
  String _statusText(String status) {
    switch (status) {
      case 'PENDING':
        return 'Chờ duyệt';
      case 'ACCEPTED':
        return 'Đã chấp nhận';
      case 'REJECTED':
        return 'Đã từ chối';
      default:
        return status;
    }
  }
  String _roleText(String status) {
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
  String _formatDateTime(String? iso) {
    if (iso == null || iso.isEmpty) return '---';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;

    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}/${two(dt.month)}/${dt.year} ${two(dt.hour)}:${two(dt.minute)}';
  }

  Future<bool> _confirmReject(BuildContext context) async {
    final res = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Từ chối lời mời?'),
        content: const Text('Bạn chắc chắn muốn từ chối lời mời này chứ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Từ chối'),
          ),
        ],
      ),
    );
    return res == true;
  }

  @override
  Widget build(BuildContext context) {
    final invitation = widget.invitation;
    final isPending = invitation.status == 'PENDING';

    return BlocProvider(
      create: (_) => sl<InvitationDecisionCubit>(),
      child: BlocListener<InvitationDecisionCubit, InvitationDecisionState>(
        listener: (context, state) {
          if (state is InvitationDecisionSuccess) {
            AppNotice.success(context, state.message);
            Navigator.pop(context, true); // trả về true để màn list refresh
          } else if (state is InvitationDecisionFailure) {
            AppNotice.error(context, state.message);
          }
        },
        child: BlocBuilder<InvitationDecisionCubit, InvitationDecisionState>(
          builder: (context, state) {
            final loading = state is InvitationDecisionLoading;

            return Scaffold(
              backgroundColor: AppColors.backgroundColor,
              appBar: AppBar(
                title: const Text(
                  'Thông tin chi tiết',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                backgroundColor: AppColors.backgroundColor,
                foregroundColor: AppColors.mainColor,
                elevation: 0,
              ),

              // 2 nút floating
              floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
              floatingActionButton: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: FloatingActionButton.extended(
                          heroTag: 'accept_btn',
                          onPressed: (!isPending || loading)
                              ? null
                              : () => context.read<InvitationDecisionCubit>().accept(invitation.id),
                          backgroundColor: AppColors.mainColor,
                          foregroundColor: Colors.white,
                          icon: loading
                              ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                              : const Icon(Icons.check),
                          label: const Text('Đồng ý'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FloatingActionButton.extended(
                          heroTag: 'reject_btn',
                          onPressed: (!isPending || loading)
                              ? null
                              : () async {
                            final ok = await _confirmReject(context);
                            if (!ok) return;
                            if (!mounted) return;
                            context.read<InvitationDecisionCubit>().reject(invitation.id);
                          },
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          icon: const Icon(Icons.close),
                          label: const Text('Từ chối'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              body: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90), // chừa chỗ cho 2 nút floating
                children: [
                  _InfoTile(label: 'Tên nhà', value: invitation.houseName.isEmpty ? '---' : invitation.houseName),
                  const SizedBox(height: 10),
                  _InfoTile(label: 'Chủ nhà', value: invitation.ownerName.isEmpty ? '---' : invitation.ownerName),
                  const SizedBox(height: 10),
                  _InfoTile(label: 'Thời gian', value: _formatDateTime(invitation.joinedAt)),
                  const SizedBox(height: 10),
                  _InfoTile(label: 'Vai trò', value: invitation.role.isEmpty ? '---' : _roleText(invitation.role)),
                  const SizedBox(height: 10),
                  _InfoTile(label: 'Trạng thái', value: _statusText(invitation.status)),
                  if (!isPending)
                    const Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: Text(
                        'Lời mời này đã được xử lý nên không thể thao tác.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.mainColor,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/app_colors.dart';
import '../../../../di.dart';
import '../../notifications/presentation/bloc/invitations_cubit.dart';
import 'invitation_detail_screen.dart';


class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<InvitationsCubit>()..fetch(),
      child: const _NotificationsView(),
    );
  }
}

class _NotificationsView extends StatelessWidget {
  const _NotificationsView();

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.mainColor,
        foregroundColor: Colors.white,
        title: const Text(
          'Thông báo',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: BlocBuilder<InvitationsCubit, InvitationsState>(
        builder: (context, state) {
          if (state is InvitationsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is InvitationsFailure) {
            return Center(
              child: Text(
                'Lỗi: ${state.message}',
                textAlign: TextAlign.center,
              ),
            );
          }

          if (state is InvitationsLoaded) {
            if (state.items.isEmpty) {
              return const Center(
                  child: Text('Không có thông báo nào'));
            }

            return RefreshIndicator(
              onRefresh: () => context.read<InvitationsCubit>().fetch(),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                itemCount: state.items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = state.items[index];
                  final isPending = item.status == 'PENDING';

                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () async {
                      final changed = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => InvitationDetailScreen(invitation: item),
                        ),
                      );

                      if (changed == true && context.mounted) {
                        context.read<InvitationsCubit>().fetch();
                      }
                    },

                    child: Card(
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.houseName.isEmpty ? '---' : item.houseName,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.mainColor,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Chủ nhà: ${item.ownerName.isEmpty ? '---' : item.ownerName}',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            if (isPending)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.backgroundColor,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: AppColors.mainColor.withOpacity(0.25)),
                                ),
                                child: Text(
                                  _statusText(item.status),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.mainColor,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

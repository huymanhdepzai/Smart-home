// import 'package:domus/config/app_colors.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:domus/di.dart';
// import '../presentation/cubit/device_cubit.dart';
//
// class DevicesScreen extends StatelessWidget {
//   static const routeName = '/devices-component';
//
//   final String houseId;
//   const DevicesScreen({super.key, required this.houseId});
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) => sl<DeviceCubit>()..fetchByHouse(houseId),
//       child: Scaffold(
//         appBar: AppBar(
//           foregroundColor: AppColors.mainColor,
//           backgroundColor: AppColors.backgroundColor,
//           title: const Text('Danh sách thiết bị'),
//         ),
//         body: BlocBuilder<DeviceCubit, DeviceState>(
//           builder: (context, state) {
//             return state.when(
//               initial: () => const SizedBox.shrink(),
//               loading: () => const Center(child: CircularProgressIndicator()),
//               failure: (msg) => Center(child: Text(msg)),
//               loaded: (devices) {
//                 if (devices.isEmpty) {
//                   return const Center(child: Text('Không có thiết bị'));
//                 }
//
//                 return RefreshIndicator(
//                   onRefresh: () => context.read<DeviceCubit>().fetchByHouse(houseId),
//                   child: ListView.separated(
//                     physics: const AlwaysScrollableScrollPhysics(),
//                     itemCount: devices.length,
//                     separatorBuilder: (_, __) => const Divider(height: 1),
//                     itemBuilder: (context, i) {
//                       final d = devices[i];
//                       return ListTile(
//                         leading: Icon(
//                           d.isOnline ? Icons.wifi : Icons.wifi_off,
//                         ),
//                         title: Text(d.name),
//                         subtitle: Text('Type: ${d.typeCode} • SN: ${d.serialNo}'),
//                         trailing: const Icon(Icons.chevron_right),
//                         onTap: () {
//                           // TODO: vào màn chi tiết thiết bị nếu cần
//                         },
//                       );
//                     },
//                   ),
//                 );
//               },
//             );
//           },
//         ),
//       ),
//     );
//   }
// }

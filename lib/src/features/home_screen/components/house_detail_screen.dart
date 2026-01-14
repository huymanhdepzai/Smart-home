import 'dart:async';

import 'package:dio/dio.dart';
import 'package:domus/config/app_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../config/app_colors.dart';
import '../../../../di.dart';
import '../../home_screen/data/models/house_model.dart';
import '../../user/presentation/cubit/user_cubit.dart';
import '../data/repositories/house_repository.dart';

class HouseDetailScreen extends StatefulWidget {
  final HouseModel house;
  const HouseDetailScreen({super.key, required this.house});

  @override
  State<HouseDetailScreen> createState() => _HouseDetailScreenState();
}

class _HouseDetailScreenState extends State<HouseDetailScreen> {
  LatLng? _latLng;

  @override
  void initState() {
    super.initState();
    _latLng = _parseLatLng(widget.house.mapId);
  }
  Future<void> _confirmDeleteHouse({
    required String houseId,
    required String houseName,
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
            setState(() => errorText = 'Email không khớp. Vui lòng nhập đúng email của bạn.');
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

              try {
                await _deleteHouseApi(houseId);
                if (ctx.mounted) Navigator.of(ctx).pop(true);
              } catch (_) {
                if (!ctx.mounted) return;
                setState(() {
                  isLoading = false;
                  errorText = 'Xóa nhà thất bại. Vui lòng thử lại.';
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
              title: const Text('Xác nhận xóa nhà', style: TextStyle(color: AppColors.mainColor, fontSize: 18, fontWeight: FontWeight.bold),textAlign: TextAlign.center,),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Bạn đang xóa nhà $houseName. Toàn bộ dữ liệu của nhà sẽ bị xóa. Vui lòng xác nhận.',
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailCtl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      fillColor: Colors.white,
                      filled: true,
                      hintStyle: const TextStyle(color: Colors.grey),
                      hintText: userEmail.isEmpty ? 'Nhập email của bạn' : userEmail,
                      labelText: 'Nhập lại email để xác nhận',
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
                    onChanged: (_) {
                      if (errorText != null) setState(() => errorText = null);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  style: TextButton.styleFrom(backgroundColor: AppColors.mainColor),
                  onPressed: (isCounting || isLoading)
                      ? null
                      : () {
                    disposeTimer();
                    Navigator.of(ctx).pop(false);
                  },
                  child: const Text('Hủy', style: TextStyle(fontSize: 16,color: Colors.white)),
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
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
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
      AppNotice.success(context, 'Đã xóa nhà');
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _deleteHouseApi(String houseId) async {
    await sl<HouseRepository>().deleteHouse(houseId);
  }


  Future<void> _openGoogleMapsDirections() async {
    final p = _latLng;
    if (p == null) return;

    // Android: mở Google Maps điều hướng trực tiếp
    final androidNav = Uri.parse('google.navigation:q=${p.latitude},${p.longitude}&mode=d');

    // iOS (Google Maps app nếu có)
    final iosNav = Uri.parse('comgooglemaps://?daddr=${p.latitude},${p.longitude}&directionsmode=driving');

    // Fallback universal (mở app nếu có hoặc web)
    final web = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${p.latitude},${p.longitude}&travelmode=driving',
    );

    if (await canLaunchUrl(androidNav)) {
      await launchUrl(androidNav, mode: LaunchMode.externalApplication);
      return;
    }
    if (await canLaunchUrl(iosNav)) {
      await launchUrl(iosNav, mode: LaunchMode.externalApplication);
      return;
    }

    await launchUrl(web, mode: LaunchMode.externalApplication);
  }



  LatLng? _parseLatLng(String mapId) {
    // mapId ví dụ: "37.42199818917919,-122.08399984985589"
    final parts = mapId.split(',');
    if (parts.length != 2) return null;

    final lat = double.tryParse(parts[0].trim());
    final lng = double.tryParse(parts[1].trim());
    if (lat == null || lng == null) return null;

    return LatLng(lat, lng);
  }

  String _formatCreatedAt(String? createdAt) {
    if (createdAt == null || createdAt.isEmpty) return '---';
    final dt = DateTime.tryParse(createdAt);
    if (dt == null) return createdAt; // nếu backend không phải ISO thì hiện nguyên chuỗi

    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}/${two(dt.month)}/${dt.year} ${two(dt.hour)}:${two(dt.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final house = widget.house;
    final user = context.select((UserCubit c) => c.state.maybeWhen(
      loaded: (u) => u,
      loading: (cached) => cached,
      failure: (_, cached) => cached,
      orElse: () => null,
    ));

    final userId = user?.id;
    final userEmail = user?.email ?? '';
    final canDelete = userId != null && house.ownerId == userId;


    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text('Thông tin chi tiết', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,),textAlign: TextAlign.center,),
        backgroundColor: AppColors.backgroundColor,
        foregroundColor: AppColors.mainColor,
        elevation: 0,
      ),
      floatingActionButton: SpeedDial(
        icon: Icons.menu,
        activeIcon: Icons.close,
        backgroundColor: AppColors.mainColor,
        foregroundColor: Colors.white,
        overlayOpacity: 0.35,
        spacing: 10,
        spaceBetweenChildren: 8,
        children: [
          SpeedDialChild(
            shape: const CircleBorder(),
            child: const Icon(Icons.directions,color: Colors.white),
            backgroundColor: AppColors.mainColor,
            labelBackgroundColor: Colors.white,
            label: 'Chỉ đường',
            onTap: _openGoogleMapsDirections,
          ),
          if (canDelete)
            SpeedDialChild(
              shape: const CircleBorder(),
              child: const Icon(Icons.delete, color: Colors.white),
              backgroundColor: AppColors.mainColor,
              labelBackgroundColor: Colors.white,
              label: 'Xóa nhà',
              onTap: () => _confirmDeleteHouse(
                houseId: house.id,
                houseName: house.name,
                userEmail: userEmail,
              ),
            ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _InfoTile(label: 'Tên nhà', value: house.name),
          const SizedBox(height: 10),
          _InfoTile(label: 'Địa chỉ', value: house.address),
          const SizedBox(height: 10),
          _InfoTile(label: 'Ngày tạo', value: _formatCreatedAt(house.createdAt)),
          const SizedBox(height: 16),

          const Text(
            'Vị trí trên bản đồ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.mainColor,
            ),
          ),
          const SizedBox(height: 10),

          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 260,
              child: _latLng == null
                  ? const Center(
                child: Text(
                  'Địa chỉ không hợp lệ',
                  textAlign: TextAlign.center,
                ),
              )
                  : GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: _latLng!,
                  zoom: 16,
                ),
                markers: {
                  Marker(
                    markerId: MarkerId(house.id),
                    position: _latLng!,
                    infoWindow: InfoWindow(
                      title: house.name,
                      snippet: house.address,
                    ),
                  ),
                },
                myLocationButtonEnabled: false,
                zoomControlsEnabled: true,
              ),
            ),
          ),
        ],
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

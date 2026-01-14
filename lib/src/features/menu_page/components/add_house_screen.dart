import 'package:domus/config/app_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../config/app_colors.dart';
import 'bloc/create_house_cubit.dart';


class AddHouseScreen extends StatefulWidget {
  const AddHouseScreen({super.key});

  @override
  State<AddHouseScreen> createState() => _AddHouseScreenState();
}

class _AddHouseScreenState extends State<AddHouseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtl = TextEditingController();
  final _addressCtl = TextEditingController();

  GoogleMapController? _mapController;

  bool _loadingLocation = true;
  LatLng? _center;
  LatLng? _pickedLatLng;
  String? _mapId;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _addressCtl.dispose();
    super.dispose();
  }

  Future<void> _initLocation() async {
    setState(() => _loadingLocation = true);
    try {
      final pos = await _getCurrentPosition();
      final start = LatLng(pos.latitude, pos.longitude);

      setState(() {
        _center = start;
        _pickedLatLng = start;
        _mapId = '${start.latitude},${start.longitude}';
        _loadingLocation = false;
      });
    } catch (e) {
      setState(() => _loadingLocation = false);
      if (!mounted) return;
      AppNotice.error(context, 'Không lấy được vị trí: $e');
    }
  }

  Future<Position> _getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Vui lòng bật Location Services');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw Exception('Bạn đã từ chối quyền vị trí');
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Quyền vị trí bị từ chối vĩnh viễn (mở Settings để cấp lại)');
    }

    return Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_mapId == null) {
      AppNotice.error(context, 'Vui lòng chọn vị trí trên bản đồ');
      return;
    }

    context.read<CreateHouseCubit>().createHouse(
      name: _nameCtl.text.trim(),
      address: _addressCtl.text.trim(),
      mapId: _mapId!,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CreateHouseCubit, CreateHouseState>(
      listener: (context, state) {
        if (state is CreateHouseFailure) {
          AppNotice.success(context, state.message);
        }
        if (state is CreateHouseSuccess) {
          Navigator.pop(context, state.house);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: AppBar(
          backgroundColor: AppColors.mainColor,
          foregroundColor: AppColors.backgroundColor,
          title: const Text(
            'Thêm nhà mới',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: 'Lấy lại vị trí hiện tại',
              icon: const Icon(Icons.my_location),
              onPressed: _initLocation,
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      children: [
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _nameCtl,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(fontSize: 14),
                          decoration: InputDecoration(
                            labelText: 'Tên nhà',
                            prefixIcon: const Icon(Icons.home_outlined),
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
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Vui lòng nhập tên nhà' : null,
                        ),

                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _addressCtl,
                          textInputAction: TextInputAction.done,
                          style: const TextStyle(fontSize: 14),
                          minLines: 1,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: 'Địa chỉ',
                            hintText: 'Số nhà, đường, phường/xã, quận/huyện...',
                            prefixIcon: const Icon(Icons.location_on_outlined),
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
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Vui lòng nhập địa chỉ' : null,
                        ),
                        const SizedBox(height: 16),

                        const Text(
                          'Vị trí trên bản đồ',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.mainColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 260,
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.mainColor.withOpacity(0.25)),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: _loadingLocation
                                ? const Center(child: CircularProgressIndicator())
                                : (_center == null)
                                ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('Không có vị trí khởi tạo'),
                                  const SizedBox(height: 8),
                                  ElevatedButton(
                                    onPressed: _initLocation,
                                    child: const Text('Thử lại'),
                                  ),
                                ],
                              ),
                            )
                                : Stack(
                              children: [
                                GoogleMap(
                                  initialCameraPosition: CameraPosition(
                                    target: _center!,
                                    zoom: 16,
                                  ),
                                  myLocationEnabled: true,
                                  myLocationButtonEnabled: true,
                                  onMapCreated: (c) => _mapController = c,
                                  onCameraMove: (pos) {
                                    _center = pos.target;
                                  },
                                  onCameraIdle: () {
                                    final p = _center;
                                    if (p == null) return;
                                    setState(() {
                                      _pickedLatLng = p;
                                      _mapId = '${p.latitude},${p.longitude}';
                                    });
                                  },
                                ),

                                const Center(
                                  child: Icon(Icons.location_pin, size: 46, color: Colors.red),
                                ),

                                Positioned(
                                  left: 12,
                                  right: 12,
                                  bottom: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.45),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      _mapId ?? 'Chưa chọn',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        if (_pickedLatLng != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            'Tọa độ ${_pickedLatLng!.latitude.toStringAsFixed(6)} | ${_pickedLatLng!.longitude.toStringAsFixed(6)}',
                            style: const TextStyle(fontSize: 12, color: AppColors.mainColor),
                          ),
                        ],

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),

                BlocBuilder<CreateHouseCubit, CreateHouseState>(
                  builder: (context, state) {
                    final loading = state is CreateHouseSubmitting;
                    return SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: loading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.mainColor,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: AppColors.mainColor.withOpacity(0.4),
                          disabledForegroundColor: Colors.white.withOpacity(0.8),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: loading
                            ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                            : const Text('Tạo nhà', style: TextStyle(fontSize: 18)),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

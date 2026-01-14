import 'dart:async';

import 'package:flutter/material.dart';
import '../../../../../../config/app_colors.dart';
import '../../../../../../config/app_notice.dart';
import '../../../../../../di.dart';
import '../../../../devices/data/models/device_model.dart';
import '../../../../devices/data/repositories/device_repository.dart';

class DeviceControlScreen extends StatefulWidget {
  final DeviceModel device;

  const DeviceControlScreen({
    super.key,
    required this.device,
  });

  @override
  State<DeviceControlScreen> createState() => _DeviceControlScreenState();
}

class _DeviceControlScreenState extends State<DeviceControlScreen> {
  DeviceModel? _device;
  bool _isLoading = true;

  // Đang gửi lệnh cho endpoint nào (để disable tap + show loading tại tile)
  int? _sendingEndpointId;

  DeviceRepository get _repo => sl<DeviceRepository>();

  @override
  void initState() {
    super.initState();
    _fetchDeviceStatus();
  }

  Future<void> _fetchDeviceStatus() async {
    setState(() => _isLoading = true);
    try {
      final devices = await _repo.getDevicesByRoom(widget.device.roomId);
      if (devices.isNotEmpty) {
        // Nếu muốn chính xác theo deviceId:
        // final found = devices.firstWhere((d) => d.id == widget.device.id, orElse: () => devices.first);
        setState(() => _device = devices.first);
      } else {
        setState(() => _device = null);
      }
    } catch (e) {
      AppNotice.error(context, 'Không thể tải trạng thái: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Helper: lấy giá trị int ON/OFF từ endpoint (nếu có)
    int? _getSwitchValue(DeviceEndpointModel ep) => ep.value.maybeWhen(
      switchValue: (v) => v,
      orElse: () => null,
    );

    ({double temperature, double humidity})? _getDht(DeviceEndpointModel ep) {
      return ep.value.maybeWhen(
        dht11Value: (temperature, humidity) => (temperature: temperature, humidity: humidity),
        orElse: () => null,
      );
    }


  Future<void> _toggleEndpoint(DeviceEndpointModel ep) async {
    if (_device == null) return;
    if (_sendingEndpointId != null) return; // đang gửi lệnh rồi thì chặn

    // ❌ Chặn gửi lệnh với endpoint id=4 (cảm biến)
    if (ep.id == 4) {
      AppNotice.error(context, 'Thiết bị cảm biến (ID 4) không hỗ trợ bật/tắt.');
      return;
    }

    final current = _getSwitchValue(ep);
    if (current == null) {
      AppNotice.error(context, 'Thiết bị này không hỗ trợ bật/tắt.');
      return;
    }

    final cmd = (current == 1) ? "TURN_OFF" : "TURN_ON";

    setState(() => _sendingEndpointId = ep.id);
    try {
      await _repo.sendCommand(
        deviceId: _device!.id,
        endpointId: ep.id,
        command: cmd,
      );

      AppNotice.success(context, 'Đã gửi lệnh $cmd');
      await _fetchDeviceStatus(); // reload để cập nhật value mới
    } catch (e) {
      AppNotice.error(context, 'Gửi lệnh thất bại: $e');
    } finally {
      if (mounted) setState(() => _sendingEndpointId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        title: Text(
          'Điều khiển • ${widget.device.name}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(onPressed: _fetchDeviceStatus, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _device == null
          ? const Center(child: Text('Không tìm thấy thiết bị trong phòng này'))
          : _buildDeviceDetail(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _device == null ? null : _showAddEndpointSheet,
        backgroundColor: AppColors.mainColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_circle_outline),
        label: const Text('Thêm thiết bị'),
      ),
    );
  }

  Widget _buildDeviceDetail() {
    final raw = _device?.endpoints ?? [];

    // ✅ Ưu tiên id=4 lên đầu
    final endpoints = [...raw]..sort((a, b) {
      if (a.id == 4 && b.id != 4) return -1;
      if (a.id != 4 && b.id == 4) return 1;
      return a.id.compareTo(b.id);
    });

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildStatusHeader(),
        const SizedBox(height: 20),
        const Text('Danh sách thiết bị', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        if (endpoints.isEmpty)
          const Text('Chưa có thiết bị nào được thêm.')
        else
          ...endpoints.map(_buildEndpointTile),
      ],
    );
  }

  Widget _buildStatusHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.mainColor.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _device?.name ?? 'N/A',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz),
                onSelected: (v) {
                  if (v == 'delete_device') _confirmDeleteDevice();
                },
                itemBuilder: (ctx) => const [
                  PopupMenuItem(
                    value: 'delete_device',
                    child: Text('Xóa'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (_device?.isOnline ?? false) ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(width: 8),
              Text((_device?.isOnline ?? false) ? 'Trực tuyến' : 'Ngoại tuyến'),
            ],
          ),
          if (_sendingEndpointId != null) ...[
            const SizedBox(height: 10),
            const Text('Đang gửi lệnh...', style: TextStyle(fontSize: 12, color: Colors.black54)),
          ]
        ],
      ),
    );
  }
  Future<void> _confirmDeleteDevice() async {
    final device = _device;
    if (device == null) return;

    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final ctl = TextEditingController();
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
          final typed = ctl.text.trim();
          final expected = device.name.trim();

          if (typed.isEmpty || typed != expected) {
            setState(() => errorText = 'Tên thiết bị không khớp. Vui lòng nhập đúng tên: "$expected"');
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
                await _repo.deleteDevice(device.id);
                if (ctx.mounted) Navigator.of(ctx).pop(true);
              } catch (e) {
                if (!ctx.mounted) return;
                setState(() {
                  isLoading = false;
                  errorText = 'Xóa thiết bị thất bại. Vui lòng thử lại.';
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
                'Xác nhận xóa thiết bị',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.mainColor, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Bạn đang xóa thiết bị "${device.name}". Hành động này không thể hoàn tác.'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: ctl,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      labelText: 'Nhập đúng tên thiết bị để xác nhận',
                      hintText: device.name,
                      errorText: errorText,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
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
                  child: const Text('Hủy', style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: (isCounting || isLoading) ? null : () => startCountdownAndDelete(setState),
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

    // ✅ xóa xong: quay về trang trước
    if (ok == true && mounted) {
      AppNotice.success(context, 'Đã xóa thiết bị');
      Navigator.of(context).pop(true);
    }
  }
  Widget _buildEndpointTile(DeviceEndpointModel e) {
    final device = _device;
    if (device == null) return const SizedBox.shrink();

    final isSendingThis = _sendingEndpointId == e.id;
    final canSwipeDelete = !isSendingThis && _sendingEndpointId == null;

    Future<bool> _confirmAndDeleteEndpoint() async {
      final ok = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) {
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
                  await _repo.deleteEndpoint(deviceId: device.id, endpointId: e.id);
                  if (ctx.mounted) Navigator.of(ctx).pop(true);
                } catch (_) {
                  if (!ctx.mounted) return;
                  setState(() {
                    isLoading = false;
                    errorText = 'Xóa endpoint thất bại. Vui lòng thử lại.';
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
                  'Xác nhận xóa',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.mainColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Bạn đang xóa "${e.name.isNotEmpty ? e.name : 'Endpoint ${e.id}'}" (ID: ${e.id}).',
                    ),
                    const SizedBox(height: 8),
                    const Text('Hành động này không thể hoàn tác.'),
                    if (errorText != null) ...[
                      const SizedBox(height: 10),
                      Text(errorText!, style: const TextStyle(color: Colors.red)),
                    ],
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
                    child: const Text('Hủy', style: TextStyle(fontSize: 16, color: Colors.white)),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: (isCounting || isLoading) ? null : () => startCountdownAndDelete(setState),
                    child: isLoading
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                        : Text(isCounting ? 'Xóa ($secondsLeft)' : 'Xóa'),
                  ),
                ],
              );
            },
          );
        },
      );

      return ok == true;
    }

    // ---------- build card UI ----------
    Widget card;

    // ✅ Sensor tile id=4: luôn hiển thị, chưa có data thì ---
    if (e.id == 4) {
      final dht = _getDht(e);
      final tempLabel = dht != null ? '${dht.temperature.toStringAsFixed(1)}°C' : '---';
      final humLabel = dht != null ? '${dht.humidity.toStringAsFixed(1)}%' : '---';

      card = Card(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            onTap: null, // ❌ không cho gửi lệnh
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.blueGrey.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.thermostat, color: Colors.blueGrey),
            ),
            title: Text(
              e.name.isNotEmpty ? e.name : 'Cảm biến môi trường',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  _sensorChip(icon: Icons.device_thermostat, label: tempLabel),
                  const SizedBox(width: 8),
                  _sensorChip(icon: Icons.water_drop, label: humLabel),
                ],
              ),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.sensors, color: Colors.blueGrey),
                const SizedBox(height: 4),
                Text('ID: ${e.id}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
              ],
            ),
          ),
        ),
      );
    } else {
      // ✅ Switch tile (id=1,2,3...)
      final sw = _getSwitchValue(e) ?? 0;
      final isOn = sw == 1;

      card = Card(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          onTap: (device.isOnline ?? false) && canSwipeDelete
              ? () => _toggleEndpoint(e)
              : null,
          leading: Icon(Icons.power_settings_new, color: isOn ? Colors.orange : Colors.grey),
          title: Text(e.name),
          subtitle: Text('ID: ${e.id}'),
          trailing: isSendingThis
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(
            isOn ? 'ON' : 'OFF',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isOn ? Colors.green : Colors.red,
            ),
          ),
        ),
      );
    }

    // ---------- swipe delete wrapper ----------
    return Dismissible(
      key: ValueKey('ep_${device.id}_${e.id}'),
      direction: canSwipeDelete ? DismissDirection.endToStart : DismissDirection.none,
      background: const SizedBox.shrink(),
      secondaryBackground: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        final deleted = await _confirmAndDeleteEndpoint();
        if (deleted) {
          if (mounted) AppNotice.success(context, 'Đã xóa endpoint');
          await _fetchDeviceStatus(); // ✅ load lại trang hiện tại
        }
        // ✅ không “dismiss” theo animation; list sẽ cập nhật sau reload
        return false;
      },
      child: card,
    );
  }

  Widget _sensorChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.blueGrey.withOpacity(0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.blueGrey.withOpacity(0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.blueGrey),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  void _showAddEndpointSheet() {
    final nameCtl = TextEditingController();

    final usedIds = (_device?.endpoints ?? []).map((e) => e.id).toSet();

    final availableIds = [1, 2, 3, 4].where((id) => !usedIds.contains(id)).toList();

    if (availableIds.isEmpty) {
      AppNotice.error(context, 'Đã đủ thiết bị, không còn chỗ trống');
      return;
    }

    int selectedId = availableIds.first;

    showModalBottomSheet(
      backgroundColor: AppColors.backgroundColor,
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Thêm thiết bị', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),

                DropdownButtonFormField<int>(
                  dropdownColor: Colors.white,
                  value: selectedId,
                  items: availableIds.map((id) {
                    final label = (id == 4) ? 'Cảm biến môi trường' : 'Thiết bị $id';
                    return DropdownMenuItem(
                      value: id,
                      child: Text(label, style: const TextStyle(color: Colors.black)),
                    );
                  }).toList(),
                  onChanged: (v) => setLocal(() => selectedId = v ?? availableIds.first),
                  decoration: const InputDecoration(labelText: 'Chọn ID thiết bị'),
                ),

                const SizedBox(height: 15),
                TextField(
                  controller: nameCtl,
                  decoration: const InputDecoration(labelText: 'Tên thiết bị (Đèn, quạt...)'),
                ),
                const SizedBox(height: 25),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mainColor,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: () async {
                    final name = nameCtl.text.trim();
                    if (name.isEmpty) {
                      AppNotice.error(context, 'Vui lòng nhập tên thiết bị');
                      return;
                    }
                    try {
                      await _repo.addEndpoint(
                        deviceId: _device!.id,
                        endpointId: selectedId,
                        name: name,
                        type: (selectedId == 4) ? 'SENSOR' : 'SWITCH',
                      );
                      if (mounted) Navigator.pop(ctx);
                      await _fetchDeviceStatus();
                      AppNotice.success(context, 'Đã thêm thiết bị');
                    } catch (e) {
                      AppNotice.error(context, 'Thêm thiết bị thất bại: $e');
                    }
                  },
                  child: const Text('Thêm', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

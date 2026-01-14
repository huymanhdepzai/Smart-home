import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wifi_scan/wifi_scan.dart';
import 'package:plugin_wifi_connect/plugin_wifi_connect.dart';
import '../../../../../../config/app_colors.dart';
import '../../../../../config/app_notice.dart';
import '../../../../../di.dart';
import '../../../rooms/data/models/room_model.dart';
import '../../data/repositories/device_repository.dart';
import '../cubit/device_cubit.dart';

class DeviceProvisionScreen extends StatefulWidget {
  final String houseId;
  final String userId;
  final RoomModel room;

  const DeviceProvisionScreen({
    super.key,
    required this.houseId,
    required this.userId,
    required this.room,
  });

  @override
  State<DeviceProvisionScreen> createState() => _DeviceProvisionScreenState();
}

class _DeviceProvisionScreenState extends State<DeviceProvisionScreen> {
  bool _scanning = false;
  bool _connecting = false;
  bool _sending = false;

  List<WiFiAccessPoint> _aps = [];
  String? _selectedEspSsid;

  final _espPasswordCtl = TextEditingController();
  String? _status;

  @override
  void dispose() {
    _espPasswordCtl.dispose();
    super.dispose();
  }
  Future<bool> _isInternetAvailable() async {
    try {
      // Thử gọi một request cực nhẹ tới google để check internet thực tế
      final response = await Dio().get(
        'https://8.8.8.8',
        options: Options(
          sendTimeout: const Duration(seconds: 3),
          receiveTimeout: const Duration(seconds: 3),
        ),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
  Future<bool> _ensurePermissions() async {
    final loc = await Permission.locationWhenInUse.request();
    if (!loc.isGranted) {
      if (mounted) setState(() => _status = 'Cần quyền Vị trí để quét Wi-Fi / đọc SSID');
      return false;
    }
    return true;
  }

  Future<void> _scanWifi() async {
    final okPerm = await _ensurePermissions();
    if (!okPerm) return;

    if (mounted) {
      setState(() {
        _scanning = true;
        _status = 'Đang quét Wi-Fi...';
      });
    }

    try {
      final canStart = await WiFiScan.instance.canStartScan(askPermissions: true);
      if (canStart != CanStartScan.yes) {
        if (mounted) setState(() => _status = 'Không thể scan: $canStart');
        return;
      }

      await WiFiScan.instance.startScan();

      final canGet = await WiFiScan.instance.canGetScannedResults(askPermissions: true);
      if (canGet != CanGetScannedResults.yes) {
        if (mounted) setState(() => _status = 'Không thể lấy kết quả scan: $canGet');
        return;
      }

      final results = await WiFiScan.instance.getScannedResults();

      final seen = <String>{};
      final filtered = <WiFiAccessPoint>[];
      for (final ap in results) {
        final s = ap.ssid.trim();
        if (s.isEmpty) continue;
        if (seen.add(s)) filtered.add(ap);
      }

      filtered.sort((a, b) => a.ssid.compareTo(b.ssid));

      if (mounted) {
        setState(() {
          _aps = filtered;
          _status = 'Tìm thấy ${filtered.length} mạng';
        });
      }
    } catch (e) {
      if (mounted) setState(() => _status = 'Lỗi quét Wi-Fi: $e');
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<bool> _connectToEsp(String ssid) async {
    if (mounted) {
      setState(() {
        _selectedEspSsid = ssid;
        _connecting = true;
        _status = 'Đang kết nối tới "$ssid"...';
      });
    }

    try {
      final pass = _espPasswordCtl.text.trim();

      bool? connected;
      if (pass.isEmpty) {
        connected = await PluginWifiConnect.connect(ssid, saveNetwork: false);
      } else {
        connected = await PluginWifiConnect.connectToSecureNetwork(
          ssid,
          pass,
          saveNetwork: false,
          isHidden: false,
          isWep: false,
          isWpa3: false,
        );
      }

      if (connected != true) {
        if (mounted) setState(() => _status = 'Kết nối ESP32 thất bại. Hãy thử lại.');
        return false;
      }

      await Future.delayed(const Duration(milliseconds: 900));
      await _ensurePermissions();

      final current = (await PluginWifiConnect.ssid) ?? ssid;
      if (mounted) setState(() => _status = 'Đã kết nối: $current');

      return true;
    } catch (e) {
      if (mounted) setState(() => _status = 'Lỗi kết nối: $e');
      return false;
    } finally {
      if (mounted) setState(() => _connecting = false);
    }
  }
  Future<bool> _waitForSwitchFromEsp({
    required String espSsid,
    required String homeSsid,
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final okPerm = await _ensurePermissions();
    if (!okPerm) return false;

    final target = homeSsid.trim();
    final esp = espSsid.trim();

    final end = DateTime.now().add(timeout);
    int lastShown = -1;

    while (DateTime.now().isBefore(end)) {
      final remain = end.difference(DateTime.now()).inSeconds;
      if (remain != lastShown) {
        lastShown = remain;
        if (mounted) {
          setState(() => _status = 'Đã gửi cấu hình, chờ chuyển về "$target"... (${remain + 1}s)');
        }
      }

      final currentRaw = ((await PluginWifiConnect.ssid) ?? '').trim();
      final current = currentRaw;
      final lower = current.toLowerCase();
      final isUnknown = current.isEmpty || lower.contains('unknown');

      // ✅ Thành công: về đúng Wi-Fi nhà
      if (current != esp) {
        if (mounted) setState(() => _status = '$esp đã kết nối với Wifi nhà');
        return true;
      }

      if (!isUnknown && current != esp && current != target) {
        if (mounted) {
          setState(() => _status = 'Đã chuyển sang "$current" nhưng không đúng "$target" ❌');
        }
        return false;
      }

      await Future.delayed(const Duration(milliseconds: 300));
    }

    final currentRaw = ((await PluginWifiConnect.ssid) ?? '').trim();
    final lower = currentRaw.toLowerCase();
    final isUnknown = currentRaw.isEmpty || lower.contains('unknown');

    if (mounted) {
      if (isUnknown) {
        setState(() => _status =
        'Hãy bật Location/GPS + Precise location cho app ');
      } else if (currentRaw == esp) {
        setState(() => _status = 'Không tự chuyển về "$target" sau ${timeout.inSeconds}s (vẫn ở ESP) ❌');
      } else {
        setState(() => _status = 'Không về đúng "$target" sau ${timeout.inSeconds}s (hiện tại: $currentRaw) ❌');
      }
    }
    return false;
  }

  Future<void> _sendConfigureJson({
    required String espSsid,
    required String homeSsid,
    required String homePass,
  }) async {
    if (mounted) {
      setState(() {
        _sending = true;
        _status = 'Đang gửi cấu hình (JSON) tới ESP32...';
      });
    }

    try {
      final dio = Dio(BaseOptions(
        baseUrl: 'http://192.168.4.1',
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
      ));

      final payload = {
        'ssid': homeSsid,
        'password': homePass,
        'roomId': (widget.room.id ?? '').toString(),
      };

      final res = await dio.post(
        '/configure',
        data: payload,
        options: Options(contentType: Headers.jsonContentType),
      );

      if (!mounted) return;
      setState(() => _status = 'POST thành công! (${res.statusCode})');

      final ok = await _waitForSwitchFromEsp(espSsid: espSsid, homeSsid: homeSsid);

      if (!mounted) return;

      if (ok) {
        // final deviceRepo = sl<DeviceRepository>();
        // await deviceRepo.createDevice(
        //   houseId: widget.houseId,
        //   roomId: widget.room.id,
        //   name: "ESP32 ${widget.room.name}", // Đặt tên mặc định theo phòng
        // );

        if (mounted) {
          AppNotice.success(context, 'Cấu hình và lưu thiết bị thành công!');
          Navigator.pop(context, true);
        }
      } else {
        AppNotice.error(context, 'Truyền thất bại: không tự chuyển mạng sau 4 giây.');
      }
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final data = e.response?.data;
      if (mounted) setState(() => _status = 'POST thất bại (${code ?? '-' }): $data');
      if (mounted) AppNotice.error(context, 'POST thất bại (${code ?? '-'})');
    } catch (e) {
      if (mounted) setState(() => _status = 'POST thất bại: $e');
      if (mounted) AppNotice.error(context, 'POST thất bại');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _showConfigureDialog({required String espSsid}) async {
    List<String> buildHomeSsidsFrom(List<WiFiAccessPoint> aps) {
      final set = <String>{};
      for (final ap in aps) {
        final s = ap.ssid.trim();
        if (s.isEmpty) continue;
        if (s == espSsid) continue; // loại Wi-Fi ESP32
        set.add(s);
      }
      final list = set.toList()..sort();
      return list;
    }

    await showDialog(
      context: context,
      barrierDismissible: !_sending,
      builder: (ctx) {
        bool refreshing = false;
        List<WiFiAccessPoint> localAps = List.of(_aps);
        List<String> items = buildHomeSsidsFrom(localAps);
        String? selectedHomeSsid = items.isNotEmpty ? items.first : null;
        final homePassCtl = TextEditingController();

        Future<void> refreshInDialog(void Function(void Function()) setLocal) async {
          setLocal(() => refreshing = true);

          try {
            final loc = await Permission.locationWhenInUse.request();
            if (!loc.isGranted) {
              if (!ctx.mounted) return;
              AppNotice.error(context, 'Cần quyền Vị trí để quét Wi-Fi');
              return;
            }

            final canStart = await WiFiScan.instance.canStartScan(askPermissions: true);
            if (canStart != CanStartScan.yes) {
              if (!ctx.mounted) return;
              AppNotice.error(context, 'Không thể scan: $canStart');
              return;
            }

            await WiFiScan.instance.startScan();

            final canGet = await WiFiScan.instance.canGetScannedResults(askPermissions: true);
            if (canGet != CanGetScannedResults.yes) {
              if (!ctx.mounted) return;
              AppNotice.error(context, 'Không thể lấy kết quả scan: $canGet');
              return;
            }

            final results = await WiFiScan.instance.getScannedResults();

            final seen = <String>{};
            final filtered = <WiFiAccessPoint>[];
            for (final ap in results) {
              final s = ap.ssid.trim();
              if (s.isEmpty) continue;
              if (seen.add(s)) filtered.add(ap);
            }
            filtered.sort((a, b) => a.ssid.compareTo(b.ssid));

            if (!ctx.mounted) return;

            localAps = filtered;
            items = buildHomeSsidsFrom(localAps);

            if (items.isEmpty) {
              selectedHomeSsid = null;
            } else if (selectedHomeSsid == null || !items.contains(selectedHomeSsid)) {
              selectedHomeSsid = items.first;
            }

            setLocal(() {});
          } catch (e) {
            if (!ctx.mounted) return;
            AppNotice.error(context, 'Lỗi quét Wi-Fi: $e');
          } finally {
            if (!ctx.mounted) return;
            setLocal(() => refreshing = false);
          }
        }

        Future<void> submit(void Function(void Function()) setLocal) async {
          final ssid = (selectedHomeSsid ?? '').trim();
          final pass = homePassCtl.text.trim();

          if (ssid.isEmpty) {
            AppNotice.error(context, 'Vui lòng chọn SSID Wi-Fi nhà');
            return;
          }

          Navigator.pop(ctx);

          await _sendConfigureJson(
            espSsid: espSsid,
            homeSsid: ssid,
            homePass: pass,
          );
        }

        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return AlertDialog(
              scrollable: true,
              backgroundColor: AppColors.backgroundColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              titlePadding: const EdgeInsets.fromLTRB(20, 16, 8, 0),
              contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              title: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Gửi cấu hình Wi-Fi nhà',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.mainColor,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Quét lại Wi-Fi',
                    onPressed: refreshing ? null : () => refreshInDialog(setLocal),
                    icon: refreshing
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Icon(Icons.refresh),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedHomeSsid,
                    dropdownColor: Colors.white,
                    isExpanded: true,
                    items: items.map((s) => DropdownMenuItem(value: s, child: Text(s,style: const TextStyle(color: Colors.black),))).toList(),
                    onChanged: refreshing ? null : (v) => setLocal(() => selectedHomeSsid = v),
                    decoration: InputDecoration(
                      labelText: 'SSID Wi-Fi nhà',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: homePassCtl,
                    obscureText: true,
                    enabled: !refreshing,
                    decoration: InputDecoration(
                      labelText: 'Password Wi-Fi nhà',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  if (items.isEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Không thấy Wi-Fi nhà trong danh sách. Nhấn nút refresh để quét lại.',
                      style: TextStyle(color: Colors.black.withOpacity(0.55), fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 6),
                ],
              ),
              actionsPadding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              actions: [
                TextButton(
                  onPressed: refreshing ? null : () => Navigator.pop(ctx),
                  child: const Text(
                    'Huỷ',
                    style: TextStyle(color: AppColors.mainColor, fontWeight: FontWeight.w700),
                  ),
                ),
                ElevatedButton(
                  onPressed: (_sending || refreshing) ? null : () => submit(setLocal),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mainColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text(
                    'Gửi',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ... các phần import giữ nguyên ...

  // Hàm thực hiện đăng ký thiết bị lên Server trước
  Future<void> _connectAndConfigure(String espSsid) async {
    if (mounted) {
      setState(() {
        _status = 'Đang đăng ký thiết bị lên hệ thống...';
        _connecting = true; // Hiển thị loading
      });
    }

    try {
      final deviceRepo = sl<DeviceRepository>();
      await deviceRepo.createDevice(
        houseId: widget.houseId,
        roomId: widget.room.id,
        name: "ESP32 ${widget.room.name}",
      );

      if (!mounted) return;
      setState(() => _status = 'Đăng ký server thành công. Đang kết nối ESP...');

      // 2. KẾT NỐI VÀO WIFI CỦA ESP32
      final ok = await _connectToEsp(espSsid);
      if (!ok || !mounted) {
        setState(() => _connecting = false);
        return;
      }

      // 3. HIỂN THỊ DIALOG ĐỂ NHẬP WIFI NHÀ VÀ GỬI CHO ESP32
      await _showConfigureDialog(espSsid: espSsid);

    } catch (e) {
      if (mounted) {
        setState(() {
          _status = 'Lỗi đăng ký thiết bị: $e';
          _connecting = false;
        });
        AppNotice.error(context, 'Lỗi đăng ký server: $e');
      }
    } finally {
      if (mounted) setState(() => _connecting = false);
    }
  }



  @override
  Widget build(BuildContext context) {
    final selected = _selectedEspSsid;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        foregroundColor: AppColors.mainColor,
        title: Text(
          'Kết nối ESP • ${widget.room.name}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: [
          if (_status != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.black.withOpacity(0.06)),
              ),
              child: Text('Trạng thái: ${_status!}', style: const TextStyle(fontSize: 13)),
            ),
            const SizedBox(height: 12),
          ],

          ElevatedButton.icon(
            onPressed: _scanning ? null : _scanWifi,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mainColor,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: _scanning
                ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
                : const Icon(Icons.wifi_find, color: Colors.white),
            label: const Text(
              'Quét Wi-Fi',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 12),

          const Text('Danh sách Wi-Fi (chọn ESP32 thích hợp)', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),

          if (_aps.isEmpty)
            Text(
              'Chưa có dữ liệu. Nhấn “Quét Wi-Fi”.',
              style: TextStyle(color: Colors.black.withOpacity(0.55)),
              textAlign: TextAlign.center,
            )
          else
            ..._aps.map((ap) {
              final ssid = ap.ssid.trim();
              final isSel = ssid == selected;

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSel ? AppColors.mainColor : Colors.black.withOpacity(0.06),
                    width: isSel ? 1.4 : 1,
                  ),
                ),
                child: ListTile(
                  title: Text(ssid, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('RSSI: ${ap.level}', style: TextStyle(color: Colors.black.withOpacity(0.55))),
                  trailing: (_connecting && isSel)
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.mainColor,
                      textStyle: const TextStyle(fontWeight: FontWeight.w700),
                      side: const BorderSide(color: AppColors.mainColor, width: 1),
                    ),
                    onPressed: _connecting || _sending ? null : () => _connectAndConfigure(ssid),
                    child: const Text('Kết nối'),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

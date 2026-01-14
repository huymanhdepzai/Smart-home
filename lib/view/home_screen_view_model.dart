import 'dart:math';

import 'package:domus/provider/base_model.dart';
import 'package:flutter/cupertino.dart';

import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class WeatherInfo {
  final double tempC;
  final int weatherCode; // Open-Meteo weathercode
  final String condition; // mô tả tiếng Việt
  final DateTime time;
  final String city;

  WeatherInfo({
    required this.tempC,
    required this.weatherCode,
    required this.condition,
    required this.time,
    required this.city,
  });
}

class HomeScreenViewModel extends BaseModel {
  //-------------VARIABLES-------------//
  int selectedIndex = 0;
  int randomNumber = 1;
  final PageController pageController = PageController();

  bool isLightOn = true;
  bool isACON = false;
  bool isSpeakerON = false;
  bool isFanON = false;

  bool isLightFav = false;
  bool isACFav = false;
  bool isSpeakerFav = false;
  bool isFanFav = false;

  void generateRandomNumber() {
    randomNumber = Random().nextInt(8);
    notifyListeners();
  }

  void lightFav() {
    isLightFav = !isLightFav;
    notifyListeners();
  }

  void acFav() {
    isACFav = !isACFav;
    notifyListeners();
  }

  void speakerFav() {
    isSpeakerFav = !isSpeakerFav;
    notifyListeners();
  }

  void fanFav() {
    isFanFav = !isFanFav;
    notifyListeners();
  }

  void acSwitch() {
    isACON = !isACON;
    notifyListeners();
  }

  void speakerSwitch() {
    isSpeakerON = !isSpeakerON;
    notifyListeners();
  }

  void fanSwitch() {
    isFanON = !isFanON;
    notifyListeners();
  }

  void lightSwitch() {
    isLightOn = !isLightOn;
    notifyListeners();
  }

  ///On tapping bottom nav bar items
  void onItemTapped(int index) {
    selectedIndex = index;
    pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
    );
    notifyListeners();
  }

  // ================= WEATHER (NO KEY) =================
  final Dio _dio = Dio();

  WeatherInfo? weather;
  bool weatherLoading = false;
  String? weatherError;

  DateTime? _lastWeatherFetch;
  static const Duration _cacheTtl = Duration(minutes: 10);

  /// Gọi 1 lần khi vào Home, có cache để khỏi gọi liên tục
  Future<void> loadWeatherIfNeeded() async {
    if (weather != null &&
        _lastWeatherFetch != null &&
        DateTime.now().difference(_lastWeatherFetch!) < _cacheTtl) {
      return;
    }
    await refreshWeather();
  }

  Future<void> refreshWeather() async {
    weatherLoading = true;
    weatherError = null;
    notifyListeners();

    try {
      // 1) Location service
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        throw Exception('Vui lòng bật Dịch vụ vị trí (GPS).');
      }

      // 2) Permission
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied) {
        throw Exception('Chưa được cấp quyền vị trí.');
      }
      if (perm == LocationPermission.deniedForever) {
        throw Exception('Quyền vị trí đã bị tắt vĩnh viễn. Hãy bật lại trong Cài đặt.');
      }

      // 3) Get position
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // 4) Call Open-Meteo (NO API KEY)
      final res = await _dio.get(
        'https://api.open-meteo.com/v1/forecast',
        queryParameters: {
          'latitude': pos.latitude,
          'longitude': pos.longitude,
          'current_weather': true,
          'timezone': 'auto',
        },
      );

      final data = res.data as Map<String, dynamic>;
      final cw = (data['current_weather'] as Map<String, dynamic>?);
      if (cw == null) throw Exception('Không lấy được dữ liệu thời tiết.');

      final temp = (cw['temperature'] as num).toDouble();
      final code = (cw['weathercode'] as num).toInt();
      final timeStr = (cw['time'] as String?) ?? '';
      final time = DateTime.tryParse(timeStr) ?? DateTime.now();

      // 5) City by reverse geocoding (offline via platform service)
      String city = '';
      final placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (placemarks.isNotEmpty) {
        city = (placemarks.first.locality ?? '').trim();
        if (city.isEmpty) {
          city = (placemarks.first.administrativeArea ?? '').trim();
        }
      }
      if (city.isEmpty) city = 'Vị trí hiện tại';

      weather = WeatherInfo(
        tempC: temp,
        weatherCode: code,
        condition: weatherDescFromCode(code),
        time: time,
        city: city,
      );

      _lastWeatherFetch = DateTime.now();
    } catch (e) {
      weatherError = e.toString();
    } finally {
      weatherLoading = false;
      notifyListeners();
    }
  }

  String weatherDescFromCode(int code) {
    // Open-Meteo weathercode -> mô tả tiếng Việt (gọn)
    switch (code) {
      case 0:
        return 'Trời quang';
      case 1:
        return 'Ít mây';
      case 2:
        return 'Mây rải rác';
      case 3:
        return 'Nhiều mây';
      case 45:
      case 48:
        return 'Sương mù';
      case 51:
      case 53:
      case 55:
        return 'Mưa phùn';
      case 56:
      case 57:
        return 'Mưa phùn đóng băng';
      case 61:
      case 63:
      case 65:
        return 'Mưa';
      case 66:
      case 67:
        return 'Mưa đóng băng';
      case 71:
      case 73:
      case 75:
        return 'Tuyết';
      case 77:
        return 'Hạt tuyết';
      case 80:
      case 81:
      case 82:
        return 'Mưa rào';
      case 85:
      case 86:
        return 'Tuyết rào';
      case 95:
        return 'Dông';
      case 96:
      case 99:
        return 'Dông kèm mưa đá';
      default:
        return 'Không rõ';
    }
  }

  /// Map weathercode -> asset icon của bạn
  String weatherAssetFromCode(int code) {
    if (code == 0) return 'assets/images/weather/4.png'; // clear
    if (code >= 1 && code <= 3) return 'assets/images/weather/1.png'; // cloudy
    if (code == 45 || code == 48) return 'assets/images/weather/3.png'; // fog/mist (nếu bạn có)
    if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
      return 'assets/images/weather/2.png'; // rain
    }
    if (code >= 71 && code <= 86) return 'assets/images/weather/0.png'; // snow
    if (code >= 95) return 'assets/images/weather/5.png'; // thunder
    return 'assets/images/weather/default.png';
  }
}

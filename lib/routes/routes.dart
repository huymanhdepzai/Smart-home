
import 'package:flutter/cupertino.dart';

import '../src/features/edit_profile/edit_profile.dart';
import '../src/features/home_screen/home_screen.dart';
import '../src/features/login_screen/login_screen.dart';
import '../src/features/login_screen/register_screen.dart';
import '../src/features/my_list_screen/my_list_screen.dart';
import '../src/features/savings_screen/savings_screen.dart';
import '../src/features/set_event_screen/set_event_screen.dart';
import '../src/features/settings_screen/settings_screen.dart';
import '../src/features/smart_ac/smart_ac.dart';
import '../src/features/smart_fan/smart_fan.dart';
import '../src/features/smart_light/smart_light.dart';
import '../src/features/smart_speaker/smart_speaker.dart';
import '../src/features/smart_tv/smart_tv.dart';
import '../src/features/splash_screen/splash_screen.dart';
import '../src/features/stats_screen/stats_screen.dart';


// Routes arranged in ascending order

final Map<String, WidgetBuilder> routes = {
  EditProfile.routeName: (context) => const EditProfile(),
  HomeScreen.routeName: (context) => const HomeScreen(),
  LoginScreen.routeName: (context) => const LoginScreen(),
  SavingsScreen.routeName: (context) => const SavingsScreen(),
  SetEventScreen.routeName: (context) => const SetEventScreen(),
  SettingScreen.routeName: (context) => const SettingScreen(),
  SmartAC.routeName: (context) => const SmartAC(),
  SmartFan.routeName: (context) => const SmartFan(),
  SmartTV.routeName: (context) => const SmartTV(),
  SmartLight.routeName: (context) => const SmartLight(),
  SmartSpeaker.routeName: (context) => const SmartSpeaker(),
  SplashScreen.routeName: (context) => const SplashScreen(),
  StatsScreen.routeName: (context) => const StatsScreen(),
  MyListScreen.routeName: (context) => const MyListScreen(),
  RegisterScreen.routeName: (_) => const RegisterScreen(),

};

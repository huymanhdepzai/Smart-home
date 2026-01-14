import 'package:domus/di.dart';
import 'package:domus/src/features/login_screen/components/body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../config/app_colors.dart';
import 'bloc/login_bloc.dart';

class LoginScreen extends StatelessWidget {
  static String routeName = '/login-component';
  const LoginScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoginBloc>(
      create: (_) => sl<LoginBloc>(),
      child: const Scaffold(
        backgroundColor: AppColors.backgroundColor,
        resizeToAvoidBottomInset: true,
        body: Body(),
      ),
    );
  }
}

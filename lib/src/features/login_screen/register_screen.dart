import 'package:domus/config/size_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:domus/di.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_notice.dart';
import 'bloc/register_bloc.dart';

class RegisterScreen extends StatelessWidget {
  static String routeName = '/register-component';
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return BlocProvider(
      create: (_) => sl<RegisterBloc>(),
      child: const Scaffold(
        backgroundColor: AppColors.backgroundColor,
        resizeToAvoidBottomInset: false,
        body: _RegisterBody(),
      ),
    );
  }
}

class _RegisterBody extends StatefulWidget {
  const _RegisterBody({Key? key}) : super(key: key);

  @override
  State<_RegisterBody> createState() => _RegisterBodyState();
}

class _RegisterBodyState extends State<_RegisterBody> {
  final _fullNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterBloc, RegisterState>(
      listener: (context, state) {
        state.whenOrNull(
          success: (res) {
            AppNotice.success(context, res.message);
            Navigator.of(context).pop(); // ✅ quay lại màn login
          },
          failure: (msg) {
            AppNotice.error(context, msg);
          },
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Image.asset(
                'assets/images/login.png',
                height: getProportionateScreenHeight(300),
                width: double.infinity,
                fit: BoxFit.fill,
              ),
              Positioned(
                bottom: getProportionateScreenHeight(20),
                left: getProportionateScreenWidth(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SMART',
                      style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        color: Colors.black,
                        fontSize: 33,
                      ),
                    ),
                    Text(
                      'HOME',
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        color: Colors.black,
                        fontSize: 64,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.all(20.0),
            child: Text(
              'Tạo tài khoản',
              style: TextStyle(fontSize: 18),
            ),
          ),

          // Full name
          Padding(
            padding: const EdgeInsets.only(left: 20.0, right: 20.0),
            child: TextField(
              controller: _fullNameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.only(left: 15.0, right: 20.0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(70.0),
                ),
                hintText: 'Tên người dùng',
                suffixIcon: const Icon(Icons.person, color: Colors.black),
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
                floatingLabelStyle: WidgetStateTextStyle.resolveWith((Set<WidgetState> states) {
                  if (states.contains(WidgetState.error)) {
                    return const TextStyle(color: Colors.red, fontWeight: FontWeight.w600);
                  }
                  if (states.contains(WidgetState.focused)) {
                    return const TextStyle(color: AppColors.mainColor, fontWeight: FontWeight.w600);
                  }
                  return const TextStyle(color: Colors.black);
                }),
              ),
            ),
          ),

          SizedBox(height: getProportionateScreenHeight(15)),

          // Email
          Padding(
            padding: const EdgeInsets.only(left: 20.0, right: 20.0),
            child: TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.only(left: 15.0, right: 20.0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(70.0),
                ),
                hintText: 'Tên đăng nhập',
                suffixIcon: const Icon(Icons.email, color: Colors.black),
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
                floatingLabelStyle: WidgetStateTextStyle.resolveWith((Set<WidgetState> states) {
                  if (states.contains(WidgetState.error)) {
                    return const TextStyle(color: Colors.red, fontWeight: FontWeight.w600);
                  }
                  if (states.contains(WidgetState.focused)) {
                    return const TextStyle(color: AppColors.mainColor, fontWeight: FontWeight.w600);
                  }
                  return const TextStyle(color: Colors.black);
                }),
              ),
            ),
          ),

          SizedBox(height: getProportionateScreenHeight(15)),

          // Password
          Padding(
            padding: const EdgeInsets.only(left: 20.0, right: 20.0),
            child: TextField(
              controller: _passCtrl,
              obscureText: true,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.only(left: 15.0, right: 20.0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(70.0),
                ),
                hintText: '******',
                suffixIcon: const Icon(Icons.lock, color: Colors.black),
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
                floatingLabelStyle: WidgetStateTextStyle.resolveWith((Set<WidgetState> states) {
                  if (states.contains(WidgetState.error)) {
                    return const TextStyle(color: Colors.red, fontWeight: FontWeight.w600);
                  }
                  if (states.contains(WidgetState.focused)) {
                    return const TextStyle(color: AppColors.mainColor, fontWeight: FontWeight.w600);
                  }
                  return const TextStyle(color: Colors.black);
                }),
              ),
            ),
          ),

          SizedBox(height: getProportionateScreenHeight(20)),

          // Button register
          Padding(
            padding: const EdgeInsets.only(left: 20.0, right: 20),
            child: GestureDetector(
              onTap: () {
                final fullName = _fullNameCtrl.text.trim();
                final email = _emailCtrl.text.trim();
                final pass = _passCtrl.text;

                context.read<RegisterBloc>().add(
                  RegisterEvent.submitted(
                    email: email,
                    password: pass,
                    fullName: fullName,
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: AppColors.mainColor,
                  borderRadius: BorderRadius.circular(70.0),
                ),
                alignment: Alignment.center,
                child: BlocBuilder<RegisterBloc, RegisterState>(
                  builder: (context, state) {
                    final isLoading = state.maybeWhen(
                      loading: () => true,
                      orElse: () => false,
                    );

                    if (isLoading) {
                      return const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      );
                    }

                    return const Text(
                      'Đăng ký',
                      style: TextStyle(color: Colors.white),
                    );
                  },
                ),
              ),
            ),
          ),

          SizedBox(height: getProportionateScreenHeight(10)),

          Center(
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: const Text('Đã có tài khoản? Đăng nhập'),
            ),
          ),
        ],
      ),
    );
  }
}

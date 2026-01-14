import 'package:domus/config/app_colors.dart';
import 'package:domus/config/app_notice.dart';
import 'package:domus/config/size_config.dart';
import 'package:domus/src/features/home_screen/home_screen.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../main.dart';
import '../../user/presentation/cubit/user_cubit.dart';
import '../bloc/login_bloc.dart';
import '../register_screen.dart';

class Body extends StatefulWidget {
	const Body({Key? key}) : super(key: key);

	@override
	State<Body> createState() => _BodyState();
}

class _BodyState extends State<Body> {
	final _emailCtrl = TextEditingController();
	final _passCtrl = TextEditingController();

	@override
	void dispose() {
		_emailCtrl.dispose();
		_passCtrl.dispose();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		return BlocListener<LoginBloc, LoginState>(
			listener: (context, state) {
				state.whenOrNull(
					success: (_) async {
						if (!context.mounted) return;
						Navigator.of(context).pushAndRemoveUntil(
							MaterialPageRoute(builder: (_) => const AppStart()),
									(route) => false,
						);
					},
					failure: (msg) {
						AppNotice.error(context, msg);
					},
				);
			},
			child: SafeArea(
				child: AnimatedPadding(
					duration: const Duration(milliseconds: 200),
					curve: Curves.easeOut,
					padding: EdgeInsets.only(
						bottom: MediaQuery.of(context).viewInsets.bottom, // ✅ chừa chỗ bàn phím
					),
					child: SingleChildScrollView(
						physics: const BouncingScrollPhysics(),
						keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
													style: Theme.of(context)
															.textTheme
															.headlineMedium!
															.copyWith(color: Colors.black, fontSize: 33),
												),
												Text(
													'HOME',
													style: Theme.of(context)
															.textTheme
															.displayLarge!
															.copyWith(color: Colors.black, fontSize: 64),
												),
											],
										),
									),
								],
							),
							// const Padding(
							// 	padding: EdgeInsets.all(20.0),
							// 	child: Text(
							// 		'Đăng nhập vào \nquản lý nhà và thiết bị của bạn',
							// 		style: TextStyle(fontSize: 18),
							// 	),
							// ),
							SizedBox(height: getProportionateScreenHeight(40)),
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

							SizedBox(height: getProportionateScreenHeight(20)),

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

							// Button
							Padding(
								padding: const EdgeInsets.only(left: 20.0, right: 20),
								child: GestureDetector(
									onTap: () {
										final email = _emailCtrl.text.trim();
										final pass = _passCtrl.text;

										context.read<LoginBloc>().add(
											LoginEvent.submitted(email: email, password: pass),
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
										child: BlocBuilder<LoginBloc, LoginState>(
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
													'Đăng nhập',
													style: TextStyle(color: Colors.white),
												);
											},
										),
									),
								),
							),

							SizedBox(height: getProportionateScreenHeight(10)),
							Center(
								child: Text.rich(
									TextSpan(
										text: 'Chưa có tài khoản? ',
										style: const TextStyle(color: Colors.black),
										children: [
											TextSpan(
												text: 'Đăng ký',
												style: const TextStyle(
													decoration: TextDecoration.underline,
													fontWeight: FontWeight.w600,
													color: AppColors.mainColor, // optional
												),
												recognizer: TapGestureRecognizer()
													..onTap = () {
														Navigator.of(context).pushNamed(RegisterScreen.routeName);
													},
											),
										],
									),
								),
							),
							const SizedBox(height: 24),

						],
					),
				),
			),
		),
		);
	}
}

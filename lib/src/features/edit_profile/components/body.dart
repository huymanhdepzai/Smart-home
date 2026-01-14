import 'package:domus/config/app_notice.dart';
import 'package:domus/config/size_config.dart';
import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/app_colors.dart';
import '../../user/presentation/cubit/user_cubit.dart';
import 'image_picker.dart';

class Body extends StatefulWidget {
  const Body({Key? key}) : super(key: key);

  @override
  State<Body> createState() => _BodyState();
}

class _BodyState extends State<Body> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();


  final _formKey = GlobalKey<FormState>();

  bool _prefilled = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();

    // Sau khi build frame đầu tiên, nếu chưa có user thì load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cubit = context.read<UserCubit>();
      final user = cubit.state.maybeWhen(
        loaded: (u) => u,
        orElse: () => null,
      );

      if (user != null) {
        _prefill(user);
      } else {
        cubit.loadMe();
      }
    });
  }

  void _prefill(dynamic user) {
    if (_prefilled) return; // không ghi đè khi user đang sửa
    nameController.text = user.fullName ?? '';
    phoneController.text = user.phone ?? '';
    _prefilled = true;
    setState(() {});
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await context.read<UserCubit>().updateMe(
        fullName: nameController.text.trim(),
        phone: phoneController.text.trim(),
      );

      if (!mounted) return;
      AppNotice.success(context, 'Cập nhật thông tin thành công');
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      AppNotice.error(context, 'Cập nhật thất bại: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserCubit, UserState>(
      listener: (context, state) {
        final user = state.maybeWhen(
          loaded: (u) => u,
          orElse: () => null,
        );
        if (user != null) _prefill(user);
      },
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: getProportionateScreenWidth(20),
            right: getProportionateScreenWidth(20),
            bottom: getProportionateScreenHeight(15),
          ),
          child: ListView(
            children: [
              SizedBox(height: getProportionateScreenHeight(12)),

              // Header căn giữa
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        child: const Icon(Icons.arrow_back_ios, size: 18),
                      ),
                    ),
                    const Text(
                      'Chỉnh sửa thông tin cá nhân',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,color: AppColors.mainColor),
                    ),
                  ],
                ),
              ),

              SizedBox(height: getProportionateScreenHeight(25)),

              Center(
                child: Container(
                  width: 350,
                  decoration: BoxDecoration(
                    color: const Color(0xFFBDBDBD).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: EdgeInsets.only(
                    left: getProportionateScreenWidth(15),
                    top: getProportionateScreenHeight(15),
                    right: getProportionateScreenWidth(15),
                    bottom: getProportionateScreenHeight(40),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Tải ảnh',
                        style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: AppColors.mainColor),
                      ),
                      SizedBox(height: getProportionateScreenHeight(15)),
                      DottedBorder(
                        borderType: BorderType.RRect,
                        radius: const Radius.circular(20),
                        dashPattern: const [7, 7],
                        color: Colors.transparent,
                        strokeWidth: 2,
                        padding: EdgeInsets.fromLTRB(
                          getProportionateScreenWidth(75),
                          getProportionateScreenHeight(25),
                          getProportionateScreenWidth(75),
                          getProportionateScreenHeight(25),
                        ),
                        child: const UploadImage(),
                      )
                    ],
                  ),
                ),
              ),

              SizedBox(height: getProportionateScreenHeight(20)),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Tên là bắt buộc';
                        return null;
                      },
                      cursorColor: Colors.black12,
                      decoration: InputDecoration(
                        hintText: 'Tên hiện thị',
                        hintStyle: const TextStyle(color: Colors.grey),
                        icon: Container(
                          height: 50,
                          width: 40,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(Icons.person, color: Colors.white),
                        ),
                        border: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.black38),
                        ),
                        enabledBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.black38),
                        ),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.black),
                        ),
                        errorBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.redAccent),
                        ),
                      ),
                    ),
                    SizedBox(height: getProportionateScreenHeight(20)),

                    TextFormField(
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      controller: phoneController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Số điện thoại là bắt buộc';
                        return null;
                      },
                      cursorColor: Colors.black12,
                      decoration: InputDecoration(
                        hintText: 'Số điện thoại',
                        hintStyle: const TextStyle(color: Colors.grey),
                        icon: Container(
                          height: 50,
                          width: 40,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(Icons.email, color: Colors.white),
                        ),
                        border: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        enabledBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.black),
                        ),
                        errorBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.redAccent),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: getProportionateScreenHeight(20)),

              // Save button
              GestureDetector(
                onTap: _saving ? null : _onSave,
                child: Container(
                  height: getProportionateScreenHeight(40),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: _saving
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Text(
                      'Lưu thay đổi',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

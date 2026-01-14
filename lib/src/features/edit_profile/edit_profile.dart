import 'package:domus/src/features/edit_profile/components/body.dart';
import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';


class EditProfile extends StatelessWidget {
  static String routeName = '/edit-profile';
  const EditProfile({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(FocusNode());
      },
      child: const Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Body(),
      ),
    );
  }
}

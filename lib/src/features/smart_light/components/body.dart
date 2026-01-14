import 'package:domus/config/app_colors.dart';
import 'package:domus/config/size_config.dart';
import 'package:domus/view/smart_light_view_model.dart';
import 'package:flutter/material.dart';

class Body extends StatelessWidget {
  final SmartLightViewModel model;
  const Body({Key? key, required this.model}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Padding(
              padding: EdgeInsets.only(
                left: getProportionateScreenWidth(0),
                top: getProportionateScreenHeight(0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      left: getProportionateScreenWidth(8),
                      top: getProportionateScreenHeight(0),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: getProportionateScreenHeight(0),
                        ),
                        InkWell(
                            onTap: () {
                              Navigator.of(context).pop();
                            },
                            child: const Icon(Icons.arrow_back_ios,color: Colors.black,)),
                        SizedBox(
                          height: getProportionateScreenHeight(40),
                        ),
                        Text(
                          'Công tắc',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        SizedBox(
                          height: getProportionateScreenHeight(4),
                        ),
                        Switch.adaptive(
                          inactiveThumbColor: const Color(0xFFE4E4E4),
                          inactiveTrackColor: Colors.white,
                          activeColor: Colors.white,
                          activeTrackColor: AppColors.mainColor,
                          value: model.isLightOff,
                          onChanged: (value) {
                            model.lightSwitch(value);
                          },
                        ),
                        SizedBox(
                          height: getProportionateScreenHeight(20),
                        ),
                        Text(
                          'Màu sắc',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        SizedBox(
                          height: getProportionateScreenHeight(7),
                        ),
                        InkWell(
                          onTap: model.showColorPanel,
                          child: Image.asset(
                            'assets/images/color_wheel.png',
                            height: getProportionateScreenHeight(22),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: getProportionateScreenHeight(40),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Image.asset(
                  'assets/images/lamp.png',
                  height: getProportionateScreenHeight(180),
                  width: getProportionateScreenWidth(140),
                  fit: BoxFit.contain,
                ),

                ///todo: Position this image in correct manner
                model.isLightOff
                    ? Image.asset(
                        model.lightImage,
                        height: getProportionateScreenHeight(190),
                        width: getProportionateScreenWidth(140),
                        fit: BoxFit.contain,
                        alignment: Alignment.topCenter,
                      )
                    : SizedBox(
                        height: getProportionateScreenHeight(190),
                        width: getProportionateScreenWidth(140),
                      ),
              ],
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: getProportionateScreenWidth(
              15,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Cường độ',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  Text(
                    '${model.lightIntensity.toInt()}%',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ],
              ),
              SliderTheme(
                data: SliderThemeData(
                    trackHeight: getProportionateScreenHeight(5),
                    thumbColor: const Color(0xFF464646),
                    activeTrackColor: const Color(0xFF464646),
                    inactiveTrackColor: Colors.white,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 8)),
                child: Slider(
                  min: 0,
                  max: 100,
                  onChanged: (val) {
                    model.changeLightIntensity(val);
                  },
                  value: model.lightIntensity,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tắt',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Text(
                    '100%',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

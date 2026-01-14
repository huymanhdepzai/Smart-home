import 'package:domus/config/size_config.dart';
import 'package:domus/view/home_screen_view_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WeatherContainer extends StatefulWidget {
  const WeatherContainer({Key? key, required this.model}) : super(key: key);
  final HomeScreenViewModel model;

  @override
  State<WeatherContainer> createState() => _WeatherContainerState();
}

class _WeatherContainerState extends State<WeatherContainer> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.model.loadWeatherIfNeeded();
    });
  }

  String _fmt(DateTime dt) => DateFormat('dd/MM/yyyy HH:mm').format(dt);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.model,
      builder: (context, _) {
        final m = widget.model;
        final w = m.weather;

        final tempText = m.weatherLoading
            ? '--°C'
            : (w != null ? '${w.tempC.round()}°C' : '--°C');

        final condText = m.weatherLoading
            ? 'Đang tải...'
            : (w != null ? w.condition : 'Không có dữ liệu');

        final dateText = (w != null) ? _fmt(w.time) : '';
        final cityText = (w != null)
            ? w.city
            : (m.weatherError != null ? 'Không lấy được vị trí' : '');

        final asset = (w != null)
            ? m.weatherAssetFromCode(w.weatherCode)
            : null;

        return Stack(
          children: [
            Container(
              height: getProportionateScreenHeight(100),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: const Color(0xFFFFFFFF),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: getProportionateScreenWidth(10),
                  vertical: getProportionateScreenHeight(6),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    SizedBox(width: getProportionateScreenWidth(90)),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(tempText, style: Theme.of(context).textTheme.displayLarge),
                        Text(
                          condText,
                          style: Theme.of(context).textTheme.bodyMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: getProportionateScreenHeight(5)),
                        Text(dateText, style: Theme.of(context).textTheme.bodySmall),
                        Text(
                          cityText,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (asset != null)
            Image.asset(
              asset,
              height: getProportionateScreenHeight(110),
              width: getProportionateScreenWidth(140),
              fit: BoxFit.contain,
            ),

            // Nút refresh
            Positioned(
              top: 6,
              right: 6,
              child: InkWell(
                onTap: m.weatherLoading ? null : () => m.refreshWeather(),
                child: Icon(
                  Icons.refresh,
                  size: 18,
                  color: m.weatherLoading ? Colors.grey : Colors.black,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

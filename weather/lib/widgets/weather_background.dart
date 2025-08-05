import 'package:flutter/material.dart';
import '../models/weather_model.dart';

class WeatherBackground extends StatelessWidget {
  final WeatherModel? weather;
  final Widget child;

  const WeatherBackground({
    Key? key,
    required this.weather,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 800),
      decoration: BoxDecoration(
        gradient: _getWeatherGradient(),
      ),
      child: child,
    );
  }

  LinearGradient _getWeatherGradient() {
    if (weather == null) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF87CEEB), Color(0xFF98D8E8)],
      );
    }

    switch (weather!.condition) {
      case WeatherCondition.sunny:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
        );
      case WeatherCondition.cloudy:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB0C4DE), Color(0xFF87CEEB)],
        );
      case WeatherCondition.rainy:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4682B4), Color(0xFF5F9EA0)],
        );
      case WeatherCondition.snowy:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF0F8FF), Color(0xFFE6E6FA)],
        );
      case WeatherCondition.stormy:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2F4F4F), Color(0xFF696969)],
        );
      case WeatherCondition.foggy:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD3D3D3), Color(0xFFC0C0C0)],
        );
    }
  }
} 
import 'package:flutter/material.dart';

class TemperatureBar extends StatelessWidget {
  final double min;
  final double max;
  final double weekMin;
  final double weekMax;
  final double? currentTemp;

  const TemperatureBar({
    Key? key,
    required this.min,
    required this.max,
    required this.weekMin,
    required this.weekMax,
    this.currentTemp,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final range = weekMax - weekMin;
    final safeRange = range == 0 ? 1.0 : range;
    
    final leftFactor = ((min - weekMin) / safeRange).clamp(0.0, 1.0);
    final widthFactor = ((max - min) / safeRange).clamp(0.0, 1.0);
    
    const double barWidth = 80.0;

    return Container(
      height: 4,
      width: barWidth,
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: barWidth * leftFactor,
            width: barWidth * widthFactor,
            top: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: const LinearGradient(
                  colors: [Color(0xFFF9D423), Color(0xFFFF4E50)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          ),
          if (currentTemp != null)
            Positioned(
              left: barWidth * ((currentTemp! - weekMin) / safeRange).clamp(0.0, 1.0) - 3,
              top: -1,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 2, spreadRadius: 1),
                  ],
                  border: Border.all(color: Colors.black12, width: 0.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

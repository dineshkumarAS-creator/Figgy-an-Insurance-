import 'package:flutter/material.dart';

class FiggyLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final Color? textColor;
  final bool isDark;

  const FiggyLogo({
    super.key,
    this.size = 32,
    this.showText = true,
    this.textColor,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color brandColor = isDark ? Colors.white : const Color(0xFFDE6E4B);
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.1) : Colors.white,
            borderRadius: BorderRadius.circular(size * 0.25),
            boxShadow: isDark ? [] : [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.location_on,
                  color: brandColor,
                  size: size * 0.8,
                ),
                Positioned(
                  top: size * 0.15,
                  child: Text(
                    'f',
                    style: TextStyle(
                      color: isDark ? (Colors.white) : Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: size * 0.4,
                      fontFamily: 'Serif', // Using serif for the 'f' look
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showText) ...[
          SizedBox(width: size * 0.25),
          Text(
            'FIGGY',
            style: TextStyle(
              color: textColor ?? brandColor,
              fontWeight: FontWeight.w900,
              fontSize: size * 0.7,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ],
    );
  }
}

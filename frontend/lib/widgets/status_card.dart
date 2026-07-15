import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StatusCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final List<Color> gradientColors;

  const StatusCard({
    Key? key,
    required this.title,
    required this.value,
    required this.icon,
    required this.gradientColors,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double cardHeight = constraints.maxHeight;
        
        // Dynamically adjust padding, font size, and icon size based on card height to prevent overflows
        final double padding = cardHeight < 120 ? 12.0 : 16.0;
        final double iconSize = cardHeight < 120 ? 18.0 : 22.0;
        final double iconContainerPadding = cardHeight < 120 ? 6.0 : 8.0;
        final double fontSizeValue = cardHeight < 120 ? 22.0 : 26.0;
        final double fontSizeTitle = cardHeight < 120 ? 11.0 : 13.0;
        final double spacing = cardHeight < 120 ? 4.0 : 8.0;

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.0),
            boxShadow: [
              BoxShadow(
                color: gradientColors.first.withOpacity(0.25),
                blurRadius: 12.0,
                offset: const Offset(0, 6),
              ),
            ],
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              // Subtle background icon
              Positioned(
                right: -15,
                bottom: -15,
                child: Icon(
                  icon,
                  size: cardHeight * 0.75,
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top Row with Icon
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.all(iconContainerPadding),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          child: Icon(
                            icon,
                            color: Colors.white,
                            size: iconSize,
                          ),
                        ),
                      ],
                    ),
                    
                    // Bottom Block with Value and Title (wrapped in Expanded/Flexible to prevent overflow)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Flexible(
                            child: Text(
                              value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.outfit(
                                fontSize: fontSizeValue,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(height: spacing),
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.outfit(
                              fontSize: fontSizeTitle,
                              color: Colors.white.withOpacity(0.9),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

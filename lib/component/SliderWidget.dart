import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';  // Added Ionicons import
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/context_extensions.dart';
import '../model/DashboardResponse.dart';
import '../utils/Extensions/Constants.dart';
import '../utils/Extensions/text_styles.dart';
import '../utils/appWidget.dart';

class SliderWidget extends StatefulWidget {
  static String tag = '/SliderWidget';
  final Function? onTap;
  final SliderResponse? data;

  SliderWidget({this.data, this.onTap});

  @override
  SliderWidgetState createState() => SliderWidgetState();
}

class SliderWidgetState extends State<SliderWidget> with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    init();
    // Add debug print to verify subtitle data
    print("SliderWidget - subtitle: ${widget.data?.subTitle}");
    print("SliderWidget - imageUrl: ${widget.data?.imageUrl}");
  }

  init() async {
    //
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    print("Building SliderWidget with subtitle: ${widget.data?.subTitle}");
    return GestureDetector(
      onTap: () {
        widget.onTap?.call();
      },
      child: Container(
        width: context.width(),
        height: context.height() * 0.55, // Make it taller, covering a significant portion of screen
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Full screen background image
            if (widget.data?.imageUrl != null && widget.data!.imageUrl!.isNotEmpty)
              Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(widget.data!.imageUrl!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

            // Dark gradient overlay for better visibility
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.1),
                    Colors.black.withOpacity(0.7),
                  ],
                  stops: [0.5, 1.0],
                ),
              ),
            ),

            // Content overlay with title, subtitle and button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 62),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title with bigger styling and icon
                  if (widget.data?.title != null)
                    Row(
                      children: [
                        // Icon(
                        //   Ionicons.leaf_outline,  // Using Ionicons outline style
                        //   color: Colors.white,
                        //   size: 28,
                        // ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.data!.title!,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontFamily: GoogleFonts.poppins().fontFamily,
                              height: 1.2,
                              shadows: [
                                Shadow(
                                  offset: Offset(0, 2),
                                  blurRadius: 4,
                                  color: Colors.black.withOpacity(0.5),
                                ),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  SizedBox(height: 16),

                  // Subtitle with icon
                  if (widget.data?.subTitle != null && widget.data!.subTitle!.isNotEmpty)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Icon(
                        //   Ionicons.information_circle_outline,  // Using Ionicons outline style
                        //   color: Colors.white.withOpacity(0.9),
                        //   size: 20,
                        // ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.data!.subTitle!,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withOpacity(0.9),
                              fontFamily: GoogleFonts.poppins().fontFamily,
                              shadows: [
                                Shadow(
                                  offset: Offset(0, 1),
                                  blurRadius: 3,
                                  color: Colors.black.withOpacity(0.5),
                                ),
                              ],
                            ),
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


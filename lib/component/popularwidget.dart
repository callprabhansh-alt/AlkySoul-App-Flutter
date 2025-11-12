import 'package:flutter/material.dart';
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/context_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/int_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/string_extensions.dart';
import 'package:mighty_meditation/utils/appWidget.dart';
import '../model/DashboardResponse.dart';
import '../screen/Auth/color_codee.dart';
import '../utils/Extensions/Commons.dart';

class ItemWidget1 extends StatefulWidget {
  static String tag = '/ItemWidget';
  final Function? onTap;
  final bool? isFavourite;
  final bool? isGrid;
  final bool? isPopular;
  final Category data;

  ItemWidget1(this.data, {this.onTap, this.isFavourite = false, this.isGrid = false, this.isPopular = false});

  @override
  EnhancedItemWidgetState createState() => EnhancedItemWidgetState();
}

class EnhancedItemWidgetState extends State<ItemWidget1> {
  bool isHovered = false;

  @override
  void initState() {
    super.initState();
    init();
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
    // Calculate responsive dimensions based on screen size
    double screenWidth = context.width();
    double itemWidth = widget.isGrid == true ? (screenWidth - 44) / 2 : screenWidth * 0.45;

    // Grid/list item - Non-favorite view
    if (widget.isFavourite == false) {
      return MouseRegion(
        onEnter: (_) => setState(() => isHovered = true),
        onExit: (_) => setState(() => isHovered = false),
        child: Container(
          width: itemWidth,
          margin: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          decoration: BoxDecoration(
            color: GopalCode.cardBackgroundColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  widget.onTap?.call();
                  setState(() {});
                },
                splashColor: GopalCode.accentColor.withOpacity(0.1),
                highlightColor: GopalCode.accentColor.withOpacity(0.05),
                child: Stack(
                  children: [
                    // Background Image - Full container coverage
                    Positioned.fill(
                      child: widget.data.image != null && widget.data.image!.isNotEmpty
                          ? cachedImage(
                        widget.data.image,
                        fit: BoxFit.cover,
                      )
                          : Container(
                        color: GopalCode.disabledColor.withOpacity(0.3),
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: GopalCode.disabledColor,
                          size: 28,
                        ),
                      ),
                    ),

                    // Dark gradient overlay for better text visibility
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.1),
                              Colors.black.withOpacity(0.6),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Content layout
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Spacer(),

                        // Bottom info area
                        Padding(
                          padding: EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Duration indicator

                              // Title
                              Text(
                                parseHtmlStringWidget(widget.data.name!.trim()),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    // Favorite item (list view)
    else {
      return Card(
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 1,
        child: InkWell(
          onTap: () {
            hideKeyboard(context);
            widget.onTap?.call();
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: EdgeInsets.all(6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Image Section
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 80,
                    height: 80,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        widget.data.image != null && widget.data.image!.isNotEmpty
                            ? cachedImage(
                          widget.data.image,
                          fit: BoxFit.cover,
                        )
                            : Container(
                          color: GopalCode.disabledColor.withOpacity(0.3),
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            color: GopalCode.disabledColor,
                            size: 24,
                          ),
                        ),

                        // Gradient overlay
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.7),
                              ],
                            ),
                          ),
                        ),

                      ],
                    ),
                  ),
                ),

                // Right Content Section
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          widget.data.name!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: GopalCode.headingTextColor,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 4),

                        // Category Row
                        Row(
                          children: [
                            Icon(
                              Icons.self_improvement_rounded,
                              size: 11,
                              color: GopalCode.iconColor,
                            ),
                            SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                widget.data.categoryName ?? 'MEDITATION',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: GopalCode.accentColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // View Button
                        Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                gradient: GopalCode.buttonGradient,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'View',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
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
}
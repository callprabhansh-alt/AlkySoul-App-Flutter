import 'package:flutter/material.dart';
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/context_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/int_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/string_extensions.dart';
import 'package:mighty_meditation/utils/appWidget.dart';
import '../model/DashboardResponse.dart';
import '../screen/Auth/color_codee.dart';
import '../utils/Extensions/Commons.dart';

class ItemWidget extends StatefulWidget {
  static String tag = '/ItemWidget';
  final Function? onTap;
  final bool? isFavourite;
  final bool? isGrid;
  final bool? isPopular;
  final Category data;

  ItemWidget(this.data, {this.onTap, this.isFavourite = false, this.isGrid = false, this.isPopular = false});

  @override
  EnhancedItemWidgetState createState() => EnhancedItemWidgetState();
}

class EnhancedItemWidgetState extends State<ItemWidget> {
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
          // IMPORTANT: No height constraint here - let content determine height
          margin: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: GopalCode.cardBackgroundColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: isHovered
                    ? GopalCode.accentColor.withOpacity(0.3)
                    : Colors.black12,
                blurRadius: isHovered ? 8 : 4,
                offset: Offset(0, isHovered ? 4 : 2),
                spreadRadius: isHovered ? 1 : 0,
              ),
            ],
            border: Border.all(
              color: isHovered
                  ? GopalCode.accentColor.withOpacity(0.5)
                  : GopalCode.cardBorderColor,
              width: 1.5,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  widget.onTap?.call();
                  setState(() {});
                },
                splashColor: GopalCode.accentColor.withOpacity(0.1),
                highlightColor: GopalCode.accentColor.withOpacity(0.05),
                child: SingleChildScrollView( // CRITICAL: Allow content to scroll if needed
                  physics: NeverScrollableScrollPhysics(), // Only make it scrollable if really needed
                  child: Column(
                    mainAxisSize: MainAxisSize.min, // Take minimum space needed
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image Section - Make this shorter with less aspect ratio
                      AspectRatio(
                        aspectRatio: 24/18, // Adjusted aspect ratio for more compact image
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            widget.data.image != null && widget.data.image!.isNotEmpty
                                ? cachedImage(
                              widget.data.image,
                              fit: BoxFit.cover,
                              width: itemWidth,
                            )
                                : Container(
                              color: GopalCode.disabledColor.withOpacity(0.3),
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                color: GopalCode.disabledColor,
                                size: 28,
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
                            // Category badge - Make this smaller
                            if (widget.data.categoryName != null)
                              Positioned(
                                top: 8,
                                left: 8,
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                  decoration: BoxDecoration(
                                    gradient: GopalCode.buttonGradient,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    widget.data.categoryName.validate(),
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      // Content Section - Very minimal padding
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title
                            Text(
                              parseHtmlStringWidget(widget.data.name!.trim()),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: GopalCode.headingTextColor,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            // Description (if available) - reduced padding
                            if (widget.data.description != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  widget.data.description!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: GopalCode.descriptionTextColor,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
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
              crossAxisAlignment: CrossAxisAlignment.start, // Align to top to prevent stretching
              children: [
                // Left Image Section - Made smaller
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
                        if (widget.data.categoryName != null)
                          Positioned(
                            top: 0,
                            left: 0,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              decoration: BoxDecoration(
                                gradient: GopalCode.buttonGradient,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  bottomRight: Radius.circular(8),
                                ),
                              ),
                              child: Text(
                                widget.data.categoryName.validate(),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                ),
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
                              Icons.category_outlined,
                              size: 11,
                              color: GopalCode.iconColor,
                            ),
                            SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                widget.data.categoryName!,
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

                        // Description
                        if (widget.data.description != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              widget.data.description!,
                              maxLines: 1, // Reduced to 1 line
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: GopalCode.descriptionTextColor,
                                fontSize: 11,
                              ),
                            ),
                          ),

                        // View Button
                        Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4),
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
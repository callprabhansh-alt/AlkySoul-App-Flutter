import 'package:mighty_meditation/network/RestApis.dart';
import 'package:mighty_meditation/screen/ViewAllScreen.dart';
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/string_extensions.dart';
import 'package:mighty_meditation/utils/appWidget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../main.dart';
import '../model/DashboardResponse.dart';
import '../screen/Auth/color_codee.dart';
import '../utils/Extensions/Colors.dart';
import '../utils/Extensions/Commons.dart';
import '../utils/Extensions/Constants.dart';
import '../utils/constant.dart';
import '../utils/colors.dart';
import '../utils/Extensions/decorations.dart';
import '../utils/Extensions/text_styles.dart';
import '../utils/Extensions/context_extensions.dart';

class CategoryScreen extends StatefulWidget {
  static String tag = '/CategoryScreen';
  final bool isCategory;

  CategoryScreen({this.isCategory = false});

  @override
  CategoryScreenState createState() => CategoryScreenState();
}

class CategoryScreenState extends State<CategoryScreen> {
  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    if (widget.isCategory == true) {
      if (mCategoryViewAllInterstitialAds == '1') loadInterstitialAds();
    }
  }

  @override
  void dispose() {
    if (widget.isCategory == true) {
      if (mCategoryViewAllInterstitialAds == '1') {
        if (mAdCategoryShowCount < int.parse(adsInterval)) {
          mAdCategoryShowCount++;
        } else {
          mAdCategoryShowCount = 0;
          showInterstitialAds();
        }
      }
    }
    super.dispose();
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    // Calculate screen width to make UI dynamic
    double screenWidth = MediaQuery.of(context).size.width;
    double itemWidth = (screenWidth - 48) / 2; // 48 = padding (16) * 3

    return Scaffold(
      body: FutureBuilder<List<Category>>(
        future: getCategories(),
        builder: (_, snap) {
          if (snap.hasData) {
            return snap.data!.isNotEmpty
                ? SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: AnimationLimiter(
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.9, // Adjusted for better item proportions
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: snap.data!.length,
                  padding: EdgeInsets.all(16),
                  itemBuilder: (context, index) {
                    Category data = snap.data![index];
                    return AnimationConfiguration.staggeredGrid(
                      duration: Duration(milliseconds: 750),
                      columnCount: 2,
                      position: index,
                      child: _buildCategoryItem(context, data, itemWidth),
                    );
                  },
                ),
              ),
            ).paddingBottom(appStore.playList.isNotEmpty && !widget.isCategory ? 100 : 0)
                : noDataWidget(context).center();
          }
          return snapWidgetHelper(snap, loadingWidget: mProgress());
        },
      ),
      bottomNavigationBar: widget.isCategory == true
          ? mCategoryViewAllBannerAds == '1'
          ? showBannerAds()
          : SizedBox()
          : SizedBox(),
    );
  }

  Widget _buildCategoryItem(BuildContext context, Category data, double itemWidth) {
    bool isHovered = false;

    return StatefulBuilder(
        builder: (context, setItemState) {
          return MouseRegion(
            onEnter: (_) => setItemState(() => isHovered = true),
            onExit: (_) => setItemState(() => isHovered = false),
            child: Container(
              width: itemWidth,
              // Increased height by adjusting the decoration container
              height: 220, // Increased height
              decoration: BoxDecoration(
                color: GopalCode.cardBackgroundColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: isHovered
                        ? GopalCode.accentColor.withOpacity(0.2)
                        : Colors.black.withOpacity(0.08),
                    blurRadius: isHovered ? 6 : 2,
                    offset: Offset(0, isHovered ? 3 : 1),
                    spreadRadius: isHovered ? 0 : 0,
                  ),
                ],
                border: Border.all(
                  color: isHovered
                      ? GopalCode.accentColor.withOpacity(0.3)
                      : GopalCode.cardBorderColor,
                  width: 1.0,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Material(
                  elevation: 0,
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      ViewAllScreen(title: data.name, categoryId: data.id.toInt(), isCategory: true).launch(context);
                    },
                    splashColor: GopalCode.accentColor.withOpacity(0.1),
                    highlightColor: GopalCode.accentColor.withOpacity(0.05),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Full-size image with BoxFit.cover
                        data.image != null && data.image!.isNotEmpty
                            ? cachedImage(
                          data.image,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        )
                            : Container(
                          color: GopalCode.disabledColor.withOpacity(0.3),
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            color: GopalCode.disabledColor,
                            size: 28,
                          ),
                        ),

                        // Gradient overlay (only at the bottom)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: 80, // Height of the gradient overlay
                          child: Container(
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
                        ),

                        // Category name positioned at the bottom
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 12,
                          child: Text(
                            parseHtmlStringWidget(data.name!.trim()),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  offset: Offset(0, 1),
                                  blurRadius: 3.0,
                                  color: Colors.black.withOpacity(0.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }
    );
  }
}
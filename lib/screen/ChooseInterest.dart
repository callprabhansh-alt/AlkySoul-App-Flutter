import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:mighty_meditation/screen/selectCategory.dart';
import 'package:mighty_meditation/utils/Extensions/Constants.dart';
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/context_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/decorations.dart';
import 'package:mighty_meditation/utils/Extensions/int_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/shared_pref.dart';
import '../main.dart';
import '../model/DashboardResponse.dart';
import '../network/RestApis.dart';
import '../try.dart';
import '../utils/Extensions/Colors.dart';
import '../utils/Extensions/Commons.dart';
import '../utils/Extensions/text_styles.dart';
import '../utils/appWidget.dart';
import '../utils/colors.dart';
import '../utils/constant.dart';
import 'Auth/color_codee.dart';
import 'DashboardScreen.dart';


// Define a constant for storing the last selected category
const String LAST_SELECTED_CATEGORY = "last_selected_category";

class ChooseInterest extends StatefulWidget {
  final bool? isSetting;

  const ChooseInterest({Key? key, this.isSetting = false}) : super(key: key); // ✅ Added key parameter

  @override
  _ChooseInterestState createState() => _ChooseInterestState();
}

class _ChooseInterestState extends State<ChooseInterest> {
  List<Category>? catResponse = [];
  List<String> selectedId = [];
  String? selectedCategoryName;
  String? selectedCategoryId;
  String? lastSelectedCategoryId;

  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    // Get last selected category from shared preferences
    lastSelectedCategoryId = getStringAsync(LAST_SELECTED_CATEGORY);

    // If coming from settings, initialize with last selected category
    if (lastSelectedCategoryId != null && lastSelectedCategoryId!.isNotEmpty) {
      selectedCategoryId = lastSelectedCategoryId;
    }

    getCategoryList();
  }

  getCategoryList() async {
    appStore.setLoading(true);
    await getCategories().then((value) {
      catResponse = value;

      // If we have a lastSelectedCategoryId, find and set the category name
      if (lastSelectedCategoryId != null && lastSelectedCategoryId!.isNotEmpty) {
        for (var category in catResponse!) {
          if (category.id.toString() == lastSelectedCategoryId) {
            selectedCategoryName = category.name;

            // Add to selectedId list for compatibility with existing code
            if (!selectedId.contains(lastSelectedCategoryId!)) {
              selectedId.add(lastSelectedCategoryId!);
            }
            setValue(chooseTopicList, selectedId);
            break;
          }
        }
      }

      appStore.setLoading(false);
      setState(() {});
    }).catchError((e) {
      appStore.setLoading(false);
      setState(() {});
    });
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    // Calculate screen width to make UI dynamic
    double screenWidth = MediaQuery.of(context).size.width;
    double itemWidth = (screenWidth - 44) / 2; // 44 = padding (16*2) + spacing (12)

    return Scaffold(
      backgroundColor: GopalCode.backgroundColor,
      appBar: widget.isSetting == true
          ? AppBar(
        backgroundColor: GopalCode.accentColor,
        iconTheme: IconThemeData(color: Colors.white),
        title: Text("", style: TextStyle(color: Colors.white)),
        elevation: 4,
      )
          : PreferredSize(child: SizedBox(), preferredSize: Size.fromHeight(0.0)),
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Visibility(
            visible: catResponse != null && catResponse!.isNotEmpty,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                SingleChildScrollView(
                  padding: EdgeInsets.only(
                      top: catResponse != null && catResponse!.isNotEmpty ? 16 : context.statusBarHeight + 50,
                      bottom: 132,
                      right: 16,
                      left: 16
                  ),
                  child: Column(
                    children: [
                      Text(
                          languages.chooseInterestMsg,
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: GopalCode.headingTextColor
                          )
                      ),
                      4.height,
                      Text(
                          "Select a category that interests you",
                          style: TextStyle(
                              fontSize: 14,
                              color: GopalCode.descriptionTextColor
                          )
                      ),
                      30.height,
                      AnimationLimiter(
                        child: GridView.builder(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: itemWidth / 150, // Width to height ratio
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: catResponse!.length,
                          itemBuilder: (context, i) {
                            bool isCurrentlySelected = selectedCategoryId == catResponse![i].id.toString();
                            bool isLastSelected = lastSelectedCategoryId == catResponse![i].id.toString() && !isCurrentlySelected;

                            return AnimationConfiguration.staggeredGrid(
                              position: i,
                              columnCount: 2,
                              duration: Duration(milliseconds: 600),
                              child: FlipAnimation(
                                duration: Duration(milliseconds: 600),
                                flipAxis: FlipAxis.y,
                                child: GestureDetector(
                                  onTap: () {
                                    // Clear previous selection
                                    selectedId.clear();

                                    // Store the selected category name and id
                                    selectedCategoryName = catResponse![i].name.toString();
                                    selectedCategoryId = catResponse![i].id.toString();

                                    // Add to selectedId list for compatibility with existing code
                                    selectedId.add(selectedCategoryId!);
                                    setValue(chooseTopicList, selectedId);

                                    setState(() {});
                                  },
                                  child: Stack(
                                    alignment: Alignment.bottomLeft,
                                    children: [
                                      // Base image
                                      catResponse![i].image != null && catResponse![i].image!.isNotEmpty
                                          ? cachedImage(catResponse![i].image.toString(), height: 150, width: itemWidth, fit: BoxFit.fill).cornerRadiusWithClipRRect(defaultRadius)
                                          : SizedBox(),

                                      // First overlay - dark tint
                                      Container(
                                        width: itemWidth,
                                        height: 150,
                                        decoration: BoxDecoration(
                                          borderRadius: radius(defaultRadius),
                                          gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Colors.black12,
                                                Colors.black12,
                                                Colors.black12,
                                              ]
                                          ),
                                          border: Border.all(
                                              width: 2,
                                              color: isCurrentlySelected ? GopalCode.buttonGradientStart :
                                              isLastSelected ? GopalCode.successColor :
                                              Colors.transparent
                                          ),
                                        ),
                                      ),

                                      // Second gradient overlay - gradient to color at bottom
                                      Container(
                                        width: itemWidth,
                                        height: 150,
                                        decoration: BoxDecoration(
                                          borderRadius: radius(defaultRadius),
                                          gradient: GopalCode.categoryOverlayGradient,
                                        ),
                                      ),

                                      // Text at bottom
                                      Text(
                                          parseHtmlStringWidget(catResponse![i].name.toString().trim()),
                                          maxLines: 2,
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white
                                          )
                                      ).paddingAll(8),

                                      // Selection indicator
                                      isCurrentlySelected
                                          ? Positioned(
                                          top: 4,
                                          right: 4,
                                          child: Icon(Icons.check_circle, color: GopalCode.buttonGradientStart)
                                      )
                                          : SizedBox()
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  width: double.infinity,
                  margin: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      gradient: GopalCode.buttonGradient,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                            color: GopalCode.buttonGradientStart.withOpacity(0.3),
                            blurRadius: 10,
                            offset: Offset(0, 4)
                        )
                      ]
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        if (selectedCategoryId != null) {
                          setValue(IS_FIRST_TIME, false);

                          // Save the selected category as the last selected one
                          setValue(LAST_SELECTED_CATEGORY, selectedCategoryId);

                          // Remove isNewTask: true to maintain navigation stack
                          ParamjalAudioAppWithClosed(
                            selectedCategoryId: selectedCategoryId,
                            selectedCategoryName: selectedCategoryName,
                          ).launch(context, pageRouteAnimation: PageRouteAnimation.Slide);
                        } else {
                          toast("Please select a category");
                        }
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          languages.lblConfirm,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ).paddingTop(widget.isSetting == true ? 0 : context.statusBarHeight + 16),
          mProgress().visible(appStore.isLoading)
        ],
      ),
    );
  }
}
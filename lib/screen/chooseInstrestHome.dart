import 'package:http/http.dart' as http;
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
import '../utils/Extensions/Colors.dart';
import '../utils/Extensions/Commons.dart';
import '../utils/Extensions/text_styles.dart';
import '../utils/appWidget.dart';
import '../utils/colors.dart';
import '../utils/constant.dart';
import 'Auth/color_codee.dart';
import 'DashboardScreen.dart';
import 'dart:async';
import 'dart:convert';
// Define a constant for storing the last selected category
const String LAST_SELECTED_CATEGORY = "last_selected_category";

class ChooseInterestHome extends StatefulWidget {
  final bool? isSetting;

  const ChooseInterestHome({this.isSetting = false}) : super();

  @override
  _ChooseInterestState createState() => _ChooseInterestState();
}

class _ChooseInterestState extends State<ChooseInterestHome> {
  List<Category>? catResponse = [];
  List<String> selectedId = [];
  String? selectedCategoryName;
  String? selectedCategoryId;
  String? lastSelectedCategoryId;

  // Static variable to cache categories data across widget instances
  static List<Category>? _cachedCategories;
  static bool _isDataLoaded = false;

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


    // Check if data is already cached
    if (_isDataLoaded && _cachedCategories != null && _cachedCategories!.isNotEmpty) {
      // Use cached data
      catResponse = _cachedCategories;
      _initializeSelectedCategory();
      setState(() {});
    } else {
      // Fetch data from API
      getCategoryList();
    }
  }


  getCategoryList() async {
    appStore.setLoading(true);
    await getCategories().then((value) {
      catResponse = value;

      // Cache the data
      _cachedCategories = value;
      _isDataLoaded = true;

      _initializeSelectedCategory();

      appStore.setLoading(false);
      setState(() {});
    }).catchError((e) {
      appStore.setLoading(false);
      setState(() {});
    });
  }

  void _initializeSelectedCategory() {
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
  }

  void _onViewDetails(Category category) {
    // Clear previous selection
    selectedId.clear();

    // Store the selected category name and id
    selectedCategoryName = category.name.toString();
    selectedCategoryId = category.id.toString();

    // Add to selectedId list for compatibility with existing code
    selectedId.add(selectedCategoryId!);
    setValue(chooseTopicList, selectedId);

    // Save the selected category as the last selected one
    setValue(LAST_SELECTED_CATEGORY, selectedCategoryId);
    setValue(IS_FIRST_TIME, false);

    // Navigate to the same destination as the previous "Next" button
    ParamjalAudioApp(
      selectedCategoryId: selectedCategoryId,
      selectedCategoryName: selectedCategoryName,
    ).launch(context, pageRouteAnimation: PageRouteAnimation.Slide);
  }

  // Method to force refresh data (call this if you need to refresh from API)
  void forceRefresh() {
    _isDataLoaded = false;
    _cachedCategories = null;
    getCategoryList();
  }

  // Static method to clear cache when app is closed/restarted
  static void clearCache() {
    _isDataLoaded = false;
    _cachedCategories = null;
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: widget.isSetting == true
          ? AppBar(
        backgroundColor: GopalCode.accentColor,
        iconTheme: IconThemeData(color: Colors.white),
        title: Text("", style: TextStyle(color: Colors.white)),
        elevation: 4,
        // Add refresh button in settings mode
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: forceRefresh,
            tooltip: 'Refresh Categories',
          ),
        ],
      )
          : PreferredSize(child: SizedBox(), preferredSize: Size.fromHeight(0.0)),
      body: Stack(
        children: [
          Visibility(
            visible: catResponse != null && catResponse!.isNotEmpty,
            child: Column(
              children: [
                // Course cards list
                //SizedBox(height: 30,),
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 36),
                    itemCount: catResponse!.length,
                    itemBuilder: (context, index) {
                      Category category = catResponse![index];

                      return AnimationConfiguration.staggeredList(
                        position: index,
                        duration: Duration(milliseconds: 600),
                        child: SlideAnimation(
                          verticalOffset: 50.0,
                          child: FadeInAnimation(
                            child: Container(
                              margin: EdgeInsets.only(bottom: 16),
                              height: 200,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Stack(
                                children: [
                                  // Background image
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: category.image != null && category.image!.isNotEmpty
                                        ? cachedImage(
                                      category.image.toString(),
                                      height: 200,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    )
                                        : Container(
                                      height: 200,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            GopalCode.accentColor.withOpacity(0.8),
                                            GopalCode.buttonGradientStart.withOpacity(0.8),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Dark overlay
                                  Container(
                                    height: 200,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.black.withOpacity(0.3),
                                          Colors.black.withOpacity(0.7),
                                        ],
                                      ),
                                    ),
                                  ),

                                  // Content
                                  Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Spacer(),

                                        // Category title
                                        Text(
                                          parseHtmlStringWidget(category.name.toString().trim()),
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),

                                        8.height,



                                        // View details button
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.2),
                                              borderRadius: BorderRadius.circular(20),
                                              border: Border.all(
                                                color: Colors.white.withOpacity(0.3),
                                                width: 1,
                                              ),
                                            ),
                                            child: Material(
                                              color: Colors.transparent,
                                              child: InkWell(
                                                borderRadius: BorderRadius.circular(20),
                                                onTap: () => _onViewDetails(category),
                                                child: Padding(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                    vertical: 8,
                                                  ),
                                                  child: Text(
                                                    "View details",
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                              ),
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
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Loading indicator
          mProgress().visible(appStore.isLoading),
        ],
      ),
    );
  }
}
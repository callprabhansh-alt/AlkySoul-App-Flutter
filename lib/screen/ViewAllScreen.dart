import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:mighty_meditation/component/AudioComponent.dart';
import 'package:mighty_meditation/component/ItemWidget.dart';
import 'package:mighty_meditation/network/RestApis.dart';
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import 'package:mighty_meditation/utils/appWidget.dart';
import 'package:mighty_meditation/utils/constant.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';

import '../component/BottomPanel.dart';
import '../main.dart';
import '../model/DashboardResponse.dart';
import '../model/LayoutTypesSelection.dart';
import '../utils/Extensions/Commons.dart';
import '../utils/Extensions/decorations.dart';
import '../utils/Extensions/shared_pref.dart';
import 'AudioDetailScreen.dart';
import 'Auth/color_codee.dart';
import 'PlayerScreen.dart';
import 'bluethooth/bluethooth_model.dart'; // Import Bluetooth model

class ViewAllScreen extends StatefulWidget {
  static String tag = '/ViewAllScreen';
  final int? categoryId;
  final bool? isFeatured;
  final bool? isPopular;
  final bool? isSuggested;
  final bool? isLatest;
  final String? title;
  final bool? isCategory;

  ViewAllScreen({this.categoryId, this.title, this.isFeatured = false, this.isLatest = false, this.isCategory = false, this.isPopular = false, this.isSuggested = false});

  @override
  ViewAllScreenState createState() => ViewAllScreenState();
}

class ViewAllScreenState extends State<ViewAllScreen> {
  ScrollController scrollController = ScrollController();
  PanelController? panelController;

  // Bluetooth headphone check - initialized only once
  final BluetoothHeadphoneCheck _headphoneChecker = BluetoothHeadphoneCheck();
  bool _isHeadphoneConnected = false;
  StreamSubscription? _headphoneSubscription;
  bool _bluetoothInitialized = false;

  List<Category> mMeditationList = [];
  List<String> mCategoryId = [];
  List<LayoutTypesSelection> select = [];

  int crossAxisCount = 2;
  int? crossValue = 1;
  int currentPage = 1;

  bool isLastPage = false;
  bool isPanelOpen = false;

  @override
  void initState() {
    super.initState();
    init();
    crossValue = crossAxisCount;
    panelController = PanelController();
    appStore.setLoading(true);

    // Initialize Bluetooth check only once
    _lazyInitializeHeadphoneCheck();
  }

  // Lazy initialization of Bluetooth - only check when needed
  Future<void> _lazyInitializeHeadphoneCheck() async {
    if (!_bluetoothInitialized) {
      _bluetoothInitialized = true;
      await _headphoneChecker.initialize();

      if (mounted) {
        setState(() {
          _isHeadphoneConnected = _headphoneChecker.isZebronicsConnected;
        });
      }

      // Subscribe to connection changes only once
      _headphoneSubscription = _headphoneChecker.zebronicStatusStream.listen((isConnected) {
        if (mounted) {
          setState(() {
            _isHeadphoneConnected = isConnected;
          });

          // If headphones are disconnected while panel is open, close it
          if (!isConnected && panelController != null && panelController!.isAttached && panelController!.isPanelOpen) {
            panelController!.close();

            // Stop audio playback if headphones disconnected
            if (appStore.playListForNavigation.isNotEmpty) {
              // Implement audio stop functionality here
              // For example: audioHandler.stop();
              toast('Headphones disconnected. Audio playback stopped.');
            }
          }
        }
      });
    }
  }

  // Check headphone connection only when needed to play audio
  Future<bool> _ensureHeadphoneConnected() async {
    // Make sure Bluetooth is initialized before checking
    if (!_bluetoothInitialized) {
      await _lazyInitializeHeadphoneCheck();
    }

    if (!_isHeadphoneConnected) {
      toast('AlkySoul Headphones Required');
    }

    return _isHeadphoneConnected;
  }

  init() async {
    log(getIntAsync(CROSS_AXIS_COUNT));
    var crossAxisCount1 = getIntAsync(CROSS_AXIS_COUNT, defaultValue: 0);
    setState(() {
      // Always set crossAxisCount to 1 (horizontal layout) for popular courses
      crossAxisCount = widget.isPopular == true ? 1 : crossAxisCount1;
    });
    select.clear();

    select.add(LayoutTypesSelection(image: Icon(Icons.list_rounded), isSelected: widget.isPopular == true || crossAxisCount == 1));
    select.add(LayoutTypesSelection(image: Icon(Ionicons.ios_grid_outline, size: 16), isSelected: widget.isPopular != true && crossAxisCount == 2));
    setState(() {});

    getAPI();
    scrollController.addListener(() {
      scrollHandler();
    });

    if (widget.isCategory == true) {
      if (mCategoryViewAllInterstitialAds == '1') loadInterstitialAds();
    } else {
      if (mViewAllInterstitialAds == '1') loadInterstitialAds();
    }
  }

  scrollHandler() {
    if (scrollController.position.pixels == scrollController.position.maxScrollExtent && !appStore.isLoading) {
      currentPage++;
      init();
    }
  }

  loadData(List<Category> value) {
    if (!mounted) return;
    setState(() {
      appStore.setLoading(false);
      isLastPage = false;
      if (currentPage == 1) {
        mMeditationList.clear();
      }
      mMeditationList.addAll(value);
    });
  }

  catchData() {
    if (!mounted) return;
    isLastPage = true;
    appStore.setLoading(false);
  }

  @override
  void dispose() {
    _headphoneSubscription?.cancel();

    if (widget.isCategory == true) {
      if (mCategoryViewAllInterstitialAds == '1') {
        if (mAdCategoryShowCount < int.parse(adsInterval)) {
          mAdCategoryShowCount++;
        } else {
          mAdCategoryShowCount = 0;
          showInterstitialAds();
        }
      }
    } else {
      if (mViewAllInterstitialAds == '1') {
        if (mAdShowCount < int.parse(adsInterval)) {
          mAdShowCount++;
        } else {
          mAdShowCount = 0;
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

  getAPI() {
    if (widget.isFeatured == true) {
      return getMeditationData(isFeature: true, page: currentPage).then((value) {
        loadData(value);
      }).catchError((e) {
        catchData();
        toast(e.toString());
      });
    } else if (widget.isPopular == true) {
      return getMeditationData(isPopular: true, page: currentPage).then((value) {
        loadData(value);
      }).catchError((e) {
        catchData();
        toast(e.toString());
      });
    } else if (widget.isSuggested == true) {
      List<String>? mIdList = getStringListAsync(chooseTopicList);
      mIdList!.forEach((element) {
        mCategoryId.add(element);
      });
      return getMeditationData(list: mCategoryId, page: currentPage).then((value) {
        loadData(value);
      }).catchError((e) {
        catchData();
        toast(e.toString());
      });
    } else if (widget.isCategory == true) {
      return getMeditationData(isCategory: true, categoryId: widget.categoryId, page: currentPage).then((value) {
        loadData(value);
      }).catchError((e) {
        catchData();
        toast(e.toString());
      });
    }
    if (widget.isLatest == true) {
      return getMeditationData(isLatest: true, page: currentPage).then((value) {
        loadData(value);
      }).catchError((e) {
        catchData();
        toast(e.toString());
      });
    } else {
      return getMeditationData(isFeature: true, page: currentPage).then((value) {
        loadData(value);
      }).catchError((e) {
        catchData();
        toast(e.toString());
      });
    }
  }

  // Helper method to handle audio play attempts
  Future<void> _handleAudioPlayAttempt(Category data) async {
    // Check headphone connection before playing audio
    if (await _ensureHeadphoneConnected()) {
      // Only if headphones are connected, proceed with audio
      appStore.clearPlayListForNavigation();
      appStore.addPlayListForNavigationItems(mMeditationList);
      AudioDetailScreen(data: data).launch(context);
    }
    // Otherwise do nothing - no audio will play
  }

  Widget mGridBody() {
    return Stack(
      children: [
        SingleChildScrollView(
          controller: scrollController,
          padding: EdgeInsets.only(top: 16, bottom: appStore.playListForNavigation.isNotEmpty ? 240 : 16),
          child: Wrap(
            alignment: WrapAlignment.start,
            children: List.generate(
              mMeditationList.length,
                  (index) {
                Category data = mMeditationList[index];
                return AnimationConfiguration.staggeredGrid(
                  duration: Duration(milliseconds: 750),
                  columnCount: 1,
                  position: index,
                  child: ItemWidget(data, isGrid: true, onTap: () async {
                    _handleAudioPlayAttempt(data);
                  }).paddingOnly(top: 16, left: 16),
                );
              },
            ),
          ),
        ),
        if (!appStore.isLoading && mMeditationList.isEmpty) noDataWidget(context).center(),
        mProgress().center().visible(appStore.isLoading),
      ],
    );
  }

  Widget mListBody() {
    return Stack(
      children: [
        SingleChildScrollView(
          controller: scrollController,
          padding: EdgeInsets.only(top: 16, bottom: appStore.playListForNavigation.isNotEmpty ? 220 : 16),
          child: Wrap(
            alignment: WrapAlignment.start,
            children: List.generate(
              mMeditationList.length,
                  (index) {
                Category data = mMeditationList[index];
                return AnimationConfiguration.staggeredGrid(
                  duration: Duration(milliseconds: 750),
                  columnCount: 1,
                  position: index,
                  child: ItemWidget(data, isFavourite: true, onTap: () async {
                    _handleAudioPlayAttempt(data);
                  }),
                );
              },
            ),
          ),
        ),
        if (!appStore.isLoading && mMeditationList.isEmpty) noDataWidget(context).center(),
        mProgress().center().visible(appStore.isLoading),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Observer(builder: (context) {
      return Scaffold(
        appBar: isPanelOpen
            ? null
            : AppBar(
          title: Text(
            widget.title!,
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: GopalCode.accentColor, // Custom color for AppBar
          elevation: 4.0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          actions: [
            // Hide layout selection buttons for popular courses
            if (widget.isPopular != true)
              Container(
                child: ListView.builder(
                  itemCount: select.length,
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (BuildContext context, int index) {
                    return Container(
                      child: IconButton(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        icon: select[index].image!,
                        iconSize: 24,
                        color: select[index].isSelected! ? Colors.white : Colors.white70,
                        onPressed: () async {
                          init();
                          select[index].isSelected = !select[index].isSelected!;
                          setState(() {});
                          if (index == 0)
                            crossValue = 1;
                          else
                            crossValue = 2;
                          setValue(CROSS_AXIS_COUNT, crossValue);
                          crossAxisCount = crossValue!;
                          setState(() {});
                        },
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
        body: Column(
          children: [
            // Expanded(
            //   child: appStore.playListForNavigation.isNotEmpty && (_bluetoothInitialized && _isHeadphoneConnected)
            //       ? SlidingUpPanel(
            //       borderRadius: radius(),
            //       panel: PlayingScreen(
            //           data: appStore.playListForNavigation[index],
            //           isFromSlidingPanel: true,
            //           onCall: () {
            //             if (mounted && panelController!.isAttached) {
            //               WidgetsBinding.instance.addPostFrameCallback((_) {
            //                 panelController?.close();
            //               });
            //             }
            //             panelController!.close();
            //           }),
            //       minHeight: 60,
            //       controller: panelController,
            //       maxHeight: MediaQuery.of(context).size.height,
            //       backdropEnabled: true,
            //       backdropOpacity: 0.5,
            //       parallaxEnabled: true,
            //       collapsed: GestureDetector(
            //           child: BottomPanel(data: appStore.playListForNavigation[index]),
            //           onTap: () async {
            //             // Double-check headphone connection even when attempting to open panel
            //             if (await _ensureHeadphoneConnected()) {
            //               panelController?.open();
            //             }
            //           }),
            //       onPanelSlide: (double position) {
            //         setState(() {
            //           isPanelOpen = position > 0.2;
            //         });
            //       },
            //       body: (widget.isPopular == true || crossAxisCount == 1) ? mListBody() : mGridBody())
            //       : (widget.isPopular == true || crossAxisCount == 1)
            //       ? mListBody()
            //       : mGridBody(),
            // ),
          ],
        ),
        bottomNavigationBar: widget.isCategory == true
            ? mCategoryViewAllBannerAds == '1'
            ? showBannerAds()
            : SizedBox()
            : mViewAllInterstitialAds == '1'
            ? showBannerAds()
            : SizedBox(),
      );
    });
  }
}
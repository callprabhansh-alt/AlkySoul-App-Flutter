import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/int_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/string_extensions.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';

import '../main.dart';
import '../model/DashboardResponse.dart';
import '../network/RestApis.dart';
import '../utils/Extensions/Commons.dart';
import '../utils/Extensions/Constants.dart';
import '../utils/Extensions/decorations.dart';
import '../utils/Extensions/shared_pref.dart';
import '../utils/Extensions/text_styles.dart';
import '../utils/appWidget.dart';
import '../utils/colors.dart';
import '../utils/constant.dart';
import '../utils/images.dart';
import '../utils/loderr.dart';
import 'AudioComponent.dart';

class BottomPanel extends StatefulWidget {
  Category data;
  final bool isFromSlidingPanel;

  BottomPanel({required this.data, this.isFromSlidingPanel = false});

  @override
  State<BottomPanel> createState() => _BottomPanelState();
}

class _BottomPanelState extends State<BottomPanel> {
  bool isPlaying = true;
  bool isPlayingSeries = false;
  int currentIndex = -1;
  Category? mMata;
  Category playerData = Category();
  ScrollController scrollController = ScrollController();
  PanelController? panelController;
  int currentPage = 1;
  bool isLastPage = false;
  List<Category> seriesDataList = [];
  String? name;
  String? img;
  String? type;
  String? url;
  String? dec;

  // Add stream subscriptions for just_audio
  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<ProcessingState>? _processingStateSubscription;

  @override
  void initState() {
    super.initState();

    // Setup audio player listeners
    _setupAudioListeners();

    playerData = widget.data;
    init();
  }

  void _setupAudioListeners() {
    // Listen to player state changes
    _playerStateSubscription = audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          isPlaying = state.playing;
        });
        appStore.setPlay(state.playing);
      }
    });

    // Listen to processing state for completion
    _processingStateSubscription = audioPlayer.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        if (mounted) {
          setState(() {});
        }
      }
    });
  }

  Future<void> init() async {
    for (int i = 0; i < appStore.playListForNavigation.length; i++) {
      if (appStore.playListForNavigation[i].id == playerData.id) {
        playerData = appStore.playListForNavigation[i];
        currentIndex = i;
        index = i;
        break;
      }
    }
    name = playerData.name;
    img = playerData.image;
    type = playerData.type;
    mMata = playerData;
    dec = playerData.description;

    if (type != SOURCE_TYPE_SERIES) {
      await getAudio();
    } else {
      await getSeriesData();
    }
  }

  Future<void> getSeriesData() async {
    appStore.setLoading(true);
    try {
      final res = await getChapter(id: playerData.id?.toInt(), page: currentPage);
      if (!mounted) return;
      appStore.setLoading(false);
      isLastPage = false;
      if (currentPage == 1) {
        seriesDataList.clear();
      }
      seriesDataList.addAll(res);
      removeKey(TEST);
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      isLastPage = true;
      toast(e.toString());
      appStore.setLoading(false);
    }
    setState(() {});
  }

  void handleMusicStop() {
    appStore.clearPlayList();
    if (appStore.playListForNavigation.isNotEmpty) {
      appStore.addPlayListItem(appStore.playListForNavigation.first);
    }
    setState(() {
      isPlaying = false;
    });
  }

  Future<void> getAudio() async {
    final isCurrentlyPlaying = audioPlayer.playing;

    if (isCurrentlyPlaying) {
      if (getStringAsync(TEST) == playerData.id) {
        setState(() {});
      } else {
        appStore.clearPlayList();
        appStore.addPlayListItem(playerData);
        await mMusic(ind: index, start: !widget.isFromSlidingPanel, context: context, choiceIndex: 1);
      }
    } else {
      appStore.clearPlayList();
      appStore.addPlayListItem(playerData);
      await mMusic(ind: index, start: !widget.isFromSlidingPanel, context: context, choiceIndex: 1);
    }
    appStore.setPlay(audioPlayer.playing);
    setValue(TEST, playerData.id);
    setState(() {});
  }

  @override
  void dispose() {
    _playerStateSubscription?.cancel();
    _processingStateSubscription?.cancel();

    if (audioPlayer.playing) {
      handleMusicStop();
    }

    if (mDetailInterstitialAds == '1') {
      if (mAdDetailShowCount < int.parse(adsInterval)) {
        mAdDetailShowCount++;
      } else {
        mAdDetailShowCount = 0;
        showInterstitialAds();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Observer(builder: (context) {
      return appStore.playListForNavigation.isNotEmpty ? mBottom() : Container();
    });
  }

  mBottom() {
    bool showLikeButton = appStore.isFavSeries;

    return Container(
      decoration: boxDecorationWithRoundedCornersWidget(
          borderRadius: radius(0),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: [0.2, 0.5, 0.9],
            colors: [
              primaryColor,
              primaryColor.withOpacity(0.8),
              accentColor,
            ],
          )),
      height: 60,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Row(
            children: <Widget>[
              8.width,
              cachedImage(playerData.image.validate(), height: 50, width: 50, fit: BoxFit.fill)
                  .cornerRadiusWithClipRRect(defaultRadius),
              8.width,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(playerData.name.validate(),
                      overflow: TextOverflow.ellipsis,
                      style: primaryTextStyle(color: Colors.white)),
                  Text(playerData.categoryName.validate(),
                      style: secondaryTextStyle(size: 12, color: Colors.white),
                      overflow: TextOverflow.ellipsis),
                ],
              ).flexible(),
            ],
          ).expand(),
          Row(
            children: [
              StopDialog(),
              if (!showLikeButton)
                Observer(builder: (context) {
                  return IconButton(
                      onPressed: () {
                        wishListStore.addToWishList(appStore.playList[0]);
                        setState(() {});
                      },
                      iconSize: 28,
                      icon: Icon(
                        wishListStore.isItemInWishlist(int.parse(playerData.id.toString())) == false
                            ? MaterialIcons.favorite_border
                            : MaterialIcons.favorite,
                        color: Colors.white,
                      ));
                }),

              // Replace PlayerBuilder with StreamBuilder
              StreamBuilder<PlayerState>(
                stream: audioPlayer.playerStateStream,
                builder: (context, snapshot) {
                  final playerState = snapshot.data;
                  final isPlaying = playerState?.playing ?? false;
                  final processingState = playerState?.processingState ?? ProcessingState.idle;
                  final isBuffering = processingState == ProcessingState.buffering ||
                      processingState == ProcessingState.loading;

                  return Align(
                    alignment: Alignment.center,
                    child: isBuffering
                        ? Container(
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: [primaryColor, accentColor])
                      ),
                      child: GopalLoader.newtonLoader().paddingAll(6),
                    )
                        : IconButton(
                      onPressed: () async {
                        if (isPlaying) {
                          await audioPlayer.pause();
                        } else {
                          await audioPlayer.play();
                        }
                      },
                      iconSize: 35,
                      icon: Icon(
                        isPlaying ? Icons.pause : Icons.play_arrow_rounded,
                        color: Colors.white,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
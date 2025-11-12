import 'package:just_audio/just_audio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:mighty_meditation/model/DashboardResponse.dart';
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/context_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/int_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/string_extensions.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import '../main.dart';
import '../component/AudioComponent.dart';
import '../utils/Extensions/Commons.dart';
import '../utils/Extensions/Constants.dart';
import '../utils/Extensions/PositionSeekWidget.dart';
import '../utils/Extensions/decorations.dart';
import '../utils/Extensions/text_styles.dart';
import '../utils/appWidget.dart';
import '../utils/colors.dart';
import '../utils/constant.dart';
import '../utils/loderr.dart';
import '../utils/readmore.dart';
import 'dart:async';

class NotificationScreen extends StatefulWidget {
  final OSNotification? data;

  NotificationScreen({this.data});

  @override
  _NotificationScreenState createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> with WidgetsBindingObserver {
  ScrollController scrollController = ScrollController();
  String? name;
  String? img;
  String? type;
  String? url;
  String? dec;
  bool isPlayingSeries = false;
  bool isPlaying = false;

  // Just audio variables
  late AudioPlayer _notificationAudioPlayer;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<Duration>? _positionSubscription;

  @override
  void initState() {
    super.initState();
    _notificationAudioPlayer = AudioPlayer();
    _setupAudioListeners();
    init();

    if (mDetailInterstitialAds == '1') loadInterstitialAds();
  }

  void _setupAudioListeners() {
    _playerStateSubscription = _notificationAudioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          isPlaying = state.playing;
        });
      }
    });

    _durationSubscription = _notificationAudioPlayer.durationStream.listen((duration) {
      if (mounted && duration != null) {
        setState(() {
          _duration = duration;
        });
      }
    });

    _positionSubscription = _notificationAudioPlayer.positionStream.listen((position) {
      if (mounted) {
        setState(() {
          _position = position;
        });
      }
    });
  }

  Future<void> init() async {
    print("================> title ---------------- ${widget.data!.title}");
    print("================> body ----------------- ${widget.data!.body}");
    name = widget.data!.title;
    img = widget.data!.bigPicture;
    dec = widget.data!.body!;

    // Check if notification has external URL, don't play audio for external links
    if (widget.data!.launchUrl != null &&
        widget.data!.launchUrl!.isNotEmpty &&
        isExternalUrl(widget.data!.launchUrl!)) {
      print("External URL detected, skipping audio");
    } else {
      getAudio();
    }
  }

  getAudio() async {
    try {
      if (_notificationAudioPlayer.playing) {
        await _notificationAudioPlayer.stop();
      }

      await nMusic(
          ind: index,
          start: true,
          context: context,
          choiceIndex: 1,
          url: widget.data!.launchUrl,
          player: _notificationAudioPlayer
      );

      appStore.setPlay(_notificationAudioPlayer.playing);
      setState(() {});
    } catch (e) {
      print("Error playing audio: $e");
    }
  }

  @override
  void dispose() {
    _playerStateSubscription?.cancel();
    _durationSubscription?.cancel();
    _positionSubscription?.cancel();
    _notificationAudioPlayer.dispose();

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
    return Scaffold(
        appBar: appBarWidget("", color: primaryColor, showBack: true, textColor: Colors.white, actions: [
          IconButton(
            onPressed: () {
              PackageInfo.fromPlatform().then((value) {
                Share.share('${languages.lblShare}\n${widget.data!.launchUrl!}');
              });
            },
            icon: Icon(Ionicons.share_social),
          ),
        ]),
        body: ListView(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                cachedImage(img.toString(), fit: BoxFit.fill, width: context.width(), height: context.height() * 0.38)
                    .cornerRadiusWithClipRRect(defaultRadius)
                    .paddingOnly(left: 20, right: 20, top: 20, bottom: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    2.height,
                    Text(parseHtmlStringWidget(name.validate()), textAlign: TextAlign.start, style: boldTextStyle(size: 22)),
                    4.height,
                    ReadMoreText(
                      dec.toString(),
                      trimLines: 3,
                      colorClickableText: primaryColor,
                      trimMode: TrimMode.Line,
                      trimCollapsedText: 'Show more',
                      trimExpandedText: 'Show less',
                      style: secondaryTextStyle(),
                    ),
                  ],
                ).paddingSymmetric(horizontal: 20),
                10.height,

                // Replace builderRealtimePlayingInfos with StreamBuilder
                StreamBuilder<Duration>(
                  stream: _notificationAudioPlayer.positionStream,
                  builder: (context, snapshot) {
                    final position = snapshot.data ?? Duration.zero;

                    if (_duration.inMilliseconds == 0) {
                      return SizedBox();
                    }

                    return PositionSeekWidget(
                        currentPosition: position,
                        duration: _duration,
                        seekTo: (to) {
                          if (isPlaying) {
                            _notificationAudioPlayer.seek(to);
                          }
                        }
                    );
                  },
                ).paddingBottom(16),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () {
                        final newPosition = _position - Duration(seconds: 10);
                        _notificationAudioPlayer.seek(newPosition < Duration.zero ? Duration.zero : newPosition);
                      },
                      icon: Icon(MaterialCommunityIcons.rewind_10),
                    ),
                    30.width,

                    // Replace PlayerBuilder with StreamBuilder
                    StreamBuilder<PlayerState>(
                        stream: _notificationAudioPlayer.playerStateStream,
                        builder: (context, snapshot) {
                          final playerState = snapshot.data;
                          final playing = playerState?.playing ?? false;
                          final processingState = playerState?.processingState ?? ProcessingState.idle;
                          final isBuffering = processingState == ProcessingState.buffering ||
                              processingState == ProcessingState.loading;

                          isPlayingSeries = playing;

                          return isBuffering
                              ? Container(
                              decoration: BoxDecoration(shape: BoxShape.circle, color: primaryColor),
                              child: GopalLoader.newtonLoader().paddingAll(6)
                          )
                              : Container(
                            decoration: BoxDecoration(shape: BoxShape.circle, color: primaryColor),
                            child: IconButton(
                              onPressed: () async {
                                if (playing) {
                                  await _notificationAudioPlayer.pause();
                                } else {
                                  await _notificationAudioPlayer.play();
                                }
                                setState(() {});
                              },
                              iconSize: 35,
                              icon: Icon(
                                playing ? Icons.pause : Icons.play_arrow,
                                color: Colors.white,
                              ),
                            ),
                          );
                        }
                    ),
                    30.width,
                    IconButton(
                        onPressed: () {
                          final newPosition = _position + Duration(seconds: 10);
                          _notificationAudioPlayer.seek(newPosition > _duration ? _duration : newPosition);
                        },
                        icon: Icon(MaterialCommunityIcons.fast_forward_10)
                    ),
                  ],
                ).visible(type != SOURCE_TYPE_SERIES || isPlayingSeries == true),
              ],
            ),
          ],
        ),
        bottomNavigationBar: mDetailBannerAds == '1' ? showBannerAds() : SizedBox()
    );
  }
}

// Replace nMusic function with just_audio version
Future<void> nMusic({
  int? ind,
  String? url,
  int? choiceIndex,
  bool? start,
  BuildContext? context,
  required AudioPlayer player
}) async {
  i = ind!;
  print("===========================================?  $url");

  try {
    await player.setUrl(url!);

    if (start!) {
      await player.play();
    }

    player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        appStore.clearPlayList();
      }
    });

  } catch (t) {
    error = t.toString();
    appStore.clearPlayList();
    print("error is .................>>>$error");

    if (context != null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                languages.lblAudioNotAvailable,
                textAlign: TextAlign.center,
                style: primaryTextStyle(color: Colors.white)
            ),
            backgroundColor: primaryColor,
            behavior: SnackBarBehavior.floating,
            elevation: 1.0,
            shape: RoundedRectangleBorder(borderRadius: radius()),
          )
      );
    }
  }
}
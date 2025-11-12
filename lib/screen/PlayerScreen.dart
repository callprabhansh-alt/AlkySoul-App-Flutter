//
// import 'dart:async';
// import 'dart:ui';
// import 'package:assets_audio_player/assets_audio_player.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_mobx/flutter_mobx.dart';
// import 'package:flutter_vector_icons/flutter_vector_icons.dart';
// import 'package:mighty_meditation/utils/Extensions/string_extensions.dart';
// import 'package:sliding_up_panel/sliding_up_panel.dart';
// import '../component/TimerComponent.dart';
// import '../model/DashboardResponse.dart';
// import '../network/RestApis.dart';
// import '../utils/Extensions/Commons.dart';
// import '../utils/Extensions/Constants.dart';
// import '../utils/Extensions/PositionSeekWidget.dart';
// import '../utils/Extensions/shared_pref.dart';
// import '../utils/colors.dart';
// import '../utils/constant.dart';
// import '../utils/images.dart';
// import '../utils/loderr.dart';
// import '/../main.dart';
// import '/../utils/Extensions/Widget_extensions.dart';
// import '/../utils/Extensions/context_extensions.dart';
// import '/../utils/Extensions/int_extensions.dart';
// import '/../utils/Extensions/text_styles.dart';
// import '/../utils/appWidget.dart';
// import '../component/AudioComponent.dart';
//
// import 'bluethooth/bluethooth_model.dart';
//
// class PlayingScreen extends StatefulWidget {
//   Category data;
//   final bool isFromSlidingPanel;
//   static String tag = '/PlayingScreen';
//   final Function? onCall;
//
//   PlayingScreen({required this.data, this.isFromSlidingPanel = false, this.onCall});
//
//   @override
//   PlayingScreenState createState() => PlayingScreenState();
// }
//
// class PlayingScreenState extends State<PlayingScreen> {
//   bool isPlaying = true;
//   bool isPlayingSeries = false;
//   int currentIndex = -1;
//   Category? mMata;
//   Category playerData = Category();
//   ScrollController scrollController = ScrollController();
//   PanelController? panelController;
//   int currentPage = 1;
//   bool isLastPage = false;
//   List<Category> seriesDataList = [];
//   String? name;
//   String? img;
//   String? type;
//   String? url;
//   String? dec;
//
//   // Bluetooth headphone checker
//   final BluetoothHeadphoneCheck _headphoneChecker = BluetoothHeadphoneCheck();
//   bool _isHeadphoneConnected = false;
//   StreamSubscription? _headphoneSubscription;
//
//   @override
//   void initState() {
//     super.initState();
//
//     // Initialize headphone checker
//     _initializeHeadphoneCheck();
//
//     assetsAudioPlayer.current.listen((Playing? playing) {
//       if (playing != null) {
//         currentIndex = playing.playlist.currentIndex;
//         playerData = appStore.playListForNavigation[currentIndex];
//         setState(() {});
//         if (playing.playlist.currentIndex == playing.playlist.currentIndex - 1) {
//           log('----------------${(playing.playlist.currentIndex)}');
//           playerData = widget.data;
//         } else {
//           name = playing.audio.audio.metas.title;
//           img = playing.audio.audio.metas.image.toString();
//           playerData = playing.audio.audio.metas.extra!['data'];
//         }
//       }
//       setState(() {});
//       if (widget.data.type == SOURCE_TYPE_SERIES) {
//         playerData = widget.data;
//         setState(() {});
//         init();
//       }
//     });
//     playerData = widget.data;
//     init();
//   }
//
//   Future<void> _initializeHeadphoneCheck() async {
//     await _headphoneChecker.initialize();
//     _isHeadphoneConnected = _headphoneChecker.isZebronicsConnected;
//
//     _headphoneSubscription = _headphoneChecker.zebronicStatusStream.listen((isConnected) {
//       setState(() {
//         _isHeadphoneConnected = isConnected;
//       });
//
//       // If headphones are disconnected while playing, pause the audio
//       if (!isConnected && assetsAudioPlayer.isPlaying.value) {
//         assetsAudioPlayer.pause();
//       }
//     });
//   }
//
//   Future<void> init() async {
//     for (int i = 0; i < appStore.playListForNavigation.length; i++) {
//       if (appStore.playListForNavigation[i].id == playerData.id) {
//         playerData = appStore.playListForNavigation[i];
//         currentIndex = i;
//         index = i;
//         break;
//       }
//     }
//     name = playerData.name;
//     img = playerData.image;
//     type = playerData.type;
//     mMata = playerData;
//     dec = playerData.description!;
//     if (type == SOURCE_TYPE_SERIES)
//       getSeriesData();
//     else
//       getAudio();
//   }
//
//   Future<void> getSeriesData() async {
//     appStore.setLoading(true);
//     await getChapter(id: playerData.id.toInt(), page: currentPage).then((res) async {
//       if (!mounted) return;
//       appStore.setLoading(false);
//       isLastPage = false;
//       if (currentPage == 1) {
//         seriesDataList.clear();
//       }
//       seriesDataList.addAll(res);
//       removeKey(TEST);
//       setState(() {});
//     }).catchError((e) {
//       if (!mounted) return;
//       isLastPage = true;
//       toast(e.toString());
//       appStore.setLoading(false);
//     });
//     setState(() {});
//   }
//
//   void handleMusicStop() {
//     appStore.clearPlayList();
//     if (appStore.playListForNavigation.isNotEmpty) {
//       appStore.addPlayListItem(appStore.playListForNavigation.first);
//     }
//     setState(() {
//       isPlaying = false;
//     });
//   }
//
//   Future<void> _playWithHeadphoneCheck() async {
//     if (!_isHeadphoneConnected) {
//       // Don't attempt to play if headphones not connected
//       setState(() {});
//       return;
//     }
//
//     if (assetsAudioPlayer.isPlaying.value == true) {
//       if (getStringAsync(TEST) == playerData.id) {
//         setState(() {});
//       } else {
//         appStore.clearPlayList();
//         appStore.addPlayListItem(playerData);
//         audios.clear();
//         await mMusic(ind: index, start: !widget.isFromSlidingPanel, context: context, choiceIndex: 1);
//       }
//     } else {
//       appStore.clearPlayList();
//       appStore.addPlayListItem(playerData);
//       audios.clear();
//       await mMusic(ind: index, start: !widget.isFromSlidingPanel, context: context, choiceIndex: 1);
//     }
//     appStore.setPlay(assetsAudioPlayer.isPlaying.value);
//     setValue(TEST, playerData.id);
//     setState(() {});
//   }
//
//   getAudio() async {
//     await _playWithHeadphoneCheck();
//   }
//
//   @override
//   void dispose() {
//     // Cancel headphone subscription
//     _headphoneSubscription?.cancel();
//
//     if (assetsAudioPlayer.isPlaying.value) {
//       handleMusicStop(); // Clear playlist when music stops
//     }
//
//     if (mDetailInterstitialAds == '1') {
//       if (mAdDetailShowCount < int.parse(adsInterval)) {
//         mAdDetailShowCount++;
//       } else {
//         mAdDetailShowCount = 0;
//         showInterstitialAds();
//       }
//     }
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(body: mBody());
//   }
//
//   Widget mBody() {
//     return assetsAudioPlayer.builderCurrent(builder: (BuildContext context, Playing playing) {
//       return Container(
//         height: context.height(),
//         width: context.width(),
//         child: Stack(
//           children: [
//             Container(
//               height: context.height(),
//               decoration: BoxDecoration(
//                 image: DecorationImage(
//                     image: NetworkImage(
//                       playerData.image.validate(),
//                     ),
//                     fit: BoxFit.cover),
//               ),
//               child: BackdropFilter(
//                 filter: ImageFilter.blur(sigmaX: 90.0, sigmaY: 90.0),
//                 child: Container(
//                   decoration: BoxDecoration(color: Colors.white.withOpacity(0.0)),
//                 ),
//               ),
//             ),
//             Positioned(
//               top: 0,
//               left: 0,
//               right: 0,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   IconButton(
//                     splashColor: Colors.transparent,
//                     highlightColor: Colors.transparent,
//                     onPressed: () {
//                       widget.onCall!();
//                     },
//                     icon: Icon(Icons.keyboard_arrow_down, color: Colors.white),
//                   ).paddingTop(context.statusBarHeight + 4),
//                   Expanded(
//                     child: Text(
//                       playerData.name.validate(),
//                       overflow: TextOverflow.ellipsis,
//                       textAlign: TextAlign.center,
//                       style: boldTextStyle(color: Colors.white, size: 20),
//                     ).paddingOnly(top: context.statusBarHeight + 5, right: 40),
//                   ),
//                   StopDialog().paddingTop(context.statusBarHeight + 4),
//                 ],
//               ),
//             ),
//             Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: <Widget>[
//                 cachedImage(playerData.image, fit: BoxFit.fill, width: 300, height: 300).cornerRadiusWithClipRRect(12),
//                 20.height,
//                 Text(playerData.name.validate(), textAlign: TextAlign.center, style: boldTextStyle(color: Colors.white, size: 20)),
//                 10.height,
//                 Text(
//                   playerData.categoryName.validate(),
//                   style: secondaryTextStyle(color: Colors.white70),
//                   textAlign: TextAlign.center,
//                 ),
//                 // Headphone status indicator
//                 Container(
//                   padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                   margin: EdgeInsets.symmetric(vertical: 16),
//                   decoration: BoxDecoration(
//                     color: _isHeadphoneConnected ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         _isHeadphoneConnected ? Icons.headset : Icons.headset_off,
//                         color: _isHeadphoneConnected ? Colors.green : Colors.red,
//                       ),
//                       8.width,
//                       Text(
//                         _isHeadphoneConnected
//                             ? 'AlkySoul Device Connected'
//                             : 'Please Connect AlkySoul Device',
//                         style: secondaryTextStyle(
//                           color: _isHeadphoneConnected ? Colors.green : Colors.red,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 if (!_isHeadphoneConnected)
//                   Container(
//                     padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                     margin: EdgeInsets.only(bottom: 16),
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Text(
//                       ' Please Connect your AlkySoul Device  ',
//                       textAlign: TextAlign.center,
//                       style: secondaryTextStyle(color: Colors.white),
//                     ),
//                   ),
//                 30.height,
//                 assetsAudioPlayer
//                     .builderRealtimePlayingInfos(builder: (context, RealtimePlayingInfos? infos) {
//                   if (infos == null) {
//                     return SizedBox();
//                   } else {
//                     if (infos.isPlaying) {
//                       return PositionSeekWidget(
//                         currentPosition: infos.currentPosition,
//                         duration: infos.duration,
//                         seekTo: (to) {
//                           if (_isHeadphoneConnected) {
//                             assetsAudioPlayer.seek(to);
//                           }
//                         },
//                       );
//                     } else {
//                       return PositionSeekWidget(
//                         currentPosition: infos.currentPosition,
//                         duration: infos.duration,
//                         seekTo: (to) {},
//                       );
//                     }
//                   }
//                 })
//                     .paddingBottom(16)
//                     .visible(type != SOURCE_TYPE_SERIES),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     PlayerBuilder.isBuffering(
//                       player: assetsAudioPlayer,
//                       builder: (context, isBuffering) {
//                         return PlayerBuilder.isPlaying(
//                           player: assetsAudioPlayer,
//                           builder: (context, isPlaying) {
//                             bool isButtonEnabled = !isBuffering && isPlaying && currentIndex >= 1 && _isHeadphoneConnected;
//
//                             return IconButton(
//                               splashColor: Colors.transparent,
//                               highlightColor: Colors.transparent,
//                               onPressed: isButtonEnabled
//                                   ? () {
//                                 currentIndex--;
//                                 playerData = appStore.playListForNavigation[currentIndex];
//                                 assetsAudioPlayer.previous(keepLoopMode: true);
//                                 setState(() {});
//                               }
//                                   : null,
//                               icon: Icon(
//                                 MaterialCommunityIcons.skip_previous,
//                                 color: isButtonEnabled ? Colors.white : Colors.grey,
//                               ),
//                             );
//                           },
//                         );
//                       },
//                     ),
//                     IconButton(
//                       splashColor: Colors.transparent,
//                       highlightColor: Colors.transparent,
//                       onPressed: _isHeadphoneConnected
//                           ? () {
//                         assetsAudioPlayer.seekBy(Duration(seconds: -10));
//                       }
//                           : null,
//                       icon: Icon(
//                         MaterialCommunityIcons.rewind_10,
//                         color: _isHeadphoneConnected ? Colors.white : Colors.grey,
//                       ),
//                     ),
//                     16.width,
//                     playerData.type == SOURCE_TYPE_SERIES && seriesDataList.length > 0
//                         ? Observer(builder: (context) {
//                       return Container(
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           color: _isHeadphoneConnected ? primaryColor : primaryColor.withOpacity(0.5),
//                         ),
//                         child: IconButton(
//                           onPressed: _isHeadphoneConnected
//                               ? () {
//                             assetsAudioPlayer.playOrPause();
//                             if (assetsAudioPlayer.isPlaying.value == true) {
//                               isPlayingSeries = false;
//                               isPlaying = true;
//                             } else {
//                               isPlayingSeries = true;
//                               isPlaying = false;
//                             }
//                             setState(() {});
//                           }
//                               : null,
//                           iconSize: 35,
//                           icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white),
//                         ),
//                       );
//                     })
//                         : PlayerBuilder.isPlaying(
//                       player: assetsAudioPlayer,
//                       builder: (context, isPlaying) {
//                         isPlayingSeries = isPlaying;
//                         return PlayerBuilder.isBuffering(
//                           player: assetsAudioPlayer,
//                           builder: (context, isBuffering) {
//                             return isBuffering
//                                 ? Container(
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 color: primaryColor,
//                               ),
//                               child: GopalLoader.newtonLoader().paddingAll(6),
//                             )
//                                 : Container(
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 color: _isHeadphoneConnected ? primaryColor : primaryColor.withOpacity(0.5),
//                               ),
//                               child: IconButton(
//                                 splashColor: Colors.transparent,
//                                 highlightColor: Colors.transparent,
//                                 onPressed: _isHeadphoneConnected
//                                     ? () async {
//                                   assetsAudioPlayer.playOrPause();
//                                   setState(() {});
//                                 }
//                                     : null,
//                                 iconSize: 35,
//                                 icon: Icon(
//                                   isPlaying ? Icons.pause : Icons.play_arrow,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                             );
//                           },
//                         );
//                       },
//                     ),
//                     16.width,
//                     IconButton(
//                       splashColor: Colors.transparent,
//                       highlightColor: Colors.transparent,
//                       onPressed: _isHeadphoneConnected
//                           ? () {
//                         assetsAudioPlayer.seekBy(Duration(seconds: 10));
//                       }
//                           : null,
//                       icon: Icon(
//                         MaterialCommunityIcons.fast_forward_10,
//                         color: _isHeadphoneConnected ? Colors.white : Colors.grey,
//                       ),
//                     ),
//                     PlayerBuilder.isBuffering(
//                       player: assetsAudioPlayer,
//                       builder: (context, isBuffering) {
//                         bool canSkipNext = !isBuffering &&
//                             currentIndex < appStore.playListForNavigation.length - 1 &&
//                             _isHeadphoneConnected;
//
//                         return IconButton(
//                           splashColor: Colors.transparent,
//                           highlightColor: Colors.transparent,
//                           onPressed: canSkipNext
//                               ? () {
//                             currentIndex++;
//                             playerData = appStore.playListForNavigation[currentIndex];
//                             assetsAudioPlayer.next(keepLoopMode: true);
//                             isPlaying = true;
//                             setState(() {});
//                           }
//                               : null,
//                           icon: Icon(
//                             MaterialCommunityIcons.skip_next,
//                             color: canSkipNext ? Colors.white : Colors.grey,
//                           ),
//                         );
//                       },
//                     ),
//                   ],
//                 ).paddingTop(16),
//               ],
//             ),
//           ],
//         ),
//       );
//     });
//   }
// }
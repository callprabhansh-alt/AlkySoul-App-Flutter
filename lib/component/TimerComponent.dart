import 'package:flutter/material.dart';
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/context_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/int_extensions.dart';

import '../main.dart';
import '../utils/Extensions/Commons.dart';
import '../utils/Extensions/text_styles.dart';
import '../utils/colors.dart';
import '../utils/images.dart';
import 'AudioComponent.dart';

class TimerButtonWidget extends StatelessWidget {
  final bool isPlaying;
  final bool isTimerRunning;
  final Function(Duration) onStartTimer;
  final Function onCancelTimer;
  final Stream<Duration> timerStream;
  final String imagePath;
  final Color color;

  TimerButtonWidget({
    required this.isPlaying,
    required this.isTimerRunning,
    required this.onStartTimer,
    required this.onCancelTimer,
    required this.timerStream,
    required this.imagePath,
    required this.color
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: ValueListenableBuilder<bool>(
        valueListenable: appStore.isTimerRunningNotifier,
        builder: (context, isTimerRunning, _) {
          return isTimerRunning
              ? StreamBuilder<Duration>(
            stream: appStore.timerStream,
            builder: (context, snapshot) {
              Duration remainingTime = snapshot.data ?? Duration.zero;

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    height: context.height() * 0.058,
                    width: context.width() * 0.43,
                    child: appIconButton(
                      context,
                      onTap: () {},
                      bgColor: primaryColor,
                      text: '${remainingTime.inMinutes}:${(remainingTime.inSeconds % 60).toString().padLeft(2, '0')}',
                    ),
                  ),
                  Container(
                    height: context.height() * 0.058,
                    width: context.width() * 0.43,
                    decoration: BoxDecoration(
                      border: Border.all(color: primaryColor, width: 2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) {
                            return AlertDialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              contentPadding: const EdgeInsets.all(16.0),
                              title: Text(
                                  languages.lblStopTimer,
                                  style: boldTextStyle(size: 18, color: primaryColor),
                                  textAlign: TextAlign.center
                              ),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Divider(color: primaryColor, thickness: 0.3),
                                  20.height,
                                  RichText(
                                    textAlign: TextAlign.center,
                                    text: TextSpan(
                                      text: "${languages.lblSleepTimerActive}\n",
                                      style: primaryTextStyle(),
                                      children: <TextSpan>[
                                        TextSpan(
                                          text: languages.lblDoStopSleepTimer,
                                          style: boldTextStyle(),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 40),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        height: context.height() * 0.058,
                                        width: context.width() * 0.33,
                                        decoration: BoxDecoration(
                                          border: Border.all(color: primaryColor, width: 2),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: TextButton(
                                          onPressed: () => Navigator.pop(ctx),
                                          child: Text(
                                              languages.lblNo,
                                              style: boldTextStyle()
                                          ),
                                        ),
                                      ),
                                      16.width,
                                      SizedBox(
                                        height: context.height() * 0.058,
                                        width: context.width() * 0.33,
                                        child: appIconButton(
                                          context,
                                          text: languages.lblYes,
                                          bgColor: primaryColor,
                                          onTap: () {
                                            appStore.cancelGlobalTimer();
                                            Navigator.pop(ctx);
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                      child: Text(
                          languages.lblStopTimer,
                          style: boldTextStyle(color: color)
                      ),
                    ),
                  ),
                ],
              );
            },
          )
              : appIconButton(
            context,
            bgColor: primaryColor,
            onTap: () async {
              // CHANGED: Replace assetsAudioPlayer.isPlaying.value with audioPlayer.playing
              if (audioPlayer.playing) {
                Duration? chosenDuration = await showTimerDialog(context);
                if (chosenDuration != null) {
                  appStore.startGlobalTimer(chosenDuration);
                }
              } else {
                toast(languages.lblTimerNote);
              }
            },
            imagePath: ic_clockS,
            text: languages.lblSetTimer,
          ).paddingSymmetric(horizontal: 16);
        },
      ),
    ).paddingSymmetric(horizontal: 16, vertical: 20);
  }
}
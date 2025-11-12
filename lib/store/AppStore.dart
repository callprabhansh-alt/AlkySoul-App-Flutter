// import 'dart:async';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobx/mobx.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';


import '../component/AudioComponent.dart';
import '../language/AppLocalizations.dart';
import '../language/BaseLanguage.dart';
import '../main.dart';
import '../model/DashboardResponse.dart';
import '../model/LanguageDataModel.dart';
import '../utils/Extensions/Colors.dart';
import '../utils/Extensions/Commons.dart';
import '../utils/Extensions/Constants.dart';
import '../utils/Extensions/device_extensions.dart';
import '../utils/Extensions/shared_pref.dart';
import '../utils/colors.dart';
import '../utils/constant.dart';

part 'AppStore.g.dart';

class AppStore = _AppStore with _$AppStore;

abstract class _AppStore with Store {
  @observable
  bool isDarkModeOn = false;

  @observable
  bool isNotificationOn = false;

  @observable
  bool isPlay = false;

  @observable
  bool isLoading = false;
  @observable
  bool isFavSeries = false;

  @observable
  List<Category> playList = ObservableList<Category>();
  @observable
  List<Category> playListForNavigation = ObservableList<Category>();

  @action
  Future<void> clearPlayList() async {
    playList.clear();
  }

  @action
  void addPlayListItem(Category productList) {
    playList.add(productList);
  }

  @action
  Future<void> clearPlayListForNavigation() async {
    playListForNavigation.clear();
  }

  @action
  void addPlayListForNavigationItems(dynamic productList) {
    playListForNavigation.addAll(productList);
  }

  @observable
  String selectedLanguageCode = "";

  @action
  Future<void> setDarkMode(bool aIsDarkMode) async {
    isDarkModeOn = aIsDarkMode;

    if (isDarkModeOn) {
      textPrimaryColorGlobal = Colors.white;
      textSecondaryColorGlobal = viewLineColor;
      defaultLoaderBgColorGlobal = Colors.black26;
      defaultLoaderAccentColorGlobal = Colors.white;
      appButtonBackgroundColorGlobal = Colors.white;
      shadowColorGlobal = Colors.white12;
    } else {
      textPrimaryColorGlobal = textPrimaryColor;
      textSecondaryColorGlobal = textSecondaryColor;
      defaultLoaderBgColorGlobal = Colors.white;
      appButtonBackgroundColorGlobal = primaryColor;
      shadowColorGlobal = Colors.black12;
    }
  }

  @action
  void setNotification(bool val) {
    isNotificationOn = val;
    setValue(IS_NOTIFICATION_ON, val);

    if (isMobile) {
      // OneSignal.shared.disablePush(!val);
      OneSignal.User.pushSubscription.optOut();
    }
  }

  @action
  Future<void> setLanguage(String aCode, {BuildContext? context}) async {
    language = getSelectedLanguageModel(defaultLanguage: aCode);
    selectedLanguageCode = getSelectedLanguageModel(
            defaultLanguage: defaultValues.defaultLanguage)!
        .languageCode!;

    if (context != null) languages = BaseLanguage.of(context)!;
    languages = await AppLocalizations().load(Locale(selectedLanguageCode));
  }

  @action
  void setPlay(bool val) => isPlay = val;

  @action
  void setLoading(bool val) => isLoading = val;

  @observable
  Timer? globalTimer;

  @observable
  Duration remainingTime = Duration.zero;

  @observable
  bool isTimerRunning = false;

  final _timerController = StreamController<Duration>.broadcast();

  ValueNotifier<bool> isTimerRunningNotifier = ValueNotifier(false);

  Stream<Duration> get timerStream => _timerController.stream;

  @action
  void startGlobalTimer(Duration duration) {
    globalTimer?.cancel();
    remainingTime = duration;
    runInAction(() {
      isTimerRunning = true;
      isTimerRunningNotifier.value = true;
      print("Timer Started - isTimerRunning: $isTimerRunning");
    });
    _timerController.add(remainingTime);
    toast("${languages.lblPlaybackStop} ${duration.inMinutes} ${languages.lblMin}");
    globalTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (remainingTime.inSeconds <= 1) {
        timer.cancel();
        runInAction(() {
          isTimerRunning = false;
          isTimerRunningNotifier.value = false;
          print("Timer Ended - isTimerRunning: $isTimerRunning");
        });
        audioPlayer.pause();
        _timerController.add(Duration.zero);
      } else {
        remainingTime -= Duration(seconds: 1);
        _timerController.add(remainingTime);
      }
    });
  }

  @action
  void cancelGlobalTimer() {
    globalTimer?.cancel();
    runInAction(() {
      isTimerRunning = false;
      isTimerRunningNotifier.value = false;
      print("Timer Cancelled - isTimerRunning: $isTimerRunning");
    });

    remainingTime = Duration.zero;
    _timerController.add(remainingTime);
    toast(languages.lblSleepTimeCancel);
  }

  void dispose() {
    _timerController.close();
  }

}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:mighty_meditation/component/AudioComponent.dart';
import 'package:mighty_meditation/main.dart';
import 'package:mighty_meditation/screen/CategoryScreen.dart';
import 'package:mighty_meditation/screen/FavouriteScreen.dart';
import 'package:mighty_meditation/screen/HomeScreen.dart';
import 'package:mighty_meditation/screen/PlayerScreen.dart';
import 'package:mighty_meditation/screen/SearchScreen.dart';
import 'package:mighty_meditation/screen/SettingScreen.dart';
import 'package:mighty_meditation/utils/Extensions/Constants.dart';
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/context_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/string_extensions.dart';
import 'package:mighty_meditation/utils/colors.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import '../utils/Extensions/Commons.dart';
import '../utils/Extensions/decorations.dart';
import '../utils/Extensions/device_extensions.dart';
import '../utils/Extensions/text_styles.dart';
import 'Auth/color_codee.dart';
import 'Meditation_coming.dart';
import 'NotificationScreen.dart';
import 'Selected_Song.dart';
import 'WaterCharegRecord.dart';
import 'bluethooth/bluethooth_model.dart';

class DashboardScreen extends StatefulWidget {
  static String tag = '/DashboardScreen';

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen>
    with AutomaticKeepAliveClientMixin {
  int _currentIndex = 0;
  DateTime? _currentBackPressTime;

  // Bluetooth headphone check
  final BluetoothHeadphoneCheck _headphoneChecker = BluetoothHeadphoneCheck();
  bool _isHeadphoneConnected = false;
  StreamSubscription? _headphoneSubscription;

  // Keep all tab widgets in memory to preserve state
  late final List<Widget> _tabs;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    // Initialize tabs once and keep them
    _tabs = [
      HomeScreen(),
      MeditationComingSoonPage(),
      SettingScreen(),
    ];

    init();
    _initializeHeadphoneCheck();
  }

  Future<void> _initializeHeadphoneCheck() async {
    await _headphoneChecker.initialize();
    setState(() {
      _isHeadphoneConnected = _headphoneChecker.isZebronicsConnected;
    });

    _headphoneSubscription = _headphoneChecker.zebronicStatusStream.listen((isConnected) {
      setState(() {
        _isHeadphoneConnected = isConnected;
      });

      // If headphones are disconnected while music is playing, pause it
      if (!isConnected && audioPlayer.playing) {
        audioPlayer.pause();
      }
    });
  }

  init() async {
    if (isMobile) {
      OneSignal.Notifications.addClickListener((notification) async {
        if (!notification.notification.launchUrl.isEmptyOrNull) {
          NotificationScreen(data: notification.notification).launch(context);
        }
      });
    }
  }

  @override
  void dispose() {
    _headphoneSubscription?.cancel();
    super.dispose();
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    return Observer(builder: (context) {
      return WillPopScope(
        onWillPop: () {
          DateTime now = DateTime.now();

          if (_currentBackPressTime == null ||
              now.difference(_currentBackPressTime!) > Duration(seconds: 2)) {
            _currentBackPressTime = now;
            toast(languages.lblExit);
            return Future.value(false);
          }
          return Future.value(true);
        },
        child: Scaffold(
          body: Stack(
            children: [
              // Use IndexedStack to preserve state of all tabs
              IndexedStack(
                index: _currentIndex,
                children: _tabs,
              ),

              // Show connection message when headphones are not connected but there's content to play
              if (appStore.playListForNavigation.isNotEmpty &&
                  appStore.playListForNavigation[index].type != SOURCE_TYPE_SERIES &&
                  !_isHeadphoneConnected)
                Positioned(
                  bottom: 1, // Position above the bottom navigation bar
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    color: GopalCode.accentColor.withOpacity(0.5),
                    child: Row(
                      children: [
                        Icon(Icons.bluetooth_disabled, color: Colors.black),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Please connect your AlkySoul Device  ',
                            style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w500
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: GopalCode.cardBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              child: BottomNavigationBar(
                backgroundColor: GopalCode.cardBackgroundColor,
                type: BottomNavigationBarType.fixed,
                selectedItemColor: GopalCode.accentColor,
                unselectedItemColor: GopalCode.disabledColor,
                selectedLabelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                unselectedLabelStyle: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                ),
                currentIndex: _currentIndex,
                elevation: 0,
                onTap: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Ionicons.home_outline),
                    activeIcon: Icon(Ionicons.home),
                    label: 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Ionicons.person_sharp),
                    activeIcon: Icon(Ionicons.person_sharp),
                    label: 'Meditation',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Ionicons.settings_outline),
                    activeIcon: Icon(Ionicons.settings),
                    label: 'Settings',
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
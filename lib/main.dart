
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:mighty_meditation/screen/WebViewScreen.dart';
import 'package:mighty_meditation/store/AppStore.dart';
import 'package:mighty_meditation/store/WishListStore/WishListStore.dart';
import 'package:mighty_meditation/utils/Extensions/Commons.dart';
import 'package:mighty_meditation/utils/Extensions/Constants.dart';
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/device_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/shared_pref.dart';
import 'package:mighty_meditation/utils/Extensions/string_extensions.dart';
import 'package:mighty_meditation/utils/colors.dart';
import 'package:mighty_meditation/utils/common.dart';
import 'package:mighty_meditation/utils/constant.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'AppTheme.dart';
import 'component/NoInternetScreen.dart';
import 'features/splash/presentation/splash_screen.dart';
import 'firebase_options.dart';
import 'language/AppLocalizations.dart';
import 'language/BaseLanguage.dart';
import 'model/DashboardResponse.dart';
import 'model/LanguageDataModel.dart';
import 'features/splash/bloc/splash_bloc.dart';
import 'features/splash/bloc/splash_event.dart';

bool isExternalUrl(String url) {
  final lowerUrl = url.toLowerCase();

  if (lowerUrl.contains('play.google.com') ||
      lowerUrl.contains('market://') ||
      lowerUrl.startsWith('market:')) {
    return true;
  }

  if (lowerUrl.contains('apps.apple.com') ||
      lowerUrl.contains('itunes.apple.com') ||
      lowerUrl.startsWith('itms://') ||
      lowerUrl.startsWith('itms-apps://')) {
    return true;
  }

  if (lowerUrl.startsWith('tel:') ||
      lowerUrl.startsWith('mailto:') ||
      lowerUrl.startsWith('sms:') ||
      lowerUrl.startsWith('whatsapp:') ||
      lowerUrl.startsWith('telegram:') ||
      lowerUrl.startsWith('facebook:') ||
      lowerUrl.startsWith('instagram:') ||
      lowerUrl.startsWith('twitter:') ||
      lowerUrl.startsWith('youtube:')) {
    return true;
  }

  return false;
}

Future<void> launchExternalUrl(String url) async {
  try {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      print('✅ Launched external URL: $url');
    } else {
      print('❌ Cannot launch URL: $url');
    }
  } catch (e) {
    print('❌ Error launching URL: $e');
  }
}

AppStore appStore = AppStore();
WishListStore wishListStore = WishListStore();
late SharedPreferences sharedPreferences;

Color defaultLoaderBgColorGlobal = Colors.white;
Color? defaultLoaderAccentColorGlobal = primaryColor;

int passwordLengthGlobal = 6;
int mAdShowCount = 0;
int mAdCategoryShowCount = 0;
int mAdDetailShowCount = 0;

bool isCurrentlyOnNoInternet = false;
bool isShowingNoInternetScreen = false;
List<LanguageDataModel> localeLanguageList = [];
LanguageDataModel? language;
late BaseLanguage languages;

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> initialize({
  List<LanguageDataModel>? aLocaleLanguageList,
  String? defaultLanguage,
}) async {
  localeLanguageList = aLocaleLanguageList ?? [];
  language = getSelectedLanguageModel(defaultLanguage: defaultLanguage);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  print('✅ Audio background support initialized');

  sharedPreferences = await SharedPreferences.getInstance();

  String wishListString = getStringAsync(WISHLIST_ITEM_LIST);

  if (wishListString.isNotEmpty) {
    wishListStore.addAllWishListItem(jsonDecode(wishListString)
        .map<Category>((e) => Category.fromJson(e))
        .toList());
  }

  await initialize(aLocaleLanguageList: languageList());
  appStore.setLanguage(DEFAULT_LANGUAGE);

  if (isMobile) {
    print("Initializing OneSignal...");

    OneSignal.initialize(mOneSignalID);
    OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
    final hasPermission = await OneSignal.Notifications.requestPermission(true);
    print("OneSignal notification permission: $hasPermission");
    OneSignal.User.pushSubscription.optIn();

    OneSignal.Notifications.addClickListener((event) async {
      final data = event.notification.additionalData;
      final launchUrl = event.notification.launchUrl;

      if (launchUrl != null && launchUrl.isNotEmpty) {
        // Wrap navigation in post frame callback
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (isExternalUrl(launchUrl)) {
            launchExternalUrl(launchUrl);
          } else {
            navigatorKey.currentState?.push(
              MaterialPageRoute(
                builder: (context) => WebViewScreen(url: launchUrl),
              ),
            );
          }
        });
      }
    });

    print("OneSignal initialized successfully");
  }

  int themeModeIndex = getIntAsync(THEME_MODE_INDEX);
  if (themeModeIndex == ThemeModeLight) {
    appStore.setDarkMode(false);
  } else if (themeModeIndex == ThemeModeDark) {
    appStore.setDarkMode(true);
  }

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _authStatus = 'Unknown';
  late StreamSubscription<ConnectivityResult> _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    _connectivitySubscription =
        Connectivity().onConnectivityChanged.listen((e) async {
          if (e == ConnectivityResult.none) {
            log('not connected');
            if (!isShowingNoInternetScreen) {
              isShowingNoInternetScreen = true;
              // Add post frame callback to avoid layout issues
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (navigatorKey.currentState != null) {
                  navigatorKey.currentState!.push(
                    MaterialPageRoute(builder: (context) => NoInternetScreen()),
                  ).then((_) {
                    isShowingNoInternetScreen = false;
                  });
                }
              });
            }
          } else {
            log('connected');
            if (isShowingNoInternetScreen) {
              isShowingNoInternetScreen = false;
              // Add post frame callback here too
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (navigatorKey.currentState != null) {
                  navigatorKey.currentState!.pop();
                }
              });
            }
          }
        });

    if (Platform.isIOS) {
      initPlugin();
    }
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  @override
  void dispose() {
    super.dispose();
    _connectivitySubscription.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return Observer(builder: (context) {
      return MaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        home: BlocProvider(
          create: (context) => SplashBloc()..add(const SplashStarted()),
          child:    SplashScreen(),
        ),
        title: AppName,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: appStore.isDarkModeOn ? ThemeMode.dark : ThemeMode.light,
        scrollBehavior: SBehavior(),
        supportedLocales: LanguageDataModel.languageLocales(),
        localizationsDelegates: [
          AppLocalizations(),
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        localeResolutionCallback: (locale, supportedLocales) => locale,
        locale: Locale(
            appStore.selectedLanguageCode.validate(value: DEFAULT_LANGUAGE)),
      );
    });
  }

  Future<void> initPlugin() async {
    final TrackingStatus status =
    await AppTrackingTransparency.trackingAuthorizationStatus;
    setState(() => _authStatus = '$status');
    if (status == TrackingStatus.notDetermined) {
      final TrackingStatus status =
      await AppTrackingTransparency.requestTrackingAuthorization();
      setState(() => _authStatus = '$status');
    }

    final uuid = await AppTrackingTransparency.getAdvertisingIdentifier();
    print("UUID: $uuid");
  }
}
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:html/parser.dart';
import 'package:mighty_meditation/utils/Extensions/AppButton.dart';
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/color_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/context_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/int_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/text_styles.dart';
import 'package:mighty_meditation/utils/Extensions/string_extensions.dart';
import '../../component/AudioComponent.dart';
import '../../main.dart';
import '../colors.dart';
import '../images.dart';
import 'Colors.dart';
import 'Constants.dart';
import 'decorations.dart';
import 'device_extensions.dart';

bool hasMatch(String? s, String p) {
  return (s == null) ? false : RegExp(p).hasMatch(s);
}

get getContext => navigatorKey.currentState?.overlay?.context;

void finish(BuildContext context, [Object? result]) {
  if (Navigator.canPop(context)) Navigator.pop(context, result);
}

/// Hide soft keyboard
void hideKeyboard(context) => FocusScope.of(context).requestFocus(FocusNode());

/// Default AppBar
AppBar appBarWidget(
  String title, {
  @Deprecated('Use titleWidget instead') Widget? child,
  Widget? titleWidget,
  Widget? leading,
  List<Widget>? actions,
  Color? color,
  bool center = false,
  Color? textColor,
  int textSize = 20,
  bool showBack = true,
  Color? shadowColor,
  double? elevation,
  Widget? backWidget,
  Brightness? brightness,
  SystemUiOverlayStyle? systemUiOverlayStyle,
  TextStyle? titleTextStyle,
  PreferredSizeWidget? bottom,
  Widget? flexibleSpace,
}) {
  return AppBar(
    centerTitle: center,
    title: titleWidget ??
        Text(
          title,
          style: titleTextStyle ?? (boldTextStyle(color: textColor ?? textPrimaryColorGlobal, size: textSize)),
        ),
    actions: actions,
    automaticallyImplyLeading: showBack,
    backgroundColor: color ?? appBarBackgroundColorGlobal,
    leading: leading ?? (showBack ? (backWidget ?? BackButton(color: textColor ?? textPrimaryColorGlobal)) : null),
    shadowColor: shadowColor,
    elevation: elevation ?? defaultAppBarElevation,
    systemOverlayStyle: systemUiOverlayStyle,
    bottom: bottom,
    flexibleSpace: flexibleSpace,
  );
}

/// Change status bar Color and Brightness
Future<void> setStatusBarColorWidget(
  Color statusBarColor, {
  Color? systemNavigationBarColor,
  Brightness? statusBarBrightness,
  Brightness? statusBarIconBrightness,
  int delayInMilliSeconds = 200,
}) async {
  await Future.delayed(Duration(milliseconds: delayInMilliSeconds));

  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: statusBarColor,
      systemNavigationBarColor: systemNavigationBarColor,
      statusBarBrightness: statusBarBrightness,
      statusBarIconBrightness: statusBarIconBrightness ?? (statusBarColor.isDark() ? Brightness.light : Brightness.dark),
    ),
  );
}

/// Custom scroll behaviour widget
class SBehavior extends ScrollBehavior {
  @override
  Widget buildViewportChrome(BuildContext context, Widget child, AxisDirection axisDirection) {
    return child;
  }
}

String parseHtmlStringWidget(String? htmlString) {
  return parse(parse(htmlString).body!.text).documentElement!.text;
}

AppBar customAppBarWidget(
  String title, {
  @Deprecated('Use titleWidget instead') Widget? child,
  Widget? titleWidget,
  List<Widget>? actions,
  Color? color,
  bool center = false,
  Color? textColor,
  int textSize = 20,
  bool showBack = true,
  Color? shadowColor,
  double? elevation,
  Widget? backWidget,
  Brightness? brightness,
  SystemUiOverlayStyle? systemUiOverlayStyle,
  TextStyle? titleTextStyle,
  PreferredSizeWidget? bottom,
  Widget? flexibleSpace,
}) {
  return AppBar(
    centerTitle: center,
    title: titleWidget ??
        Text(
          title,
          style: titleTextStyle ?? (boldTextStyle(color: textColor ?? textPrimaryColorGlobal, size: textSize)),
        ),
    actions: actions,
    automaticallyImplyLeading: showBack,
    backgroundColor: color ?? appBarBackgroundColorGlobal,
    leading: showBack ? (backWidget ?? BackButton(color: textColor ?? textPrimaryColorGlobal)) : null,
    shadowColor: shadowColor,
    elevation: elevation ?? defaultAppBarElevation,
    systemOverlayStyle: systemUiOverlayStyle,
    bottom: bottom,
    flexibleSpace: flexibleSpace,
  );
}

EdgeInsets dynamicAppButtonPadding(BuildContext context) {
  return EdgeInsets.symmetric(vertical: 14, horizontal: 16);
}

extension BooleanExtensions on bool? {
  /// Validate given bool is not null and returns given value if null.
  bool validate({bool value = false}) => this ?? value;
}

extension DoubleExtensions on double? {
  /// Validate given bool is not null and returns given value if null.
  double validate({double value = 0.0}) => this ?? value;
}

String parseHtmlString(String? htmlString) {
  return parse(parse(htmlString).body!.text).documentElement!.text;
}

/// Set orientation to portrait
void setOrientationPortrait() {
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitDown,
    DeviceOrientation.portraitUp,
  ]);
}

/// Redirect to given widget without context
Future<T?> push<T>(
  Widget widget, {
  bool isNewTask = false,
  PageRouteAnimation? pageRouteAnimation,
  Duration? duration,
}) async {
  if (isNewTask) {
    return await Navigator.of(getContext).pushAndRemoveUntil(
      buildPageRoute(widget, pageRouteAnimation, duration),
      (route) => false,
    );
  } else {
    return await Navigator.of(getContext).push(
      buildPageRoute(widget, pageRouteAnimation, duration),
    );
  }
}

/// Dispose current screen or close current dialog
void pop([Object? object]) {
  if (Navigator.canPop(getContext)) Navigator.pop(getContext, object);
}

toast(String? value, {ToastGravity? gravity, length = Toast.LENGTH_SHORT, Color? bgColor, Color? textColor}) {
  Fluttertoast.showToast(
    msg: value.validate(),
    toastLength: length,
    gravity: ToastGravity.BOTTOM,
    timeInSecForIosWeb: 1,
    backgroundColor: bgColor,
    textColor: textColor,
    fontSize: 16.0,
  );
}

String storeBaseURL() {
  return isAndroid ? playStoreBaseURL : appStoreBaseURL;
}

Widget dotIndicator(list, i, {bool isPersonal = false}) {
  return SizedBox(
    height: 16,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        list.length,
        (ind) {
          return Container(
            height: isPersonal == true ? 6 : 4,
            width: isPersonal == true ? 6 : 20,
            margin: EdgeInsets.all(4),
            decoration: BoxDecoration(
                color: i == ind
                    ? appStore.isDarkModeOn == true
                        ? Colors.white
                        : primaryColor
                    : Colors.grey.withOpacity(0.5),
                borderRadius: radiusWidget(4)),
          );
        },
      ),
    ),
  );
}

Widget appButton(BuildContext context, {String? text, Color bgColor = primaryColor, required Function onTap}) {
  return AppButtonWidget(
      text: text,
      textStyle: boldTextStyle(color: Colors.white),
      width: context.width(),
      elevation: 2,
      padding: EdgeInsets.all(16),
      shapeBorder: RoundedRectangleBorder(borderRadius: radius(), side: BorderSide(color: Colors.transparent)),
      color: bgColor,
      onTap: onTap);
}

Widget appIconButton(BuildContext context, {String? text, IconData? icon, String? imagePath, Color? bgColor, required Function onTap}) {
  return AppButtonWidget(
    text: text,
    textStyle: primaryTextStyle(color: Colors.white),
    width: context.width(),
    elevation: 2,
    padding: EdgeInsets.all(12),
    shapeBorder: RoundedRectangleBorder(borderRadius: radius(), side: BorderSide(color: Colors.transparent)),
    color: bgColor,
    onTap: onTap,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (imagePath != null)
          Image.asset(
            imagePath,
            height: 24,
            width: 24,
            color: Colors.white,
          ),
        if (imagePath != null) SizedBox(width: 8),
        if (icon != null) Icon(icon, color: Colors.white),
        if (icon != null) SizedBox(width: 8),
        if (text != null) Text(text, style: primaryTextStyle(color: Colors.white)),
      ],
    ),
  );
}

Future<Duration?> showTimerDialog(BuildContext context) async {
  int selectedHours = 0;
  int selectedMinutes = 0;

  return showDialog<Duration>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(languages.lblSetTimer).center(),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 40,
                        color: Theme.of(context).primaryColorLight.withOpacity(0.2),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 100,
                            child: ListWheelScrollView.useDelegate(
                              onSelectedItemChanged: (index) {
                                setState(() {
                                  selectedHours = index;
                                });
                              },
                              itemExtent: 40,
                              physics: FixedExtentScrollPhysics(),
                              childDelegate: ListWheelChildBuilderDelegate(
                                builder: (context, index) {
                                  final isSelected = index == selectedHours;
                                  return Center(
                                    child: Text(
                                      index.toString().padLeft(2, '0'),
                                      style: isSelected ? TextStyle(fontSize: 24, fontWeight: FontWeight.bold) : TextStyle(fontSize: 16),
                                    ),
                                  );
                                },
                                childCount: 24, // Hours
                              ),
                            ),
                          ),
                        ),
                        Text(":"),
                        Expanded(
                          child: SizedBox(
                            height: 100,
                            child: ListWheelScrollView.useDelegate(
                              onSelectedItemChanged: (index) {
                                setState(() {
                                  selectedMinutes = index;
                                });
                              },
                              itemExtent: 40,
                              physics: FixedExtentScrollPhysics(),
                              childDelegate: ListWheelChildBuilderDelegate(
                                builder: (context, index) {
                                  final isSelected = index == selectedMinutes;
                                  return Center(
                                    child: Text(
                                      index.toString().padLeft(2, '0'),
                                      style: isSelected ? TextStyle(fontSize: 24, fontWeight: FontWeight.bold) : TextStyle(fontSize: 16),
                                    ),
                                  );
                                },
                                childCount: 60, // Minutes
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(languages.lblHours, style: secondaryTextStyle()).paddingLeft(30),
                    Text(languages.lblMinutes, style: secondaryTextStyle()).paddingRight(30),
                  ],
                ),
                SizedBox(height: 10),
                Divider(thickness: 0.1),
                SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      height: 45,
                      width: 100,
                      decoration: BoxDecoration(
                        border: Border.all(color: primaryColor, width: 2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: TextButton(
                        onPressed: () => Navigator.pop(context, null),
                        child: Text(languages.lblCancel, style: primaryTextStyle()),
                      ),
                    ),
                    SizedBox(
                        width: 100,
                        height: 45,
                        child: appIconButton(context, bgColor: primaryColor, onTap: () => Navigator.pop(context, Duration(hours: selectedHours, minutes: selectedMinutes)), text: languages.lblSet)),
                  ],
                ),
              ],
            );
          },
        ),
      );
    },
  );
}

Widget StopDialog() {
  return StreamBuilder<Duration>(
    stream: appStore.timerStream,
    builder: (context, snapshot) {
      final remainingTime = snapshot.data ?? Duration.zero;
      final isRunning = appStore.isTimerRunning;

      return IconButton(
        onPressed: () async {
          if (audioPlayer.playing) {
            if (isRunning) {
              showDialog(
                context: context,
                builder: (ctx) {
                  return AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.all(16.0),
                    title: Text(languages.lblStopTimer, style: boldTextStyle(size: 18, color: primaryColor), textAlign: TextAlign.center),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Divider(
                          color: primaryColor,
                          thickness: 0.3,
                        ),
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
                                child: Text(languages.lblNo, style: boldTextStyle()),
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
            } else {
              Duration? chosenDuration = await showTimerDialog(context);
              if (chosenDuration != null) {
                appStore.startGlobalTimer(chosenDuration);
              }
            }
          } else {
            toast(languages.lblMusicShouldPlayed);
          }
        },
        icon: Image.asset(
          isRunning ? ic_clock : ic_clockS,
          opacity: AlwaysStoppedAnimation(1.0),
          color: Colors.white,
          height: isRunning ? 32 : 22,
          width: isRunning ? 32 : 22,
        ),
      );
    },
  );
}

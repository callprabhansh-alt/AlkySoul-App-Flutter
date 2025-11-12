import 'package:flutter/material.dart';
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import '../main.dart';
import '../utils/Extensions/Constants.dart';
import '../utils/Extensions/shared_pref.dart';
import '../utils/Extensions/text_styles.dart';
import '../utils/colors.dart';
import '../utils/constant.dart';

class ThemeSelectionDialog extends StatefulWidget {
  static String tag = '/ThemeSelectionDialog';

  @override
  ThemeSelectionDialogState createState() => ThemeSelectionDialogState();
}

class ThemeSelectionDialogState extends State<ThemeSelectionDialog> {
  int? currentIndex = 0;

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    currentIndex = getIntAsync(THEME_MODE_INDEX, defaultValue: 2);
    print('->${currentIndex}');
  }

  void _setSelectedTheme(val) {
    currentIndex = val;
    if (val == ThemeModeSystem) {
      appStore.setDarkMode(
          MediaQuery.of(context).platformBrightness == Brightness.dark);
    } else if (val == ThemeModeLight) {
      appStore.setDarkMode(false);
    } else if (val == ThemeModeDark) {
      appStore.setDarkMode(true);
    }
    setValue(THEME_MODE_INDEX, val);
    Navigator.pop(context, true);
    setState(() {});
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    List<String?> themeModeList = ["Light", "Dark", "System Default"];
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 16),
            Text(languages.lblSelectTheme, style: boldTextStyle(size: 20))
                .paddingLeft(16),
            ListTile(
              title: Text('Light'),
              leading: Radio(
                activeColor: primaryColor,
                value: 0,
                groupValue: currentIndex,
                onChanged: _setSelectedTheme,
              ),
            ),
            ListTile(
              title: Text('Dark'),
              leading: Radio(
                activeColor: primaryColor,
                value: 1,
                groupValue: currentIndex,
                onChanged: _setSelectedTheme,
              ),
            ),
            ListTile(
              title: Text('System Default'),
              leading: Radio(
                activeColor: primaryColor,
                value: 2,
                groupValue: currentIndex,
                onChanged: _setSelectedTheme,
              ),
            ),
            // ListView.builder(
            //   shrinkWrap: true,
            //   padding: EdgeInsets.only(bottom: 16, top: 24),
            //   itemCount: themeModeList.length,
            //   itemBuilder: (BuildContext context, int index) {
            //     return RadioListTile(
            //       dense: true,
            //       value: index,
            //       activeColor: primaryColor,
            //       groupValue: currentIndex,
            //       title: Text(themeModeList[index]!, style: primaryTextStyle()),
            //       onChanged: (dynamic val) {
            //         currentIndex = val;
            //         if (val == ThemeModeSystem) {
            //           appStore.setDarkMode(MediaQuery.of(context).platformBrightness == Brightness.dark);
            //         } else if (val == ThemeModeLight) {
            //           appStore.setDarkMode(false);
            //         } else if (val == ThemeModeDark) {
            //           appStore.setDarkMode(true);
            //         }
            //         setValue(THEME_MODE_INDEX, val);
            //         Navigator.pop(context, true);
            //         setState(() {});
            //       },
            //     );
            //   },
            // ),
          ],
        ),
      ),
    );
  }
}

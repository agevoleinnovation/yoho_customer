// import 'dart:convert';

// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:flutter/material.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:taxi_booking/components/OTPDialog.dart';
// import 'package:taxi_booking/screens/DashBoardVehicles.dart';
// import 'package:taxi_booking/screens/home/home_view.dart';

// import '../../screens/WalkThroughtScreen.dart';
// import '../../utils/Colors.dart';
// import '../../utils/Constants.dart';
// import '../../utils/Extensions/app_common.dart';
// import '../languageConfiguration/LanguageDataConstant.dart';
// import '../languageConfiguration/ServerLanguageResponse.dart';
// import '../main.dart';
// import '../network/RestApis.dart';
// import '../utils/Common.dart';
// import '../utils/Extensions/dataTypeExtensions.dart';
// import '../utils/images.dart';
// import 'DashBoardScreen.dart';
// import 'EditProfileScreen.dart';
// import 'SignInScreen.dart';

// class SplashScreen extends StatefulWidget {
//   @override
//   SplashScreenState createState() => SplashScreenState();
// }

// class SplashScreenState extends State<SplashScreen> {
//   @override
//   void initState() {
//     super.initState();
//     _checkNotifyPermission();
//   }

//   void init() async {
//     List<ConnectivityResult> b = await Connectivity().checkConnectivity();
//     if (b.contains(ConnectivityResult.none)) {
//       return toast(language.yourInternetIsNotWorking);
//     }
//     await Future.delayed(Duration(seconds: 0));
//     // if (sharedPref.getBool(IS_FIRST_TIME) ?? true) {
//     //   await Geolocator.requestPermission().then((value) async {
//     //     launchScreen(context, WalkThroughScreen(),
//     //         pageRouteAnimation: PageRouteAnimation.Slide, isNewTask: true);
//     //     Geolocator.getCurrentPosition().then((value) {
//     //       sharedPref.setDouble(LATITUDE, value.latitude);
//     //       sharedPref.setDouble(LONGITUDE, value.longitude);
//     //     });
//     //   }).catchError((e) {
//     //     launchScreen(context, WalkThroughScreen(),
//     //         pageRouteAnimation: PageRouteAnimation.Slide, isNewTask: true);
//     //   });
//     // } else {
//     if (!appStore.isLoggedIn) {
//       launchScreen(context, OTPPage(),
//           pageRouteAnimation: PageRouteAnimation.Slide, isNewTask: true);
//     } else {
//       if (sharedPref.getString(CONTACT_NUMBER).validate().isEmptyOrNull) {
//         launchScreen(context, EditProfileScreen(isGoogle: true),
//             isNewTask: true, pageRouteAnimation: PageRouteAnimation.Slide);
//       } else {
//         getUserDetail(userId: sharedPref.getInt(USER_ID)).then((value) {
//           appStore.setUserEmail(value.data!.email.validate());
//           appStore.setUserName(value.data!.username.validate());
//           appStore.setFirstName(value.data!.firstName.validate());
//           appStore.setUserProfile(value.data!.profileImage.validate());

//           sharedPref.setString(USER_EMAIL, value.data!.email.validate());
//           sharedPref.setString(FIRST_NAME, value.data!.firstName.validate());
//           sharedPref.setString(LAST_NAME, value.data!.lastName.validate());
//           sharedPref.setString(
//               USER_PROFILE_PHOTO, value.data!.profileImage.validate());

//           appStore.setLoading(false);
//           setState(() {});
//         }).catchError((error) {
//           log(error.toString());
//           appStore.setLoading(false);
//         });
//         if (await checkPermission())
//           await Geolocator.requestPermission().then((value) async {
//             await Geolocator.getCurrentPosition().then((value) {
//               sharedPref.setDouble(LATITUDE, value.latitude);
//               sharedPref.setDouble(LONGITUDE, value.longitude);
//               sharedPref.setBool("IS_FIRST_DASHBOARD_ANIM", true);
//               launchScreen(context, HomeView(),
//                   pageRouteAnimation: PageRouteAnimation.Slide,
//                   isNewTask: true);
//             });
//           }).catchError((e) {
//             sharedPref.setBool(IS_FIRST_DASHBOARD_ANIM, false);
//             launchScreen(context, HomeView(),
//                 pageRouteAnimation: PageRouteAnimation.Slide, isNewTask: true);
//           });
//       }
//     }
//     // }
//   }

//   @override
//   void setState(fn) {
//     if (mounted) super.setState(fn);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: white,
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Image.asset(ic_logo_white,
//                 fit: BoxFit.contain, height: 150, width: 150),
//             SizedBox(height: 16),
//             Text(mAppName, style: boldTextStyle(color: Colors.white, size: 22)),
//           ],
//         ),
//       ),
//     );
//   }

//   void _checkNotifyPermission() async {
//     String versionNo =
//         sharedPref.getString(CURRENT_LAN_VERSION) ?? LanguageVersion;
//     await getLanguageList(versionNo).then((value) {
//       appStore.setLoading(false);
//       app_update_check = value.rider_version;
//       if (value.status == true) {
//         setValue(CURRENT_LAN_VERSION, value.currentVersionNo.toString());
//         if (value.data!.length > 0) {
//           defaultServerLanguageData = value.data;
//           performLanguageOperation(defaultServerLanguageData);
//           setValue(LanguageJsonDataRes, value.toJson());
//           bool isSetLanguage =
//               sharedPref.getBool(IS_SELECTED_LANGUAGE_CHANGE) ?? false;
//           if (!isSetLanguage) {
//             for (int i = 0; i < value.data!.length; i++) {
//               if (value.data![i].isDefaultLanguage == 1) {
//                 setValue(SELECTED_LANGUAGE_CODE, value.data![i].languageCode);
//                 setValue(
//                     SELECTED_LANGUAGE_COUNTRY_CODE, value.data![i].countryCode);
//                 appStore.setLanguage(value.data![i].languageCode!,
//                     context: context);
//                 break;
//               }
//             }
//           }
//         } else {
//           defaultServerLanguageData = [];
//           selectedServerLanguageData = null;
//           setValue(LanguageJsonDataRes, "");
//         }
//       } else {
//         String getJsonData = sharedPref.getString(LanguageJsonDataRes) ?? '';

//         if (getJsonData.isNotEmpty) {
//           ServerLanguageResponse languageSettings =
//               ServerLanguageResponse.fromJson(json.decode(getJsonData.trim()));
//           if (languageSettings.data!.length > 0) {
//             defaultServerLanguageData = languageSettings.data;
//             performLanguageOperation(defaultServerLanguageData);
//           }
//         }
//       }
//     }).catchError((error) {
//       appStore.setLoading(false);
//       log(error);
//     });
//     init();
//     // if (await Permission.notification.isGranted) {
//     //   init();
//     // } else {
//     //   await Permission.notification.request();
//     //   init();
//     // }
//   }
// }
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:taxi_booking/helper/media_query_helper.dart';
import 'package:taxi_booking/utils/Common.dart';

import '../../components/OTPDialog.dart';
import '../../screens/home/home_view.dart';
import '../../screens/WalkThroughtScreen.dart';
import '../../utils/Colors.dart';
import '../../utils/Constants.dart';
import '../../utils/Extensions/app_common.dart';
import '../../utils/Extensions/dataTypeExtensions.dart';
import '../../utils/images.dart';
import '../languageConfiguration/LanguageDataConstant.dart';
import '../languageConfiguration/ServerLanguageResponse.dart';
import '../main.dart';
import '../network/RestApis.dart';
import 'EditProfileScreen.dart';

class SplashScreen extends StatefulWidget {
  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkNotifyPermission();
  }

  Future<void> init() async {
    List<ConnectivityResult> connectivity =
        await Connectivity().checkConnectivity();

    if (connectivity.contains(ConnectivityResult.none)) {
      toast(language.yourInternetIsNotWorking);
      return;
    }

    await Future.delayed(const Duration(seconds: 0));

    bool isFirstTime = sharedPref.getBool(IS_FIRST_TIME) ?? true;

    if (isFirstTime) {
      sharedPref.setBool(IS_FIRST_TIME, false);

      launchScreen(
        context,
        WalkThroughScreen(),
        pageRouteAnimation: PageRouteAnimation.Slide,
        isNewTask: true,
      );
      return;
    }

    /// 🔐 AUTH FLOW
    if (!appStore.isLoggedIn) {
      launchScreen(
        context,
        OTPPage(),
        pageRouteAnimation: PageRouteAnimation.Slide,
        isNewTask: true,
      );
    } else {
      if (sharedPref.getString(CONTACT_NUMBER).validate().isEmptyOrNull) {
        launchScreen(
          context,
          EditProfileScreen(isGoogle: true),
          pageRouteAnimation: PageRouteAnimation.Slide,
          isNewTask: true,
        );
      } else {
        await _loadUserAndLocation();
      }
    }
  }

  Future<void> _loadUserAndLocation() async {
    try {
      final value = await getUserDetail(userId: sharedPref.getInt(USER_ID));

      appStore.setUserEmail(value.data!.email.validate());
      appStore.setUserName(value.data!.username.validate());
      appStore.setFirstName(value.data!.firstName.validate());
      appStore.setUserProfile(value.data!.profileImage.validate());

      sharedPref.setString(USER_EMAIL, value.data!.email.validate());
      sharedPref.setString(FIRST_NAME, value.data!.firstName.validate());
      sharedPref.setString(LAST_NAME, value.data!.lastName.validate());
      sharedPref.setString(
          USER_PROFILE_PHOTO, value.data!.profileImage.validate());

      if (await checkPermission()) {
        await Geolocator.requestPermission();
        final position = await Geolocator.getCurrentPosition();
        sharedPref.setDouble(LATITUDE, position.latitude);
        sharedPref.setDouble(LONGITUDE, position.longitude);
        sharedPref.setBool("IS_FIRST_DASHBOARD_ANIM", true);
      }

      launchScreen(
        context,
        HomeView(),
        pageRouteAnimation: PageRouteAnimation.Slide,
        isNewTask: true,
      );
    } catch (e) {
      log(e.toString());
      sharedPref.setBool(IS_FIRST_DASHBOARD_ANIM, false);
      launchScreen(
        context,
        HomeView(),
        pageRouteAnimation: PageRouteAnimation.Slide,
        isNewTask: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          Center(
            child: Image.asset(
              ic_logo_hr,
              width: MediaQueryHelper.screenWidth(context) * 0.6,
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Image.asset(
              'assets/images/splash_btm.png',
            ),
          ),
        ],
      ),
    );
  }

  void _checkNotifyPermission() async {
    String versionNo =
        sharedPref.getString(CURRENT_LAN_VERSION) ?? LanguageVersion;

    try {
      final value = await getLanguageList(versionNo);

      app_update_check = value.rider_version;

      if (value.status == true && value.data != null) {
        setValue(CURRENT_LAN_VERSION, value.currentVersionNo.toString());
        defaultServerLanguageData = value.data;
        performLanguageOperation(defaultServerLanguageData);
        setValue(LanguageJsonDataRes, value.toJson());
      }
    } catch (e) {
      log(e.toString());
    }

    init();
  }
}

import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';

import '../../main.dart';
import '../../network/RestApis.dart';
import '../model/RiderModel.dart';
import '../utils/Colors.dart';
import '../utils/Common.dart';
import '../utils/Constants.dart';
import '../utils/Extensions/app_common.dart';
import '../utils/Extensions/dataTypeExtensions.dart';
import 'RideDetailScreen.dart';

class RideListScreen extends StatefulWidget {
  @override
  RideListScreenState createState() => RideListScreenState();
}

class RideListScreenState extends State<RideListScreen> {
  List<RiderModel> riderData = [];

  @override
  void initState() {
    super.initState();
    fetchAllRides();
  }

  Future<void> fetchAllRides() async {
    appStore.setLoading(true);

    try {
      List<RiderModel> combined = [];

      // ✅ Fetch Completed
      final completed = await getRiderRequestList(
        page: 1,
        status: COMPLETED,
        riderId: sharedPref.getInt(USER_ID),
      );
      combined.addAll(completed.data ?? []);

      // ✅ Fetch Canceled
      final canceled = await getRiderRequestList(
        page: 1,
        status: CANCELED,
        riderId: sharedPref.getInt(USER_ID),
      );
      combined.addAll(canceled.data ?? []);

      // ✅ Sort by createdAt (latest first)
      combined.sort((a, b) {
        DateTime dateA =
            DateTime.tryParse(a.createdAt.validate()) ?? DateTime(2000);
        DateTime dateB =
            DateTime.tryParse(b.createdAt.validate()) ?? DateTime(2000);
        return dateB.compareTo(dateA);
      });

      riderData = combined;
    } catch (e) {
      log(e.toString());
    }

    appStore.setLoading(false);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: primaryColor,
      systemStatusBarContrastEnforced: true,
      systemNavigationBarContrastEnforced: true,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: white,
        title: Text(
          language.rides,
          style: boldTextStyle(
            color: primaryColor,
          ),
        ),
      ),
      body: Observer(
        builder: (context) {
          if (appStore.isLoading) return loaderWidget();
          if (riderData.isEmpty) return emptyWidget();

          return AnimationLimiter(
            child: ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: riderData.length,
              itemBuilder: (context, index) {
                RiderModel data = riderData[index];
                return AnimationConfiguration.staggeredList(
                  delay: Duration(milliseconds: 200),
                  position: index,
                  duration: Duration(milliseconds: 300),
                  child: SlideAnimation(
                    child: IntrinsicHeight(
                      child: rideCardWidget(data: data),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget rideCardWidget({required RiderModel data}) {
    return inkWellWidget(
      onTap: () {
        if (data.status != CANCELED) {
          launchScreen(context, RideDetailScreen(orderId: data.id!),
              pageRouteAnimation: PageRouteAnimation.SlideBottomTop);
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        margin: EdgeInsets.only(top: 8, bottom: 8),
        decoration: BoxDecoration(
          border: Border.all(color: dividerColor),
          borderRadius: BorderRadius.circular(defaultRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Top row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Ionicons.calendar,
                        color: textSecondaryColorGlobal, size: 16),
                    SizedBox(width: 4),
                    Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Text('${printDate(data.createdAt.validate())}',
                          style: primaryTextStyle(size: 14)),
                    ),
                  ],
                ),
                Text(
                    (data.status != CANCELED)
                        ? '$currencySymbol${data.totalAmount}'
                        : '',
                    style: boldTextStyle(size: 14)),
              ],
            ),
            Divider(height: 16, thickness: 0.5),

            /// Addresses
            Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.near_me, color: Colors.green, size: 18),
                    SizedBox(width: 4),
                    Expanded(
                        child: Text(data.startAddress.validate(),
                            style: primaryTextStyle(size: 14), maxLines: 2)),
                  ],
                ),
                SizedBox(height: 2),
                Row(
                  children: [
                    SizedBox(width: 8),
                    SizedBox(
                      height: 34,
                      child: DottedLine(
                        direction: Axis.vertical,
                        lineLength: double.infinity,
                        lineThickness: 1,
                        dashLength: 2,
                        dashColor: primaryColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.location_on, color: Colors.red, size: 18),
                    SizedBox(width: 4),
                    Expanded(
                        child: Text(data.endAddress.validate(),
                            style: primaryTextStyle(size: 14), maxLines: 2)),
                  ],
                ),
              ],
            ),
            SizedBox(height: 8),

            /// Status label
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: data.status == COMPLETED
                          ? Colors.green.withAlpha(100)
                          : Colors.red.withAlpha(100),
                    ),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    changeStatusText(data.status.validate()),
                    style: boldTextStyle(
                        color: data.status == COMPLETED
                            ? Colors.green.withAlpha(200)
                            : Colors.red.withAlpha(200),
                        size: 12),
                  ),
                ),
                Text(
                  data.status == COMPLETED ? 'View Details >>' : '',
                  style: boldTextStyle(
                    size: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';

// import '../../components/CreateTabScreen.dart';
// import '../../utils/Constants.dart';
// import '../main.dart';
// import '../utils/Colors.dart';
// import '../utils/Common.dart';
// import '../utils/Extensions/app_common.dart';

// class RideListScreen extends StatefulWidget {
//   @override
//   RideListScreenState createState() => RideListScreenState();
// }

// class RideListScreenState extends State<RideListScreen> {
//   int currentPage = 1;
//   int totalPage = 1;
//   List<String> riderStatus = [COMPLETED, CANCELED];

//   @override
//   void initState() {
//     super.initState();
//     init();
//   }

//   void init() async {
//     //
//   }

//   @override
//   void setState(fn) {
//     if (mounted) super.setState(fn);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return DefaultTabController(
//       length: riderStatus.length,
//       child: Scaffold(
//         appBar: AppBar(
//           title: Text(language.rides, style: boldTextStyle(color: appTextPrimaryColorWhite)),
//         ),
//         body: Column(children: [
//           Container(
//             height: 40,
//             margin: EdgeInsets.only(right: 16, left: 16, top: 16),
//             decoration: BoxDecoration(color: Colors.transparent, border: Border.all(color: dividerColor), borderRadius: radius(defaultRadius + 2)),
//             child: TabBar(
//               dividerHeight: 0,
//               padding: EdgeInsets.all(2),
//               indicator: BoxDecoration(borderRadius: radius(), color: primaryColor),
//               labelColor: Colors.white,
//               unselectedLabelColor: primaryColor,
//               indicatorSize: TabBarIndicatorSize.tab,
//               labelStyle: boldTextStyle(color: Colors.white, size: 14),
//               tabs: riderStatus.map((e) {
//                 return Tab(
//                   child: Text(changeStatusText(e)),
//                 );
//               }).toList(),
//             ),
//           ),
//           Expanded(
//             child: TabBarView(
//               children: riderStatus.map((e) {
//                 return CreateTabScreen(status: e);
//               }).toList(),
//             ),
//           ),
//         ]),
//       ),
//     );
//   }
// }

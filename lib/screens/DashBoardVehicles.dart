// import 'dart:developer';

// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:taxi_booking/main.dart';
// import 'package:taxi_booking/screens/DashBoardScreen.dart';
// import 'package:taxi_booking/utils/Colors.dart';
// import 'package:taxi_booking/utils/Common.dart';
// import 'package:taxi_booking/utils/Constants.dart';
// import 'package:taxi_booking/utils/Extensions/app_common.dart';
// import 'package:taxi_booking/utils/Extensions/dataTypeExtensions.dart';

// class DashboardVehicles extends StatefulWidget {
//   DashboardVehicles({super.key});

//   @override
//   State<DashboardVehicles> createState() => _DashboardVehiclesState();
// }

// class _DashboardVehiclesState extends State<DashboardVehicles> {
//   final List<Map<String, String>> vehicleOptionsEN = [
//     {
//       "image": "assets/images/Bicycle.png",
//       "label": "Bicycle",
//     },
//     {
//       "image": "assets/images/2_wheeler.png",
//       "label": "2-Wheeler",
//     },
//     {
//       "image": "assets/images/3_wheeler.png",
//       "label": "3-Wheeler",
//     },
//     {
//       "image": "assets/images/4_wheeler1.png",
//       "label": "4-Wheeler",
//     },
//   ];

//   String selectedLanguageCode = 'en';
//   String sourceLocationTitle = ''; // Initialize sourceLocationTitle
//   LatLng? sourceLocation; // To store the current location

//   @override
//   void initState() {
//     super.initState();
//     // Fetch current location after widget is built
//     afterBuildCreated(() {
//       getCurrentUserLocation();
//     });
//   }

//   Future<void> getCurrentUserLocation() async {
//     // Check location permission
//     LocationPermission permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied ||
//         permission == LocationPermission.deniedForever) {
//       permission = await Geolocator.requestPermission();
//       if (permission == LocationPermission.denied ||
//           permission == LocationPermission.deniedForever) {
//         // Redirect to a permission screen or show a message
//         toast("Location permission denied. Please enable location services.");
//         return;
//       }
//     }

//     try {
//       // Get current position
//       final geoPosition = await Geolocator.getCurrentPosition(
//         timeLimit: Duration(seconds: 30),
//         desiredAccuracy: LocationAccuracy.high,
//       );

//       sourceLocation = LatLng(geoPosition.latitude, geoPosition.longitude);

//       // Get placemark from coordinates
//       List<Placemark>? placemarks = await placemarkFromCoordinates(
//         geoPosition.latitude,
//         geoPosition.longitude,
//       );

//       // Set country in shared preferences
//       sharedPref.setString(COUNTRY,
//           placemarks[0].isoCountryCode!.validate(value: defaultCountry));

//       Placemark place = placemarks[0];
//       if (place != null) {
//         sourceLocationTitle =
//             "${place.name != null ? place.name : place.subThoroughfare}, ${place.subLocality}, ${place.locality}, ${place.administrativeArea} ${place.postalCode}, ${place.country}";
//       }

//       setState(() {});
//     } catch (e) {
//       log("Error fetching location: $e");
//       toast("Unable to fetch location. Please try again.");
//     }
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     setState(() {});
//   }

//   @override
//   Widget build(BuildContext context) {
//     double screenWidth = MediaQuery.of(context).size.width;
//     DateTime? lastPressed;

//     return WillPopScope(
//       onWillPop: () async {
//         final now = DateTime.now();

//         if (lastPressed == null ||
//             now.difference(lastPressed!) > Duration(seconds: 2)) {
//           setState(() {
//             lastPressed = now;
//           });
//           Fluttertoast.showToast(
//             msg: "Press again to exit",
//             toastLength: Toast.LENGTH_SHORT,
//             gravity: ToastGravity.BOTTOM,
//           );
//           return false;
//         }
//         return true;
//       },
//       child: Scaffold(
//         backgroundColor: white,
//         body: Column(
//           children: [
//             Container(
//               height: MediaQuery.of(context).size.height * 0.15,
//               color: white,
//               child: Stack(
//                 children: [
//                   Container(
//                     width: double.infinity,
//                     height: MediaQuery.of(context).size.height * 0.08,
//                     decoration: BoxDecoration(
//                       color: primaryColor,
//                     ),
//                   ),
//                   Positioned(
//                     left: 0,
//                     right: 0,
//                     top: MediaQuery.of(context).size.height * 0.05,
//                     child: GestureDetector(
//                       onTap: () {
//                         launchScreen(context, DashBoardScreen());
//                       },
//                       child: Container(
//                         padding: EdgeInsets.symmetric(
//                             horizontal:
//                                 MediaQuery.of(context).size.width * 0.02,
//                             vertical:
//                                 MediaQuery.of(context).size.height * 0.01),
//                         margin: EdgeInsets.symmetric(
//                             horizontal:
//                                 MediaQuery.of(context).size.height * 0.02),
//                         decoration: BoxDecoration(
//                           color: borderColor,
//                           borderRadius: BorderRadius.circular(15),
//                         ),
//                         child: Row(
//                           children: [
//                             Icon(Icons.location_pin),
//                             SizedBox(
//                               width: 5,
//                             ),
//                             Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   'Pick Up From',
//                                   textAlign: TextAlign.left,
//                                   style: TextStyle(
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                   maxLines: 1,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                                 SizedBox(
//                                   width:
//                                       MediaQuery.of(context).size.width * 0.7,
//                                   child: Text(
//                                     sourceLocationTitle.isNotEmpty
//                                         ? sourceLocationTitle
//                                         : '',
//                                     textAlign: TextAlign.left,
//                                     style: TextStyle(
//                                       fontSize: 14,
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: Padding(
//                 padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     SizedBox(height: 40),
//                     Expanded(
//                       child: GridView.builder(
//                         physics: NeverScrollableScrollPhysics(),
//                         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                           crossAxisCount: 2,
//                           crossAxisSpacing:
//                               MediaQuery.of(context).size.width * 0.03,
//                           mainAxisSpacing:
//                               MediaQuery.of(context).size.height * 0.015,
//                           childAspectRatio: 1.1,
//                         ),
//                         itemCount: vehicleOptionsEN.length,
//                         itemBuilder: (context, index) {
//                           return vehicleCard(
//                             context,
//                             vehicleOptionsEN[index]["image"]!,
//                             vehicleOptionsEN[index]["label"]!,
//                             () {
//                               launchScreen(context, DashBoardScreen());
//                             },
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget vehicleCard(BuildContext context, String imagePath, String label,
//       VoidCallback onTap) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         decoration: BoxDecoration(
//           color: const Color.fromARGB(255, 251, 253, 251),
//           borderRadius: BorderRadius.circular(10),
//           boxShadow: [
//             BoxShadow(
//               color: primaryColor.withAlpha(100),
//               offset: Offset(-1.5, 2),
//               blurRadius: 1,
//               spreadRadius: 0.3,
//             ),
//           ],
//         ),
//         child: Stack(
//           children: [
//             Positioned(
//               bottom: 0,
//               right: 0,
//               child: ClipRRect(
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
//                 child: Image.asset(
//                   imagePath,
//                   height: MediaQuery.of(context).size.height * 0.1,
//                   width: MediaQuery.of(context).size.width * 0.3,
//                   fit: BoxFit.contain,
//                 ),
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
//               child: Align(
//                 alignment: Alignment.topLeft,
//                 child: Text(
//                   label,
//                   textAlign: TextAlign.end,
//                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:taxi_booking/screens/DashBoardScreen.dart';
import 'package:taxi_booking/utils/Colors.dart';
import 'package:taxi_booking/utils/Extensions/app_common.dart';

class DashboardVehicles extends StatefulWidget {
  const DashboardVehicles({Key? key}) : super(key: key);

  @override
  State<DashboardVehicles> createState() => _DashboardVehiclesState();
}

class _DashboardVehiclesState extends State<DashboardVehicles>
    with TickerProviderStateMixin {
  String sourceLocationTitle = '';
  LatLng? sourceLocation;

  late AnimationController _controller;
  late Animation<double> _headerHeight;
  late Animation<double> _logoX;
  late Animation<double> _logoY;
  late Animation<double> _redOpacity;
  late Animation<double> _logoSize;
  late Animation<Color?> _logoColor;
  late Animation<BorderRadius?> _borderRadiusAnim;

  double expandedHeaderHeight = 0.35;
  double collapsedHeaderHeight = 0.45;

  final List<Map<String, String>> vehicleOptionsEN = [
    {"image": "assets/images/Bicycle.png", "label": "Bicycle"},
    {"image": "assets/images/2_wheeler.png", "label": "2-Wheeler"},
    {"image": "assets/images/3_wheeler.png", "label": "3-Wheeler"},
    {"image": "assets/images/4_wheeler1.png", "label": "4-Wheeler"},
  ];

  @override
  void initState() {
    super.initState();

    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 3));

    _headerHeight = Tween<double>(
            begin: expandedHeaderHeight, end: collapsedHeaderHeight)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _logoX = Tween<double>(begin: 0.0, end: -1.0)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _logoY = Tween<double>(begin: 0.0, end: -1.0)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _redOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(_controller);

    _logoSize = Tween<double>(begin: 120.0, end: 40.0)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Logo color animation (white → primaryColor)
    _logoColor = ColorTween(begin: Colors.white, end: primaryColor)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Border radius animation (20 → 0)
    _borderRadiusAnim = BorderRadiusTween(
      begin: const BorderRadius.only(
        bottomLeft: Radius.circular(70),
        bottomRight: Radius.circular(70),
      ), // start with radius
      end: BorderRadius.zero, // end with no radius
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _getCurrentUserLocation();
  }

  Future<void> _getCurrentUserLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        Fluttertoast.showToast(msg: "Location permission denied");
        return;
      }
    }

    try {
      final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      sourceLocation = LatLng(pos.latitude, pos.longitude);

      List<Placemark> placemarks =
          await placemarkFromCoordinates(pos.latitude, pos.longitude);

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        sourceLocationTitle =
            "${place.name ?? ''}, ${place.locality ?? ''}, ${place.administrativeArea ?? ''}";
      }

      setState(() {});
      _controller.forward(); // Start animation after location load
    } catch (e) {
      log("Location Error: $e");
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double h = MediaQuery.of(context).size.height;

    return Scaffold(
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Stack(
            children: [
              Column(
                children: [
                  // HEADER AREA
                  ClipRRect(
                    borderRadius: _borderRadiusAnim.value ?? BorderRadius.zero,
                    child: Container(
                      height: _headerHeight.value * h,
                      child: Stack(
                        children: [
                          if (sourceLocation != null)
                            Positioned.fill(
                              child: GoogleMap(
                                initialCameraPosition: CameraPosition(
                                  target: sourceLocation!,
                                  zoom: 14.5,
                                ),
                                myLocationEnabled: true,
                              ),
                            ),
                          // Red background
                          Opacity(
                            opacity: _redOpacity.value,
                            child: Container(
                              color: primaryColor,
                              width: double.infinity,
                            ),
                          ),
                          // Animated Logo with color transition
                          Align(
                            alignment: Alignment(_logoX.value, _logoY.value),
                            child: ColorFiltered(
                              colorFilter: ColorFilter.mode(
                                  _logoColor.value ?? Colors.white,
                                  BlendMode.srcIn),
                              child: Image.asset(
                                "assets/images/logo.png",
                                height: _logoSize.value,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // CONTENT AREA
                  Expanded(
                    child: Container(
                      color: backgroundColor,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 40),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Available Vehicles",
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 150,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: vehicleOptionsEN.length,
                                itemBuilder: (context, index) {
                                  return vehicleCard(
                                    context,
                                    vehicleOptionsEN[index]["image"]!,
                                    vehicleOptionsEN[index]["label"]!,
                                    () {
                                      launchScreen(context, DashBoardScreen());
                                    },
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text("Announcements",
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            SizedBox(
                              height: 100,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: 3,
                                itemBuilder: (context, index) => Container(
                                  margin: const EdgeInsets.only(right: 10),
                                  width: 150,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // FLOATING PICKUP WIDGET
              Positioned(
                left: 0,
                right: 0,
                top: (_headerHeight.value * h) - 30,
                child: GestureDetector(
                  onTap: () {
                    launchScreen(context, DashBoardScreen());
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: MediaQuery.of(context).size.width * 0.02,
                        vertical: MediaQuery.of(context).size.height * 0.01),
                    margin: EdgeInsets.symmetric(
                        horizontal: MediaQuery.of(context).size.height * 0.02),
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.location_pin),
                        SizedBox(
                          width: 5,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pick Up From',
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.7,
                              child: Text(
                                sourceLocationTitle.isNotEmpty
                                    ? sourceLocationTitle
                                    : '',
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget vehicleCard(BuildContext context, String imagePath, String label,
      VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        height: 150,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 251, 253, 251),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(imagePath, height: 50, fit: BoxFit.contain),
            const SizedBox(height: 8),
            Text(label,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

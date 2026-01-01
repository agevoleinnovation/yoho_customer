import 'dart:async';
import 'dart:developer' as logPrint;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:html/parser.dart' as parser;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taxi_booking/helper/media_query_helper.dart';
import 'package:taxi_booking/screens/DashBoardScreen.dart';
import 'package:taxi_booking/utils/Colors.dart';
import 'package:taxi_booking/utils/Constants.dart';
import 'package:taxi_booking/utils/Extensions/app_common.dart';
import 'package:video_player/video_player.dart';
import 'package:shimmer/shimmer.dart';

class DashboardVehicles extends StatefulWidget {
  const DashboardVehicles({Key? key}) : super(key: key);

  @override
  State<DashboardVehicles> createState() => _DashboardVehiclesState();
}

class _DashboardVehiclesState extends State<DashboardVehicles>
    with TickerProviderStateMixin {
  String sourceLocationTitle = '';
  // LatLng? sourceLocation;
  late SharedPreferences sharedPref;
  // GoogleMapController? mapController;
  double cameraZoom = 17.0, cameraTilt = 0;
  double cameraBearing = 30;
  // List<Marker> markers = [];
  // Set<Polyline> _polyLines = {};

  late AnimationController _splashController;
  late Animation<double> _splashSlide;
  late Animation<double> _coverFade;

  late VideoPlayerController _videoController;

  bool showVideoSplash = false; // 🔹 default false
  bool isFirstTime = false;
  late Future<List<String>> announcementsFuture;

  final List<Map<String, String>> vehicleOptionsEN = [
    {"image": "assets/images/Bicycle.png", "label": "Bicycle"},
    {"image": "assets/images/2_wheeler.png", "label": "2 Wheeler"},
    {"image": "assets/images/3_wheeler.png", "label": "3 Wheeler"},
    {"image": "assets/images/4_wheeler1.png", "label": "Truck"},
  ];

  Future<List<String>> fetchAnnouncements() async {
    // Example: if you know there are 5 images
    int totalImages = 2;

    return List.generate(
      totalImages,
      (index) =>
          "https://yohocore.brightindiaglobal.com/images/app_announcement/${index + 1}.jpeg",
    );
  }

  @override
  void initState() {
    super.initState();
    _initPrefsAndSetup();
    announcementsFuture = fetchAnnouncements();
  }

  Future<void> _initPrefsAndSetup() async {
    sharedPref = await SharedPreferences.getInstance();
    isFirstTime = sharedPref.getBool("IS_FIRST_DASHBOARD_ANIM") ?? true;
    logPrint.log('message$isFirstTime');

    if (isFirstTime) {
      /// Only first time → play animation
      showVideoSplash = true;
      logPrint.log('message$isFirstTime');
      sharedPref.setBool("IS_FIRST_DASHBOARD_ANIM", false);

      _splashController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 500),
      );

      _splashSlide = Tween<double>(begin: -1, end: -2.5).animate(
        CurvedAnimation(parent: _splashController, curve: Curves.easeInOut),
      );

      _coverFade = Tween<double>(begin: 1.0, end: 0.0).animate(
        CurvedAnimation(parent: _splashController, curve: Curves.easeInOut),
      );

      _videoController = VideoPlayerController.asset("assets/videos/splash.mp4")
        ..initialize().then((_) {
          setState(() {});
          _videoController.play();
        });

      _videoController.addListener(() {
        if (_videoController.value.position >=
                _videoController.value.duration &&
            showVideoSplash) {
          _videoController.pause();
          _splashController.forward().then((_) {
            setState(() => showVideoSplash = false);
          });
        }
      });
    }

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

      // sourceLocation = LatLng(pos.latitude, pos.longitude);

      List<Placemark> placemarks =
          await placemarkFromCoordinates(pos.latitude, pos.longitude);

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        sourceLocationTitle =
            "${place.name != null ? place.name : place.subThoroughfare}, ${place.subLocality}, ${place.locality}, ${place.administrativeArea} ${place.postalCode}, ${place.country}";
      }

      setState(() {});
    } catch (e) {
      log("Location Error: $e");
    }
  }

  @override
  void dispose() {
    if (isFirstTime) {
      _splashController.dispose();
      _videoController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double h = MediaQueryHelper.screenHeight(context);
    double w = MediaQueryHelper.screenWidth(context);

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      // systemNavigationBarDividerColor: primaryColor,
    ));

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // if (sourceLocation != null)
          //   Container(
          //     decoration: BoxDecoration(
          //       border: Border(
          //         top: BorderSide(
          //           color: primaryColor,
          //           width: 3,
          //         ),
          //       ),
          //     ),
          //     child: GoogleMap(
          //       onMapCreated: (controller) {
          //         mapController = controller;
          //       },
          //       compassEnabled: false,
          //       myLocationButtonEnabled: false,
          //       myLocationEnabled: true,
          //       mapToolbarEnabled: false,
          //       zoomControlsEnabled: false,
          //       mapType: MapType.normal,
          //       markers: markers.toSet(),
          //       polylines: _polyLines,
          //       initialCameraPosition: CameraPosition(
          //         target: sourceLocation!,
          //         zoom: cameraZoom,
          //         tilt: cameraTilt,
          //         bearing: cameraBearing,
          //       ),
          //     ),
          //   ),

          /// Cover fade (only if animating)
          if (isFirstTime)
            AnimatedBuilder(
              animation: _coverFade,
              builder: (context, _) {
                return IgnorePointer(
                  ignoring: _coverFade.value == 0,
                  child: Opacity(
                    opacity: _coverFade.value,
                    child: Container(color: backgroundColor),
                  ),
                );
              },
            ),

          Container(
            color: backgroundColor,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      top: MediaQueryHelper.screenHeight(context) * 0.025,
                      left: h * 0.02,
                    ),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Image.asset(
                        "assets/images/red-logo.png",
                        height: w * 0.15,
                      ),
                    ),
                  ),
                  SizedBox(height: h * 0.04),
                  GestureDetector(
                    onTap: () {
                      launchScreen(context, DashBoardScreen());
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: w * 0.02,
                        vertical: h * 0.01,
                      ),
                      margin: EdgeInsets.symmetric(horizontal: h * 0.02),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Color(0xFF7B7A7A),
                          width: 0.5,
                        ),
                        color: white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 30,
                            color: Color(0xFF01C811),
                          ),
                          SizedBox(width: w * 0.02),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Pick up From',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(
                                width: w * 0.7,
                                child: Text(
                                  sourceLocationTitle,
                                  style: const TextStyle(fontSize: 11.5),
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
                  Container(
                    color: backgroundColor,
                    // padding: EdgeInsets.symmetric(vertical: h * 0.02),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: w * 0.04),
                          child: SizedBox(
                            height: h * 0.16,
                            child: GridView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,
                                childAspectRatio: 0.8,
                                crossAxisSpacing: w * 0.015,
                              ),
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
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: h * 0.01),
                            FutureBuilder<List<String>>(
                              future: announcementsFuture,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  // Show shimmer for whole section while fetching
                                  return Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: w * 0.04),
                                    child: Shimmer.fromColors(
                                      baseColor: Colors.grey[300]!,
                                      highlightColor: Colors.grey[100]!,
                                      child: Container(
                                        height: h * 0.15,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300],
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                  );
                                } else if (snapshot.hasError ||
                                    !snapshot.hasData ||
                                    snapshot.data!.isEmpty) {
                                  return const SizedBox
                                      .shrink(); // Hide section if no images
                                }

                                final announcements = snapshot.data!;

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: w * 0.04),
                                      child: const Text(
                                        "Offers & announcement",
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: h * 0.005),
                                    SizedBox(
                                      height: h * 0.2,
                                      child: ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: announcements.length,
                                        itemBuilder: (context, index) {
                                          return Container(
                                            margin: EdgeInsets.only(
                                              left: (index == 0) ? w * 0.04 : 0,
                                              right: (index ==
                                                      announcements.length - 1)
                                                  ? w * 0.04
                                                  : w * 0.02,
                                            ),
                                            width: w * 0.8,
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: Color(0xFF7B7A7A),
                                                width: 0.5,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              child: Image.network(
                                                announcements[index],
                                                fit: BoxFit.cover,
                                                loadingBuilder: (context, child,
                                                    loadingProgress) {
                                                  if (loadingProgress == null)
                                                    return child;
                                                  return Shimmer.fromColors(
                                                    baseColor:
                                                        Colors.grey[300]!,
                                                    highlightColor:
                                                        Colors.grey[100]!,
                                                    child: Container(
                                                        color:
                                                            Colors.grey[300]),
                                                  );
                                                },
                                                errorBuilder: (context, error,
                                                    stackTrace) {
                                                  return Container();
                                                },
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            SizedBox(height: h * 0.05),
                            Padding(
                              padding:
                                  EdgeInsets.symmetric(horizontal: w * 0.04),
                              child: Center(
                                child: Column(
                                  children: [
                                    // Image.asset(
                                    //   'assets/images/red-logo.png',
                                    //   fit: BoxFit.contain,
                                    //   height: h * 0.08,
                                    //   color: Color(0xFFB5B5B5),
                                    // ),
                                    // Text(
                                    //   "Proudly developed in Surat and made for Surties",
                                    //   textAlign: TextAlign.center,
                                    //   style: TextStyle(
                                    //     fontSize: 12.5,
                                    //     color: Color(0xFFB5B5B5),
                                    //     fontWeight: FontWeight.normal,
                                    //   ),
                                    // ),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        "Delivery?\nAb aur bhi simple hai!",
                                        textAlign: TextAlign.left,
                                        style: TextStyle(
                                          fontSize: 30,
                                          color: Color(0xFF7B7A7A),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// Video splash (first time only)
          if (showVideoSplash)
            AnimatedBuilder(
              animation: _splashController,
              builder: (context, child) {
                return Align(
                  alignment: Alignment(-5, _splashSlide.value),
                  child: Container(
                    height: w * 0.56,
                    width: w,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                    child: _videoController.value.isInitialized
                        ? ClipRRect(
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(40),
                              bottomRight: Radius.circular(40),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: w * 0.2,
                                horizontal: w * 0.3,
                              ),
                              child: SizedBox(
                                child: VideoPlayer(_videoController),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                );
              },
            ),

          /// Bottom content
          /// Pickup box
        ],
      ),
    );
  }

  Widget vehicleCard(BuildContext context, String imagePath, String label,
      VoidCallback onTap) {
    double w = MediaQueryHelper.screenWidth(context);
    double h = MediaQueryHelper.screenHeight(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Color(0xFF7B7A7A),
            width: 0.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const Spacer(),
            Image.asset(imagePath, height: w * 0.08, fit: BoxFit.contain),
            const Spacer(),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(height: h * 0.01),
          ],
        ),
      ),
    );
  }
}

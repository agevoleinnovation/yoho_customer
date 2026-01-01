//SearchLocationComponent.dart
import 'package:country_code_picker/country_code_picker.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:taxi_booking/languageConfiguration/LanguageDefaultJson.dart';
import 'package:taxi_booking/utils/Extensions/app_textfield.dart';
import 'package:taxi_booking/utils/Extensions/dataTypeExtensions.dart';
import '../main.dart';
import '../model/PlaceSearchAutoCompleteModel.dart';
import '../model/ServiceModel.dart';
import '../network/RestApis.dart';
import '../screens/GoogleMapScreen.dart';
import '../screens/NewEstimateRideListWidget.dart';
import '../utils/Colors.dart';
import '../utils/Common.dart';
import '../utils/Constants.dart';
import '../utils/Extensions/AppButtonWidget.dart';
import '../utils/Extensions/app_common.dart';

class SearchLocationComponent extends StatefulWidget {
  final String title;

  SearchLocationComponent({required this.title});

  @override
  SearchLocationComponentState createState() => SearchLocationComponentState();
}

class SearchLocationComponentState extends State<SearchLocationComponent> {
  TextEditingController sourceLocation = TextEditingController();
  TextEditingController destinationLocation = TextEditingController();

  FocusNode sourceFocus = FocusNode();
  FocusNode desFocus = FocusNode();
  List<TextEditingController> multipleDropPoints = [];
  var multiDropLatLng = {};
  List<FocusNode> multipleDropPointsFocus = [];
  int multiDropFieldPosition = 0;
  String mLocation = "";
  bool isDone = true;
  bool isPickup = true;
  bool isDrop = false;
  double? totalAmount;

  List<ServiceList> list = [];
  List<Suggestion> listAddress = [];

  TextEditingController pickupNameController = TextEditingController();
  TextEditingController pickupPhoneController = TextEditingController();
  TextEditingController dropNameController = TextEditingController();
  TextEditingController dropPhoneController = TextEditingController();

  String pickupCountryCode = defaultCountryCode;
  String dropCountryCode = defaultCountryCode;

  @override
  void initState() {
    super.initState();
    init();
  }

  void init() async {
    sourceLocation.text = widget.title;
    await getServices().then((value) {
      list.addAll(value.data!);
      setState(() {});
    });

    sourceFocus.addListener(() {
      sourceLocation.selection =
          TextSelection.collapsed(offset: sourceLocation.text.length);
      if (sourceFocus.hasFocus) sourceLocation.clear();
    });

    desFocus.addListener(() {
      if (desFocus.hasFocus) {
        if (mLocation.isNotEmpty) {
          sourceLocation.text = mLocation;
          sourceLocation.selection =
              TextSelection.collapsed(offset: sourceLocation.text.length);
        } else {
          sourceLocation.text = widget.title;
          sourceLocation.selection =
              TextSelection.collapsed(offset: sourceLocation.text.length);
        }
      }
    });
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  Widget detailsBottomSheet(bool isPickup) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(isPickup ? 'PickUp Details' : 'Drop Details',
                    style: boldTextStyle()),
              ),
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: Icon(Icons.close),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: AppTextField(
              controller: isPickup ? pickupNameController : dropNameController,
              autoFocus: false,
              isValidationRequired: false,
              textFieldType: TextFieldType.NAME,
              keyboardType: TextInputType.name,
              errorThisFieldRequired: language.thisFieldRequired,
              decoration: inputDecoration(context, label: language.enterName),
            ),
          ),
          SizedBox(height: 16),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: AppTextField(
              controller:
                  isPickup ? pickupPhoneController : dropPhoneController,
              autoFocus: false,
              isValidationRequired: false,
              textFieldType: TextFieldType.PHONE,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              errorThisFieldRequired: language.thisFieldRequired,
              decoration: inputDecoration(
                context,
                label: language.enterContactNumber,
                prefixIcon: IntrinsicHeight(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CountryCodePicker(
                        padding: EdgeInsets.zero,
                        initialSelection:
                            isPickup ? pickupCountryCode : dropCountryCode,
                        showCountryOnly: false,
                        dialogSize: Size(MediaQuery.of(context).size.width - 60,
                            MediaQuery.of(context).size.height * 0.6),
                        showFlag: true,
                        showFlagDialog: true,
                        showOnlyCountryWhenClosed: false,
                        alignLeft: false,
                        textStyle: primaryTextStyle(),
                        dialogBackgroundColor: Theme.of(context).cardColor,
                        barrierColor: Colors.black12,
                        dialogTextStyle: primaryTextStyle(),
                        searchDecoration: InputDecoration(
                          focusColor: primaryColor,
                          iconColor: Theme.of(context).dividerColor,
                          enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                  color: Theme.of(context).dividerColor)),
                          focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: primaryColor)),
                        ),
                        searchStyle: primaryTextStyle(),
                        onInit: (c) {
                          if (isPickup) {
                            pickupCountryCode = c!.dialCode!;
                          } else {
                            dropCountryCode = c!.dialCode!;
                          }
                        },
                        onChanged: (c) {
                          if (isPickup) {
                            pickupCountryCode = c.dialCode!;
                          } else {
                            dropCountryCode = c.dialCode!;
                          }
                        },
                      ),
                      VerticalDivider(color: Colors.grey.withOpacity(0.5)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: AppButtonWidget(
              width: MediaQuery.of(context).size.width,
              text: language.done,
              textStyle: boldTextStyle(color: Colors.white),
              color: primaryColor,
              onTap: () {
                String name = isPickup
                    ? pickupNameController.text
                    : dropNameController.text;
                String phone = isPickup
                    ? pickupPhoneController.text
                    : dropPhoneController.text;
                if (name.isEmpty) {
                  toast(language.nameFieldIsRequired);
                  return;
                } else if (phone.isEmpty) {
                  toast(language.phoneNumberIsRequired);
                  return;
                }
                Navigator.pop(context);
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        // resizeToAvoidBottomInset: true,
        backgroundColor: backgroundColor,
        body: SingleChildScrollView(
          child: Padding(
            padding: MediaQuery.of(context).viewInsets,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.all(16),
                      width: MediaQuery.of(context).size.width,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(defaultRadius),
                        color: backgroundColor,
                        // boxShadow: [
                        //   BoxShadow(
                        //     offset: Offset(0, 3),
                        //     color: grey.withAlpha(120),
                        //     spreadRadius: 0.2,
                        //     blurRadius: 6,
                        //   ),
                        //   BoxShadow(
                        //     offset: Offset(0, -2),
                        //     color: white,
                        //     spreadRadius: 0.2,
                        //     blurRadius: 3,
                        //   ),
                        // ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 16, left: 0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                  child: Icon(
                                    Icons.arrow_back_rounded,
                                    color: black,
                                    size: 22,
                                  ),
                                ),
                                SizedBox(
                                  width: 16,
                                ),
                                Text(
                                  'Select Drop Location',
                                  style: primaryTextStyle(
                                    color: black,
                                    weight: FontWeight.w500,
                                    size: 20,
                                  ),
                                )
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 16,
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Column(
                              //   children: [
                              //     Icon(
                              //       Icons.circle,
                              //       size: 10,
                              //       color: lightGreen,
                              //     ),
                              //     SizedBox(
                              //       height: 2,
                              //     ),
                              //     DottedLine(
                              //       direction: Axis.vertical,
                              //       lineLength: 46,
                              //       lineThickness: 1,
                              //       dashLength: 1.5,
                              //       dashColor: grey,
                              //     ),
                              //     SizedBox(
                              //       height: 2,
                              //     ),
                              //     Icon(
                              //       Icons.location_on_sharp,
                              //       size: 15,
                              //       color: primaryColor,
                              //     ),

                              //     // StepsIndicator(
                              //     //   selectedStep: multipleDropPoints.isEmpty
                              //     //       ? 1
                              //     //       : multipleDropPoints.length + 1,
                              //     //   nbSteps: multipleDropPoints.isEmpty
                              //     //       ? 2
                              //     //       : multipleDropPoints.length + 2,
                              //     //   selectedStepColorOut: grey,
                              //     //   selectedStepColorIn: Colors.white,
                              //     //   doneStepColor: grey,
                              //     //   doneLineColor: grey,
                              //     //   undoneLineColor: grey,
                              //     //   isHorizontal: false,
                              //     //   lineLength: 46,
                              //     //   doneStepSize: 15,
                              //     //   unselectedStepSize: 15,
                              //     //   selectedStepSize: 15,
                              //     //   selectedStepBorderSize: 1,
                              //     //   doneStepWidget: Container(
                              //     //     child: Icon(
                              //     //       Icons.circle_rounded,
                              //     //       color: Colors.green,
                              //     //       size: 12,
                              //     //     ),
                              //     //   ),
                              //     //   selectedStepWidget: Container(
                              //     //     child: Icon(
                              //     //       Icons.location_on,
                              //     //       color: Colors.red,
                              //     //       size: 16,
                              //     //     ),
                              //     //   ),
                              //     //   lineLengthCustomStep: [],
                              //     //   enableLineAnimation: true,
                              //     //   enableStepAnimation: true,
                              //     // ),
                              //   ],
                              // ),
                              // SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextFormField(
                                      controller: sourceLocation,
                                      focusNode: sourceFocus,
                                      style: primaryTextStyle(size: 14),
                                      decoration: searchInputDecoration(
                                          hint: language.currentLocation),
                                      onTap: () {
                                        isPickup = false;
                                        multiDropFieldPosition = 0;
                                        setState(() {});
                                      },
                                      onChanged: (val) {
                                        if (val.isNotEmpty) {
                                          isPickup = true;
                                          if (val.length < 3) {
                                            isDone = false;
                                            listAddress.clear();
                                            setState(() {});
                                          } else {
                                            searchAddressRequest(search: val)
                                                .then((value) {
                                              isDone = true;
                                              listAddress = value.suggestions!;
                                              setState(() {});
                                            }).catchError((error) {
                                              log(error);
                                            });
                                          }
                                        } else {
                                          isPickup = false;
                                          setState(() {});
                                        }
                                      },
                                    ),
                                    if (multipleDropPoints.isEmpty)
                                      Column(
                                        children: [
                                          SizedBox(height: 16),
                                          TextFormField(
                                            controller: destinationLocation,
                                            focusNode: desFocus,
                                            autofocus: true,
                                            decoration: searchInputDecoration(
                                                hint: language
                                                    .destinationLocation),
                                            onTap: () {
                                              isDrop = false;
                                              multiDropFieldPosition = 1;
                                              setState(() {});
                                            },
                                            onChanged: (val) {
                                              if (val.isNotEmpty) {
                                                isDrop = true;
                                                if (val.length < 3) {
                                                  listAddress.clear();
                                                  setState(() {});
                                                } else {
                                                  searchAddressRequest(
                                                          search: val)
                                                      .then((value) {
                                                    listAddress =
                                                        value.suggestions!;
                                                    setState(() {});
                                                  }).catchError((error) {
                                                    log(error);
                                                  });
                                                }
                                              } else {
                                                isDrop = false;
                                                setState(() {});
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    if (multipleDropPoints.isNotEmpty)
                                      reorderedView(),
                                  ],
                                ),
                              ),
                              SizedBox(width: 4),
                            ],
                          )
                        ],
                      ),
                    ),
                    if (appStore.isMultiDrop != null &&
                        appStore.isMultiDrop == "1")
                      TextButton(
                          onPressed: () {
                            if (multipleDropPoints.isEmpty) {
                              hideKeyboard(context);
                              multipleDropPoints = [
                                TextEditingController(),
                                TextEditingController()
                              ];
                              multipleDropPointsFocus = [
                                FocusNode(),
                                FocusNode()
                              ];
                            } else {
                              multipleDropPoints.add(TextEditingController());
                              multipleDropPointsFocus.add(FocusNode());
                            }
                            setState(() {});
                          },
                          child: Text(
                            language.addDropPoint,
                            style: primaryTextStyle(),
                          )),
                    if (listAddress.isNotEmpty) SizedBox(height: 16),
                    ListView.builder(
                      controller: ScrollController(),
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: listAddress.length,
                      itemBuilder: (context, index) {
                        Suggestion mData = listAddress[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            Icons.location_on_outlined,
                            color: primaryColor,
                          ),
                          minLeadingWidth: 16,
                          title: Text(mData.placePrediction!.text!.text ?? "",
                              style: primaryTextStyle()),
                          onTap: () async {
                            await searchAddressRequestPlaceId(
                                    placeId: mData.placePrediction!.placeId)
                                .then((value) async {
                              if (sourceFocus.hasFocus) {
                                isDone = true;
                                mLocation = mData.placePrediction!.text!.text!;
                                sourceLocation.text =
                                    mData.placePrediction!.text!.text!;
                                polylineSource = LatLng(
                                    value.location!.latitude!,
                                    value.location!.longitude!);
                                // Show pickup bottom sheet
                                await showModalBottomSheet(
                                  context: context,
                                  builder: (_) => detailsBottomSheet(true),
                                );
                                desFocus.requestFocus();
                              } else if (desFocus.hasFocus) {
                                polylineDestination = LatLng(
                                    value.location!.latitude!,
                                    value.location!.longitude!);
                                destinationLocation.text =
                                    mData.placePrediction!.text!.text!;
                                // Show drop bottom sheet
                                await showModalBottomSheet(
                                  context: context,
                                  builder: (_) => detailsBottomSheet(false),
                                );
                                if (!sourceLocation.text.isEmptyOrNull &&
                                    !destinationLocation.text.isEmptyOrNull) {
                                  await launchScreen(
                                      context,
                                      NewEstimateRideListWidget(
                                          callFrom: "destination_selected",
                                          sourceLatLog: polylineSource,
                                          destinationLatLog:
                                              polylineDestination,
                                          sourceTitle: sourceLocation.text,
                                          destinationTitle:
                                              destinationLocation.text,
                                          otherRiderData: {
                                            "pickUpname": pickupNameController
                                                .text
                                                .trim(),
                                            "pickUpcontact_number":
                                                '${pickupCountryCode}${pickupPhoneController.text.trim()}',
                                            "dropname":
                                                dropNameController.text.trim(),
                                            "dropcontact_number":
                                                '${dropCountryCode}${dropPhoneController.text.trim()}',
                                          }),
                                      pageRouteAnimation:
                                          PageRouteAnimation.SlideBottomTop);
                                  sourceLocation.clear();
                                  destinationLocation.clear();
                                }
                              } else if (multipleDropPoints.isNotEmpty) {
                                multiDropLatLng[multiDropFieldPosition] =
                                    LatLng(value.location!.latitude!,
                                        value.location!.longitude!);
                                multipleDropPoints[multiDropFieldPosition]
                                    .text = mData.placePrediction!.text!.text!;
                                try {
                                  multipleDropPointsFocus[
                                          multiDropFieldPosition + 1]
                                      .requestFocus();
                                } catch (e) {}
                              }
                              listAddress.clear();
                              setState(() {});
                            }).catchError((error) {
                              log(error);
                            });
                          },
                        );
                      },
                    ),
                    SizedBox(height: 16),
                  ],
                ),
              ],
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButtonAnimator: FloatingActionButtonAnimator.noAnimation,
        floatingActionButton: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (multipleDropPoints.isEmpty ||
                (multipleDropPoints.isNotEmpty &&
                    multiDropLatLng.length != multipleDropPoints.length))
              AppButtonWidget(
                zeroRadius: true,
                enableScaleAnimation: false,
                shapeBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                ),
                hoverColor: transparent,
                width: MediaQuery.of(context).size.width,
                onTap: () async {
                  if (sourceFocus.hasFocus) {
                    isDone = true;
                    var selectedPlace = await launchScreen(
                        context, GoogleMapScreen(isDestination: false),
                        pageRouteAnimation: PageRouteAnimation.SlideBottomTop);
                    mLocation = selectedPlace['formatted_address']!;
                    sourceLocation.text = selectedPlace['formatted_address']!;
                    polylineSource = selectedPlace['position'];
                    // Show pickup bottom sheet
                    await showModalBottomSheet(
                      context: context,
                      builder: (_) => detailsBottomSheet(true),
                    );
                    desFocus.requestFocus();
                  } else if (desFocus.hasFocus) {
                    var selectedPlace = await launchScreen(
                        context, GoogleMapScreen(isDestination: true),
                        pageRouteAnimation: PageRouteAnimation.SlideBottomTop);
                    destinationLocation.text =
                        selectedPlace['formatted_address']!;
                    polylineDestination = selectedPlace['position'];
                    // Show drop bottom sheet
                    await showModalBottomSheet(
                      context: context,
                      builder: (_) => detailsBottomSheet(false),
                    );
                    if (sourceLocation.text.isNotEmpty &&
                        destinationLocation.text.isNotEmpty) {
                      await launchScreen(
                          context,
                          NewEstimateRideListWidget(
                              callFrom: "destination_selected",
                              sourceLatLog: polylineSource,
                              destinationLatLog: polylineDestination,
                              sourceTitle: sourceLocation.text,
                              destinationTitle: destinationLocation.text,
                              otherRiderData: {
                                "pickUpname": pickupNameController.text.trim(),
                                "pickUpcontact_number":
                                    '${pickupCountryCode}${pickupPhoneController.text.trim()}',
                                "dropname": dropNameController.text.trim(),
                                "dropcontact_number":
                                    '${dropCountryCode}${dropPhoneController.text.trim()}',
                              }),
                          pageRouteAnimation:
                              PageRouteAnimation.SlideBottomTop);
                      sourceLocation.clear();
                      destinationLocation.clear();
                    } else {
                      sourceFocus.nextFocus();
                    }
                  } else if (multipleDropPoints.isNotEmpty) {
                    int x = multipleDropPointsFocus.indexWhere(
                      (element) => element.hasFocus,
                    );
                    if (x != -1) {
                      var selectedPlace = await launchScreen(
                          context, GoogleMapScreen(isDestination: true),
                          pageRouteAnimation:
                              PageRouteAnimation.SlideBottomTop);
                      multipleDropPoints[x].text =
                          selectedPlace['formatted_address']!;
                      multiDropLatLng[x] = selectedPlace['position'];
                      try {
                        multipleDropPointsFocus[multiDropFieldPosition + 1]
                            .requestFocus();
                      } catch (e) {}
                      setState(() {});
                    }
                  }
                },
                color: white,
                elevation: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.my_location_outlined,
                      color: primaryColor,
                    ),
                    SizedBox(width: 16),
                    Text(language.chooseOnMap,
                        style: primaryTextStyle(color: appBlack)),
                  ],
                ),
              ),
            if (multipleDropPoints.isNotEmpty &&
                multiDropLatLng.length == multipleDropPoints.length)
              AppButtonWidget(
                zeroRadius: true,
                width: MediaQuery.of(context).size.width,
                onTap: () async {
                  if (multipleDropPoints.any(
                    (element) => element.text.trim().isEmpty,
                  )) {
                    return toast(language.required);
                  }
                  if (multipleDropPoints.length != multiDropLatLng.length) {
                    return toast("Select Proper Location required");
                  }
                  var abc = {};
                  polylineDestination =
                      multiDropLatLng[multipleDropPoints.length - 1];
                  destinationLocation.text = multipleDropPoints.last.text;
                  multipleDropPoints.removeLast();
                  for (int i = 0; i < multipleDropPoints.length; i++) {
                    abc[i] = multipleDropPoints[i].text;
                  }
                  multiDropLatLng.remove(multiDropLatLng.keys.toList().last);
                  await launchScreen(
                      context,
                      NewEstimateRideListWidget(
                          callFrom: "394",
                          sourceLatLog: polylineSource,
                          destinationLatLog: polylineDestination,
                          sourceTitle: sourceLocation.text,
                          multiDropObj: multiDropLatLng,
                          multiDropLocationNamesObj: abc,
                          destinationTitle: destinationLocation.text,
                          otherRiderData: {
                            "pickUpname": pickupNameController.text.trim(),
                            "pickUpcontact_number":
                                '${pickupCountryCode}${pickupPhoneController.text.trim()}',
                            "dropname": dropNameController.text.trim(),
                            "dropcontact_number":
                                '${dropCountryCode}${dropPhoneController.text.trim()}',
                          }),
                      pageRouteAnimation: PageRouteAnimation.SlideBottomTop);
                  multiDropLatLng.clear();
                  multipleDropPoints.clear();
                  multipleDropPointsFocus.clear();
                  multiDropFieldPosition = 0;
                  sourceLocation.clear();
                  destinationLocation.clear();
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(language.continueD,
                        style: boldTextStyle(color: Colors.white)),
                  ],
                ),
              ),
          ],
        ));
  }

  Widget reorderedView() {
    return ReorderableListView(
      shrinkWrap: true,
      children: [
        for (int i = 0; i < multipleDropPoints.length; i++)
          Row(
            key: ValueKey("$i"),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  SizedBox(height: 10), // Align with TextField
                ],
              ),
              SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: multipleDropPoints[i],
                      focusNode: multipleDropPointsFocus[i],
                      autofocus: true,
                      decoration: searchInputDecoration(
                          hint: "${language.dropPoint} ${i + 1}"),
                      onTap: () {
                        isDrop = false;
                        multiDropFieldPosition = i + 1;
                        setState(() {});
                      },
                      onChanged: (val) {
                        if (val.isNotEmpty) {
                          isDrop = true;
                          multiDropFieldPosition = i + 1;
                          try {
                            multiDropLatLng.remove(multiDropFieldPosition);
                          } catch (e) {}
                          if (val.length < 3) {
                            listAddress.clear();
                            setState(() {});
                          } else {
                            searchAddressRequest(search: val).then((value) {
                              listAddress = value.suggestions!;
                              setState(() {});
                            }).catchError((error) {
                              log(error);
                            });
                          }
                        } else {
                          isDrop = false;
                          setState(() {});
                        }
                      },
                    ),
                  ],
                ),
              ),
              if (i > 0)
                IconButton(
                  onPressed: () {
                    if (multipleDropPoints.length == 2) {
                      multipleDropPoints.clear();
                      multipleDropPointsFocus.clear();
                      multiDropLatLng.clear();
                    } else {
                      multipleDropPoints.removeAt(i);
                      multipleDropPointsFocus.removeAt(i);
                      multiDropLatLng.remove(i);
                    }
                    setState(() {});
                  },
                  icon: Icon(Icons.remove_circle_outline),
                ),
              IconButton(
                onPressed: () {},
                icon: Icon(Icons.menu),
              ),
            ],
          ),
      ],
      onReorder: (oldIndex, newIndex) {
        setState(() {
          if (newIndex > oldIndex) {
            newIndex -= 1;
          }
          final item = multipleDropPoints.removeAt(oldIndex);
          multipleDropPoints.insert(newIndex, item);
        });
      },
    );
  }
}

// import 'package:dotted_line/dotted_line.dart';
// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:taxi_booking/utils/Extensions/dataTypeExtensions.dart';
// import '../main.dart';
// import '../model/PlaceSearchAutoCompleteModel.dart';
// import '../model/ServiceModel.dart';
// import '../network/RestApis.dart';
// import '../screens/GoogleMapScreen.dart';
// import '../screens/NewEstimateRideListWidget.dart';
// import '../utils/Colors.dart';
// import '../utils/Common.dart';
// import '../utils/Constants.dart';
// import '../utils/Extensions/AppButtonWidget.dart';
// import '../utils/Extensions/app_common.dart';

// class SearchLocationComponent extends StatefulWidget {
//   final String title;

//   SearchLocationComponent({required this.title});

//   @override
//   SearchLocationComponentState createState() => SearchLocationComponentState();
// }

// class SearchLocationComponentState extends State<SearchLocationComponent> {
//   TextEditingController sourceLocation = TextEditingController();
//   TextEditingController destinationLocation = TextEditingController();

//   FocusNode sourceFocus = FocusNode();
//   FocusNode desFocus = FocusNode();
//   List<TextEditingController> multipleDropPoints = [];
//   var multiDropLatLng = {};
//   List<FocusNode> multipleDropPointsFocus = [];
//   int multiDropFieldPosition = 0;
//   String mLocation = "";
//   bool isDone = true;
//   bool isPickup = true;
//   bool isDrop = false;
//   double? totalAmount;

//   List<ServiceList> list = [];
//   List<Suggestion> listAddress = [];

//   @override
//   void initState() {
//     super.initState();
//     init();
//   }

//   void init() async {
//     sourceLocation.text = widget.title;
//     await getServices().then((value) {
//       list.addAll(value.data!);
//       setState(() {});
//     });

//     sourceFocus.addListener(() {
//       sourceLocation.selection =
//           TextSelection.collapsed(offset: sourceLocation.text.length);
//       if (sourceFocus.hasFocus) sourceLocation.clear();
//     });

//     desFocus.addListener(() {
//       if (desFocus.hasFocus) {
//         if (mLocation.isNotEmpty) {
//           sourceLocation.text = mLocation;
//           sourceLocation.selection =
//               TextSelection.collapsed(offset: sourceLocation.text.length);
//         } else {
//           sourceLocation.text = widget.title;
//           sourceLocation.selection =
//               TextSelection.collapsed(offset: sourceLocation.text.length);
//         }
//       }
//     });
//   }

//   @override
//   void setState(fn) {
//     if (mounted) super.setState(fn);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         resizeToAvoidBottomInset: true,
//         backgroundColor: white,
//         body: SingleChildScrollView(
//           child: Padding(
//             padding: MediaQuery.of(context).viewInsets,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Container(
//                       padding: EdgeInsets.all(16),
//                       width: MediaQuery.of(context).size.width,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(defaultRadius),
//                         color: white,
//                         boxShadow: [
//                           BoxShadow(
//                             offset: Offset(0, 3),
//                             color: grey.withAlpha(120),
//                             spreadRadius: 0.2,
//                             blurRadius: 6,
//                           ),
//                           BoxShadow(
//                             offset: Offset(0, -2),
//                             color: white,
//                             spreadRadius: 0.2,
//                             blurRadius: 3,
//                           ),
//                         ],
//                       ),
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Padding(
//                             padding: const EdgeInsets.only(top: 16, left: 0),
//                             child: GestureDetector(
//                               onTap: () {
//                                 Navigator.pop(context);
//                               },
//                               child: Icon(
//                                 Icons.arrow_back_rounded,
//                                 color: black87,
//                                 size: 22,
//                               ),
//                             ),
//                           ),
//                           SizedBox(
//                             height: 16,
//                           ),
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.center,
//                             children: [
//                               Column(
//                                 children: [
//                                   Icon(
//                                     Icons.circle,
//                                     size: 10,
//                                     color: lightGreen,
//                                   ),
//                                   SizedBox(
//                                     height: 2,
//                                   ),
//                                   DottedLine(
//                                     direction: Axis.vertical,
//                                     lineLength: 46,
//                                     lineThickness: 1,
//                                     dashLength: 1.5,
//                                     dashColor: grey,
//                                   ),
//                                   SizedBox(
//                                     height: 2,
//                                   ),
//                                   Icon(
//                                     Icons.location_on_sharp,
//                                     size: 15,
//                                     color: primaryColor,
//                                   ),

//                                   // StepsIndicator(
//                                   //   selectedStep: multipleDropPoints.isEmpty
//                                   //       ? 1
//                                   //       : multipleDropPoints.length + 1,
//                                   //   nbSteps: multipleDropPoints.isEmpty
//                                   //       ? 2
//                                   //       : multipleDropPoints.length + 2,
//                                   //   selectedStepColorOut: grey,
//                                   //   selectedStepColorIn: Colors.white,
//                                   //   doneStepColor: grey,
//                                   //   doneLineColor: grey,
//                                   //   undoneLineColor: grey,
//                                   //   isHorizontal: false,
//                                   //   lineLength: 46,
//                                   //   doneStepSize: 15,
//                                   //   unselectedStepSize: 15,
//                                   //   selectedStepSize: 15,
//                                   //   selectedStepBorderSize: 1,
//                                   //   doneStepWidget: Container(
//                                   //     child: Icon(
//                                   //       Icons.circle_rounded,
//                                   //       color: Colors.green,
//                                   //       size: 12,
//                                   //     ),
//                                   //   ),
//                                   //   selectedStepWidget: Container(
//                                   //     child: Icon(
//                                   //       Icons.location_on,
//                                   //       color: Colors.red,
//                                   //       size: 16,
//                                   //     ),
//                                   //   ),
//                                   //   lineLengthCustomStep: [],
//                                   //   enableLineAnimation: true,
//                                   //   enableStepAnimation: true,
//                                   // ),
//                                 ],
//                               ),
//                               SizedBox(width: 12),
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     TextFormField(
//                                       controller: sourceLocation,
//                                       focusNode: sourceFocus,
//                                       style: primaryTextStyle(size: 14),
//                                       decoration: searchInputDecoration(
//                                           hint: language.currentLocation),
//                                       onTap: () {
//                                         isPickup = false;
//                                         multiDropFieldPosition = 0;
//                                         setState(() {});
//                                       },
//                                       onChanged: (val) {
//                                         if (val.isNotEmpty) {
//                                           isPickup = true;
//                                           if (val.length < 3) {
//                                             isDone = false;
//                                             listAddress.clear();
//                                             setState(() {});
//                                           } else {
//                                             searchAddressRequest(search: val)
//                                                 .then((value) {
//                                               isDone = true;
//                                               listAddress = value.suggestions!;
//                                               setState(() {});
//                                             }).catchError((error) {
//                                               log(error);
//                                             });
//                                           }
//                                         } else {
//                                           isPickup = false;
//                                           setState(() {});
//                                         }
//                                       },
//                                     ),
//                                     if (multipleDropPoints.isEmpty)
//                                       Column(
//                                         children: [
//                                           SizedBox(height: 16),
//                                           TextFormField(
//                                             controller: destinationLocation,
//                                             focusNode: desFocus,
//                                             autofocus: true,
//                                             decoration: searchInputDecoration(
//                                                 hint: language
//                                                     .destinationLocation),
//                                             onTap: () {
//                                               isDrop = false;
//                                               multiDropFieldPosition = 1;
//                                               setState(() {});
//                                             },
//                                             onChanged: (val) {
//                                               if (val.isNotEmpty) {
//                                                 isDrop = true;
//                                                 if (val.length < 3) {
//                                                   listAddress.clear();
//                                                   setState(() {});
//                                                 } else {
//                                                   searchAddressRequest(
//                                                           search: val)
//                                                       .then((value) {
//                                                     listAddress =
//                                                         value.suggestions!;
//                                                     setState(() {});
//                                                   }).catchError((error) {
//                                                     log(error);
//                                                   });
//                                                 }
//                                               } else {
//                                                 isDrop = false;
//                                                 setState(() {});
//                                               }
//                                             },
//                                           ),
//                                         ],
//                                       ),
//                                     if (multipleDropPoints.isNotEmpty)
//                                       reorderedView(),
//                                   ],
//                                 ),
//                               ),
//                               SizedBox(width: 4),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                     if (appStore.isMultiDrop != null &&
//                         appStore.isMultiDrop == "1")
//                       TextButton(
//                           onPressed: () {
//                             if (multipleDropPoints.isEmpty) {
//                               hideKeyboard(context);
//                               multipleDropPoints = [
//                                 TextEditingController(),
//                                 TextEditingController()
//                               ];
//                               multipleDropPointsFocus = [
//                                 FocusNode(),
//                                 FocusNode()
//                               ];
//                             } else {
//                               multipleDropPoints.add(TextEditingController());
//                               multipleDropPointsFocus.add(FocusNode());
//                             }
//                             setState(() {});
//                           },
//                           child: Text(
//                             language.addDropPoint,
//                             style: primaryTextStyle(),
//                           )),
//                     if (listAddress.isNotEmpty) SizedBox(height: 16),
//                     ListView.builder(
//                       controller: ScrollController(),
//                       padding: EdgeInsets.zero,
//                       shrinkWrap: true,
//                       itemCount: listAddress.length,
//                       itemBuilder: (context, index) {
//                         Suggestion mData = listAddress[index];
//                         return ListTile(
//                           contentPadding: EdgeInsets.zero,
//                           leading: Icon(
//                             Icons.location_on_outlined,
//                             color: primaryColor,
//                           ),
//                           minLeadingWidth: 16,
//                           title: Text(mData.placePrediction!.text!.text ?? "",
//                               style: primaryTextStyle()),
//                           onTap: () async {
//                             await searchAddressRequestPlaceId(
//                                     placeId: mData.placePrediction!.placeId)
//                                 .then((value) async {
//                               if (sourceFocus.hasFocus) {
//                                 isDone = true;
//                                 mLocation = mData.placePrediction!.text!.text!;
//                                 sourceLocation.text =
//                                     mData.placePrediction!.text!.text!;
//                                 polylineSource = LatLng(
//                                     value.location!.latitude!,
//                                     value.location!.longitude!);
//                                 // Set default sender details if not already set
//                                 if (sourceLocation.text.isNotEmpty &&
//                                     !appStore.isLoading) {
//                                   await launchScreen(
//                                       context,
//                                       NewEstimateRideListWidget(
//                                           callFrom: "source_selected",
//                                           sourceLatLog: polylineSource,
//                                           destinationLatLog:
//                                               polylineDestination,
//                                           sourceTitle: sourceLocation.text,
//                                           destinationTitle:
//                                               destinationLocation.text),
//                                       pageRouteAnimation:
//                                           PageRouteAnimation.SlideBottomTop);
//                                 } else {
//                                   desFocus.requestFocus();
//                                 }
//                               } else if (desFocus.hasFocus) {
//                                 polylineDestination = LatLng(
//                                     value.location!.latitude!,
//                                     value.location!.longitude!);
//                                 destinationLocation.text =
//                                     mData.placePrediction!.text!.text!;
//                                 if (!sourceLocation.text.isEmptyOrNull &&
//                                     !destinationLocation.text.isEmptyOrNull) {
//                                   await launchScreen(
//                                       context,
//                                       NewEstimateRideListWidget(
//                                           callFrom: "destination_selected",
//                                           sourceLatLog: polylineSource,
//                                           destinationLatLog:
//                                               polylineDestination,
//                                           sourceTitle: sourceLocation.text,
//                                           destinationTitle:
//                                               destinationLocation.text),
//                                       pageRouteAnimation:
//                                           PageRouteAnimation.SlideBottomTop);
//                                   sourceLocation.clear();
//                                   destinationLocation.clear();
//                                 }
//                               } else if (multipleDropPoints.isNotEmpty) {
//                                 multiDropLatLng[multiDropFieldPosition] =
//                                     LatLng(value.location!.latitude!,
//                                         value.location!.longitude!);
//                                 multipleDropPoints[multiDropFieldPosition]
//                                     .text = mData.placePrediction!.text!.text!;
//                                 try {
//                                   multipleDropPointsFocus[
//                                           multiDropFieldPosition + 1]
//                                       .requestFocus();
//                                 } catch (e) {}
//                               }
//                               listAddress.clear();
//                               setState(() {});
//                             }).catchError((error) {
//                               log(error);
//                             });
//                           },
//                         );
//                       },
//                     ),
//                     SizedBox(height: 16),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//         floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
//         floatingActionButtonAnimator: FloatingActionButtonAnimator.noAnimation,
//         floatingActionButton: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             if (multipleDropPoints.isEmpty ||
//                 (multipleDropPoints.isNotEmpty &&
//                     multiDropLatLng.length != multipleDropPoints.length))
//               AppButtonWidget(
//                 zeroRadius: true,
//                 enableScaleAnimation: false,
//                 shapeBorder: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.zero,
//                 ),
//                 hoverColor: transparent,
//                 width: MediaQuery.of(context).size.width,
//                 onTap: () async {
//                   if (sourceFocus.hasFocus) {
//                     isDone = true;
//                     var selectedPlace = await launchScreen(
//                         context, GoogleMapScreen(isDestination: false),
//                         pageRouteAnimation: PageRouteAnimation.SlideBottomTop);
//                     mLocation = selectedPlace['formatted_address']!;
//                     sourceLocation.text = selectedPlace['formatted_address']!;
//                     polylineSource = selectedPlace['position'];
//                     await launchScreen(
//                         context,
//                         NewEstimateRideListWidget(
//                             callFrom: "source_selected",
//                             sourceLatLog: polylineSource,
//                             destinationLatLog: polylineDestination,
//                             sourceTitle: sourceLocation.text,
//                             destinationTitle: destinationLocation.text),
//                         pageRouteAnimation: PageRouteAnimation.SlideBottomTop);
//                   } else if (desFocus.hasFocus) {
//                     var selectedPlace = await launchScreen(
//                         context, GoogleMapScreen(isDestination: true),
//                         pageRouteAnimation: PageRouteAnimation.SlideBottomTop);
//                     destinationLocation.text =
//                         selectedPlace['formatted_address']!;
//                     polylineDestination = selectedPlace['position'];
//                     if (sourceLocation.text.isNotEmpty &&
//                         destinationLocation.text.isNotEmpty) {
//                       await launchScreen(
//                           context,
//                           NewEstimateRideListWidget(
//                               callFrom: "destination_selected",
//                               sourceLatLog: polylineSource,
//                               destinationLatLog: polylineDestination,
//                               sourceTitle: sourceLocation.text,
//                               destinationTitle: destinationLocation.text),
//                           pageRouteAnimation:
//                               PageRouteAnimation.SlideBottomTop);
//                       sourceLocation.clear();
//                       destinationLocation.clear();
//                     } else {
//                       sourceFocus.nextFocus();
//                     }
//                   } else if (multipleDropPoints.isNotEmpty) {
//                     int x = multipleDropPointsFocus.indexWhere(
//                       (element) => element.hasFocus,
//                     );
//                     if (x != -1) {
//                       var selectedPlace = await launchScreen(
//                           context, GoogleMapScreen(isDestination: true),
//                           pageRouteAnimation:
//                               PageRouteAnimation.SlideBottomTop);
//                       multipleDropPoints[x].text =
//                           selectedPlace['formatted_address']!;
//                       multiDropLatLng[x] = selectedPlace['position'];
//                       try {
//                         multipleDropPointsFocus[multiDropFieldPosition + 1]
//                             .requestFocus();
//                       } catch (e) {}
//                       setState(() {});
//                     }
//                   }
//                 },
//                 color: white,
//                 elevation: 0,
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Icons.my_location_outlined,
//                       color: primaryColor,
//                     ),
//                     SizedBox(width: 16),
//                     Text(language.chooseOnMap,
//                         style: primaryTextStyle(color: appBlack)),
//                   ],
//                 ),
//               ),
//             if (multipleDropPoints.isNotEmpty &&
//                 multiDropLatLng.length == multipleDropPoints.length)
//               AppButtonWidget(
//                 zeroRadius: true,
//                 width: MediaQuery.of(context).size.width,
//                 onTap: () async {
//                   if (multipleDropPoints.any(
//                     (element) => element.text.trim().isEmpty,
//                   )) {
//                     return toast(language.required);
//                   }
//                   if (multipleDropPoints.length != multiDropLatLng.length) {
//                     return toast("Select Proper Location required");
//                   }
//                   var abc = {};
//                   polylineDestination =
//                       multiDropLatLng[multipleDropPoints.length - 1];
//                   destinationLocation.text = multipleDropPoints.last.text;
//                   multipleDropPoints.removeLast();
//                   for (int i = 0; i < multipleDropPoints.length; i++) {
//                     abc[i] = multipleDropPoints[i].text;
//                   }
//                   multiDropLatLng.remove(multiDropLatLng.keys.toList().last);
//                   await launchScreen(
//                       context,
//                       NewEstimateRideListWidget(
//                           callFrom: "394",
//                           sourceLatLog: polylineSource,
//                           destinationLatLog: polylineDestination,
//                           sourceTitle: sourceLocation.text,
//                           multiDropObj: multiDropLatLng,
//                           multiDropLocationNamesObj: abc,
//                           destinationTitle: destinationLocation.text),
//                       pageRouteAnimation: PageRouteAnimation.SlideBottomTop);
//                   multiDropLatLng.clear();
//                   multipleDropPoints.clear();
//                   multipleDropPointsFocus.clear();
//                   multiDropFieldPosition = 0;
//                   sourceLocation.clear();
//                   destinationLocation.clear();
//                 },
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(language.continueD,
//                         style: boldTextStyle(color: Colors.white)),
//                   ],
//                 ),
//               ),
//           ],
//         ));
//   }

//   Widget reorderedView() {
//     return ReorderableListView(
//       shrinkWrap: true,
//       children: [
//         for (int i = 0; i < multipleDropPoints.length; i++)
//           Row(
//             key: ValueKey("$i"),
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Column(
//                 children: [
//                   SizedBox(height: 10), // Align with TextField
//                 ],
//               ),
//               SizedBox(width: 4),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     TextFormField(
//                       controller: multipleDropPoints[i],
//                       focusNode: multipleDropPointsFocus[i],
//                       autofocus: true,
//                       decoration: searchInputDecoration(
//                           hint: "${language.dropPoint} ${i + 1}"),
//                       onTap: () {
//                         isDrop = false;
//                         multiDropFieldPosition = i + 1;
//                         setState(() {});
//                       },
//                       onChanged: (val) {
//                         if (val.isNotEmpty) {
//                           isDrop = true;
//                           multiDropFieldPosition = i + 1;
//                           try {
//                             multiDropLatLng.remove(multiDropFieldPosition);
//                           } catch (e) {}
//                           if (val.length < 3) {
//                             listAddress.clear();
//                             setState(() {});
//                           } else {
//                             searchAddressRequest(search: val).then((value) {
//                               listAddress = value.suggestions!;
//                               setState(() {});
//                             }).catchError((error) {
//                               log(error);
//                             });
//                           }
//                         } else {
//                           isDrop = false;
//                           setState(() {});
//                         }
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//               if (i > 0)
//                 IconButton(
//                   onPressed: () {
//                     if (multipleDropPoints.length == 2) {
//                       multipleDropPoints.clear();
//                       multipleDropPointsFocus.clear();
//                       multiDropLatLng.clear();
//                     } else {
//                       multipleDropPoints.removeAt(i);
//                       multipleDropPointsFocus.removeAt(i);
//                       multiDropLatLng.remove(i);
//                     }
//                     setState(() {});
//                   },
//                   icon: Icon(Icons.remove_circle_outline),
//                 ),
//               IconButton(
//                 onPressed: () {},
//                 icon: Icon(Icons.menu),
//               ),
//             ],
//           ),
//       ],
//       onReorder: (oldIndex, newIndex) {
//         setState(() {
//           if (newIndex > oldIndex) {
//             newIndex -= 1;
//           }
//           final item = multipleDropPoints.removeAt(oldIndex);
//           multipleDropPoints.insert(newIndex, item);
//         });
//       },
//     );
//   }
// }

import 'dart:io';
import 'package:adminsalesbaordnew/common_model/dropdown_model.dart' as dpm;
import 'package:adminsalesbaordnew/custom_code/custom_dropdown.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/joit_user_modl.dart';
import 'package:flutter/foundation.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_elevated_button.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:image/image.dart' as img;
import 'package:adminsalesbaordnew/common_model/common_model.dart';
import 'package:path/path.dart' as path;
import 'package:adminsalesbaordnew/projects/rudra/user_panel/dashboard.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class AttendanceModificationPage extends StatefulWidget {
  final bool isDayIn;

  const AttendanceModificationPage({super.key, required this.isDayIn});

  @override
  State<AttendanceModificationPage> createState() => _AttendanceModificationPageState();
}

class _AttendanceModificationPageState extends State<AttendanceModificationPage> {
  TextEditingController teMeterReading = TextEditingController();
  // TextEditingController teName = TextEditingController();
  final _markAttendanceFormKey = GlobalKey<FormState>();
  File? attendanceImage;
  Position? attendancePosition;
  String attendanceAddress = "Address will be fetch after submit.";
  String userId = "0";
  String userId1 = "";
  String typeId = "0";
  List<dpm.Result> userList = [];
  bool isClickedOnSubmit = false;
  bool isDataSubmitted = false;
  bool isDataLoading = true;
  String selectedVehicleType = "0";
  JointUserModel? userApiResponse;
  var userName;
  List<dpm.Result> vehicleTypeList = [
    dpm.Result(id: "0", value: "Select Vehicle Type"),
    dpm.Result(id: "1", value: "Two Wheeler"),
    dpm.Result(id: "2", value: "Four Wheeler"),
    dpm.Result(id: "3", value: "Other Vehicle"),
  ];

  @override
  void dispose() {
    teMeterReading.dispose();
    // teName.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () async {
      userId1 = UserSimplePreferences.getUserId().toString();
      // userList = [
      //   dpm.Result(
      //     id: "0",
      //     value: "Select Joint User",
      //   ),
      // ];
      await fetchJointUser();
    });
  }

  Future fetchJointUser() async {
    setState(() {
      isDataLoading = true;
    });

    var userApi = await CallApiRequest(apiUrl: userApiUrl, body: {"user_id":userId1}).sendRequest();

    if (userApi != null) {
      userApiResponse = JointUserModel.fromJson(userApi);
      if (userApiResponse!.success!) {
        if (userList.isNotEmpty) userList.clear();
        // userList = userApiResponse!.result!.map((e) => dpm.Result(id: e.userId,value: e.userName)).toList();
        userList.add(
            dpm.Result(
                id: "0",
                value: "Select User"
            ));
        if (userApiResponse!.result != null) {
          if (userApiResponse!.result!.isNotEmpty) {
            for (int i = 0; i < userApiResponse!.result!.length; i++) {
              userList.add(
                dpm.Result(
                  id: userApiResponse!.result!.elementAt(i).userId,
                  value: userApiResponse!.result!.elementAt(i).userName,
                ),
              );
            }
          }
        }
      }
    } else {
      if (mounted) apiCallFailAlert(context, false);
    }

    isDataLoading = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        surfaceTintColor: AppColors.primary,
        foregroundColor: AppColors.white,
        title: CustomText(text: widget.isDayIn ? "Day-In" : "Day-Out", fontWeight: FontWeight.w600, color: AppColors.white),
        actions: [CustomText(text: "${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year} ", fontWeight: FontWeight.w600, color: AppColors.white, size: 12)],
      ),
      body: buildUI(context),
    );
  }

  Widget buildUI(BuildContext context) {
    if (widget.isDayIn) {
      return PopScope(child: attendanceUI(context));
    } else {
      return attendanceUI(context);
    }
  }

  Widget attendanceUI(BuildContext context) {
    if (isDataSubmitted) {
      return afterDataSubmitted(context);
    } else {
      return Padding(
        padding: const EdgeInsets.all(10.0),
        child: Center(
          child: SizedBox(
            width: Responsive.isMobile(context) ? (SizeConfig.screenWidth) : (SizeConfig.screenWidth! / 1.5),
            child: Form(
              key: _markAttendanceFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isClickedOnSubmit) const CircularProgressIndicator(),
                  if (!isClickedOnSubmit)
                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        leading: const Icon(Icons.location_on_rounded),
                        title: CustomText(text: attendanceAddress, size: 16),
                      ),
                    ),
                  SizedBox(height: SizeConfig.blockSizeHorizontal! * 6),
                  if(widget.isDayIn)
                  CustomDropDown(
                    menuList: vehicleTypeList,
                    selectedID: selectedVehicleType,
                    onChange: (value) {
                      setState(() {
                        selectedVehicleType = value!;
                      });
                    },
                    labelText : "Select Vehicle type",
                    zeroIndexCheck: false
                  ),
                  if(selectedVehicleType != "3" || userApiResponse?.vType == "0")SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
                  if(selectedVehicleType != "3" || userApiResponse?.vType == "0")
                    CustomTextField(
                      controller: teMeterReading,
                      context: context,
                      onValidation: normalTextValidation,
                      errorMsg: "Please enter meter reading",
                      isLabelVisible: false,
                      labelText: "",
                      onChanged: (String? value) {
                        final RegExp regex = RegExp(r'^(0|[1-9]\d*)$');
                        if (!regex.hasMatch(value!)) {
                          setState(() {
                            teMeterReading.text = "";
                          });
                        }
                      },
                      isReadOnly: isDataSubmitted,
                      textAlign: TextAlign.center,
                      hintText: "Enter Meter Reading",
                      inputType: TextInputType.number,
                      actionType: TextInputAction.done,
                    ),
                  if(widget.isDayIn)
                  SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
                  if(widget.isDayIn)
                  CustomDropDown(
                      selectedID: userId,
                      menuList: userList,
                      onChange: (String? value) {
                        userName =userList.elementAt(int.parse(value ?? "0")).value.toString();
                        setState(() {
                          userId = value!;
                        });
                      },
                      labelText: "Select Joint Visit",
                      zeroIndexCheck: false),
                  SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
                  // if(userName == "Other")
                  //   CustomTextField(
                  //       controller: teName,
                  //       context: context,
                  //       onValidation: normalTextValidation,
                  //       errorMsg: "Please enter Name",
                  //       labelText: "Name",
                  //       hintText: "Enter Name",
                  //       inputType: TextInputType.text,
                  //       actionType: TextInputAction.next),
                  // SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
                  if (!isClickedOnSubmit)
                    CustomElevatedButton(
                      onPressed: () async {
                        if (_markAttendanceFormKey.currentState!.validate()) {
                          if(userId == "0" && widget.isDayIn){
                            toast("Please Select Joint User Status", AppColors.error, AppColors.white, 16);
                            return;
                          }
                          if(selectedVehicleType == "0" && widget.isDayIn){
                            toast("Please Select Vehicle Type", AppColors.error, AppColors.white, 16);
                            return;
                          }
                          setState(() {
                            isClickedOnSubmit = true;
                          });

                          attendanceImage = await takeImage(context, false);
                          if (attendanceImage != null) {
                            if (context.mounted) {
                              Map gpsData = await takeGPSData(context, false);
                              if (gpsData["position"] != null) {
                                attendancePosition = gpsData["position"];
                                attendanceAddress = gpsData["address"];
                              } else {
                                setState(() {
                                  teMeterReading.text = "";
                                  attendanceImage = null;
                                  attendancePosition = null;
                                  attendanceAddress = "Address will be fetch after submit.";
                                  isClickedOnSubmit = false;
                                  isDataSubmitted = false;
                                });
                                return;
                              }
                            }
                          } else {
                            setState(() {
                              teMeterReading.text = "";
                              attendanceImage = null;
                              attendancePosition = null;
                              attendanceAddress = "Address will be fetch after submit.";
                              isClickedOnSubmit = false;
                              isDataSubmitted = false;
                            });
                            return;
                          }

                          setState(() {
                            isClickedOnSubmit = false;
                            isDataSubmitted = true;
                          });
                        }
                      },
                      fixedSizeWidth: 2,
                      textTitle: "Submit",
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }
  }

  Widget afterDataSubmitted(BuildContext context) {
    LatLng currentLocation = LatLng(double.parse(attendancePosition!.latitude.toString()), double.parse(attendancePosition!.longitude.toString()));
    String pickedLocationName = attendanceAddress;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(0.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isDataSubmitted)
              Expanded(
                child: GoogleMap(
                  mapType: MapType.normal,
                  initialCameraPosition: CameraPosition(target: currentLocation, zoom: 19.151926040649414),
                  myLocationEnabled: false,
                  myLocationButtonEnabled: false,
                  markers: {
                    Marker(
                      markerId: const MarkerId('Picked Location'),
                      position: currentLocation,
                      infoWindow: InfoWindow(title: pickedLocationName),
                    ),
                  },
                  onTap: (LatLng latLng) async {
                    Placemark? placeMarkAddress = await getAddressFromCoordinates(latLng.latitude, latLng.longitude);
                    setState(() {
                      currentLocation = latLng;
                      pickedLocationName = "${placeMarkAddress!.street}, ${placeMarkAddress.subLocality}, ${placeMarkAddress.locality}, ${placeMarkAddress.postalCode}, ${placeMarkAddress.administrativeArea}, ${placeMarkAddress.country}";
                    });
                  },
                ),
              ),
            if (attendanceImage != null)
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10.0),
                  boxShadow: const [BoxShadow(color: Colors.grey, offset: Offset(0.0, -2), blurRadius: 20.0)],
                ),
                width: SizeConfig.screenWidth,
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        leading: InkWell(
                          focusColor: Colors.transparent,
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          hoverColor: Colors.transparent,
                          onTap: () {
                            imageView(context, true, attendanceImage, null);
                          },
                          child: CircleAvatar(
                            radius: 30,
                            backgroundImage: attendanceImage != null ? FileImage(attendanceImage!) : null,
                            child: attendanceImage == null
                                ? const Icon(Icons.person, size: 50) // Placeholder icon if no image
                                : null,
                          ),
                        ),
                        title: CustomText(text: UserSimplePreferences.getUserFullName().toString(), size: 14, fontWeight: FontWeight.w600, overflow: TextOverflow.ellipsis),
                        subtitle: CustomText(text: "Reading : ${teMeterReading.text}", size: 12, fontWeight: FontWeight.w400),
                        trailing: IconButton(
                          onPressed: () {
                            setState(() {
                              attendanceImage = null;
                              attendancePosition = null;
                              attendanceAddress = "Address will be fetch after submit.";
                              isClickedOnSubmit = false;
                              isDataSubmitted = false;
                              teMeterReading.text = "";
                            });
                          },
                          icon: Icon(Icons.cancel_rounded, size: SizeConfig.blockSizeVertical! * 3.5),
                        ),
                      ),
                    ),
                    SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
                    CustomElevatedButton(
                      onPressed: () {
                        submitMarkAttendance(context);
                      },
                      backgroundColor: AppColors.primary,
                      fixedSizeWidth: 1.1,
                      textTitle: "✓ Proceed",
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  submitMarkAttendance(BuildContext context) async {
    if (attendanceImage != null) {
      customLoadingAlert(context);

      String addressData = (attendanceAddress.length > 80) ? "${attendanceAddress.trim().substring(0, 80)}..." : attendanceAddress.trim();
      var watermarkText =
          "${UserSimplePreferences.getUserFullName().toString()} - ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year} ${DateTime.now().hour}:${DateTime.now().minute}:${DateTime.now().second} ${DateTime.now().timeZoneName}"
          "\n\nType : ${widget.isDayIn ? "Day-In" : "Day-Out"}"
          "\nMeter Reading : ${teMeterReading.text.toString()}"
          "\n${attendancePosition!.latitude.toString()}, ${attendancePosition!.longitude.toString()}"
          "\n${addressData.toString()}";

      final originalImage = img.decodeImage(await attendanceImage!.readAsBytes());

      String originalImageWidth = "${(originalImage!.width / 5)}".split(".")[0].toString();
      int originalImageWidthOne = int.parse(originalImageWidth);

      final img.Image watermarkedImage = img.copyResize(originalImage, width: originalImageWidthOne);

      final Uint8List watermarkedImageBytes = Uint8List.fromList(img.encodePng(watermarkedImage));

      final tempDir = await getTemporaryDirectory();
      File file = await File('${tempDir.path}/image.png').create();
      file.writeAsBytesSync(watermarkedImageBytes);

      var stream = http.ByteStream(file.openRead());
      stream.cast();

      var length = watermarkedImageBytes.length;

      http.MultipartFile? multipartFile = http.MultipartFile('image', stream, length, filename: path.basename(attendanceImage!.path));

      var dataOutput = await CallMultiPartRequest(
        apiUrl: markAttendanceApiUrl,
        showErrorMsg: true,
        body: {
          "user_id": UserSimplePreferences.getUserId().toString(),
          "start_lat": attendancePosition!.latitude.toString(),
          "start_lng": attendancePosition!.longitude.toString(),
          "event": widget.isDayIn ? "in" : "out",
          "address": attendanceAddress.trim().toString(),
          "meter": teMeterReading.text.trim().toString(),
          // "vehicle_type": ?vehicleTypeList.elementAt(int.parse(selectedVehicleType)).value,
          "vehicle_type": ?vehicleTypeList.elementAt(int.parse(selectedVehicleType)).id,
          "join_user": userName == "Other" ? "-1" : userList.elementAt(int.parse(userId)).id.toString(),
          // "joined_name": userName == "Other" ? teName.text.trim().toString() : userName,
          "watermark": watermarkText.toString(),
        },
        files: [multipartFile],
      ).sendRequest();

      if (context.mounted) Navigator.of(context).pop();

      if (dataOutput != null) {
        CommonModel? dataOutputResponse = CommonModel.fromJson(dataOutput);
        if (dataOutputResponse.success!) {
          if (widget.isDayIn) {
            UserSimplePreferences.setAreaId("0");
            UserSimplePreferences.setAreaName("-");
            UserSimplePreferences.setRouteId("0");
            UserSimplePreferences.setRouteName("-");
          }
          toast(dataOutputResponse.msg!, AppColors.success, Colors.white, 16.0);
          if (attendanceImage != null && await attendanceImage!.exists() == true) {
            attendanceImage!.delete();
          }
          if (context.mounted) customNavigation(context, const DashboardPage(), false);
        } else {
          toast(dataOutputResponse.msg!, AppColors.error, Colors.white, 16.0);
        }
      }
    } else {
      toast("Image not found, Please try again", AppColors.error, AppColors.white, 16);
    }
  }
}

import 'dart:developer';
import 'dart:io';
import 'package:material_ui/material_ui.dart';import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image/image.dart' as img;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_dropdown.dart';
import 'package:adminsalesbaordnew/custom_code/custom_elevated_button.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/customer/customer_default_data.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/customer/customer_modification_model.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/search_area.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/search_distributor.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/search_state.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/common_model/dropdown_model.dart' as dpm;
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class CustomerModificationPage extends StatefulWidget {
  final String pageTitle, customerID;
  final int pageTypeId;

  const CustomerModificationPage({super.key, required this.pageTitle, required this.pageTypeId, required this.customerID});

  @override
  State<CustomerModificationPage> createState() => _CustomerModificationPageState();
}

class _CustomerModificationPageState extends State<CustomerModificationPage> {
  GoogleMapController? _mapController;
  LatLng _currentLocation = const LatLng(37.7749, -122.4194);
  String _pickedLocationName = 'Picked Location';
  bool isAddressProceeded = false, isImageClicked = false;

  final customerModificationFormKey = GlobalKey<FormState>();

  bool isDataLoading = true;

  TextEditingController teAddress = TextEditingController();
  TextEditingController teShopName = TextEditingController();
  TextEditingController teOwnerName = TextEditingController();
  TextEditingController tePrimaryContact = TextEditingController();
  TextEditingController teGST = TextEditingController();
  TextEditingController teEmail = TextEditingController();
  TextEditingController teState = TextEditingController();
  TextEditingController teDistributor = TextEditingController();
  TextEditingController teArea = TextEditingController();
  String customerCity = "", customerPinCode = "";

  String dpSelectedState = "0", dpSelectedType = "0", dpSelectedDistributor = "0", dpSelectedArea = "0", dpSelectedRoute = "0";

  List<dpm.Result> typeList = [];

  File? customerImage;

  fetchDefaultData() async {
    setState(() {
      isDataLoading = true;
    });

    var customerAddApi = await CallApiRequest(apiUrl: customerAddApiUrl, showErrorMsg: false, requestType: 1, body: {"customer_id": widget.customerID.toString()}).sendRequest();
    if (customerAddApi != null) {
      CustomerDefaultDataModel? customerAddApiResponse = CustomerDefaultDataModel.fromJson(customerAddApi);

      if (widget.customerID != "0") {
        Result customerInfo = customerAddApiResponse.result!.elementAt(0);

        teAddress.text = customerInfo.address ?? "";
        _currentLocation = LatLng(double.parse(customerInfo.latitude ?? "0.0"), double.parse(customerInfo.longitude ?? "0.0"));

        teShopName.text = customerInfo.shop ?? "";
        teOwnerName.text = customerInfo.owner ?? "";
        tePrimaryContact.text = customerInfo.contact ?? "";
        teGST.text = customerInfo.gst ?? "";
      }

      if (typeList.isNotEmpty) {
        typeList.clear();
      }

      typeList.add(dpm.Result(id: "0", value: "Select Customer Type"));
      for (int i = 0; i < customerAddApiResponse.resultTypes!.length; i++) {
        ResultTypes item = customerAddApiResponse.resultTypes!.elementAt(i);
        typeList.add(dpm.Result(id: item.id, value: item.value));
      }
    } else {
      if (mounted) apiCallFailAlert(context, false);
    }

    if (widget.customerID == "0" && _mapController != null) {
      await _getCurrentLocation();
    }
    // else {
    //   isAddressProceeded = true;
    // }

    isDataLoading = false;
    setState(() {});
  }

  Future<void> _getCurrentLocation() async {
    Map gpsData = await takeGPSData(context, true);

    if (gpsData["position"] != null) {
      Position positionInfo = gpsData["position"];
      _currentLocation = LatLng(positionInfo.latitude, positionInfo.longitude);

      _pickedLocationName = gpsData["address"];
      customerCity = gpsData["city"];
      customerPinCode = gpsData["postcode"];

      _mapController?.moveCamera(CameraUpdate.newLatLng(_currentLocation));
    }

    setState(() {});
  }

  @override
  void initState() {
    isDataLoading = false;
    super.initState();
    Future.delayed(Duration.zero, () async {
      await fetchDefaultData();
    });
  }

  @override
  void dispose() {
    super.dispose();
    teAddress.dispose();
    teShopName.dispose();
    teOwnerName.dispose();
    tePrimaryContact.dispose();
    teGST.dispose();
    teEmail.dispose();
    teState.dispose();
    teDistributor.dispose();
    teArea.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          surfaceTintColor: AppColors.primary,
          foregroundColor: AppColors.white,
          title: CustomText(
            text: widget.pageTitle,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
        body: isDataLoading ? customLoading(context) : buildUi(context),
      ),
    );
  }

  Widget buildUi(BuildContext context) {
    if (isAddressProceeded == false) {
      Placemark? placeMarkAddress;
      return Column(
        children: [
          Expanded(
            child: GoogleMap(
              mapType: MapType.normal,
              initialCameraPosition: CameraPosition(
                target: _currentLocation,
                zoom: 19.151926040649414,
              ),
              onMapCreated: (GoogleMapController controller) {
                _mapController = controller;
                if (widget.customerID == "0") {
                  _getCurrentLocation();
                }
              },
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              markers: {
                Marker(
                  markerId: const MarkerId('Picked Location'),
                  position: _currentLocation,
                  infoWindow: InfoWindow(title: _pickedLocationName),
                ),
              },
              onTap: (LatLng latLng) async {
                placeMarkAddress = await getAddressFromCoordinates(latLng.latitude, latLng.longitude);

                setState(() {
                  _currentLocation = latLng;
                  _pickedLocationName = "${placeMarkAddress!.street}, ${placeMarkAddress!.subLocality}, ${placeMarkAddress!.locality}, ${placeMarkAddress!.postalCode}, ${placeMarkAddress!.administrativeArea}, ${placeMarkAddress!.country}";
                  customerCity = placeMarkAddress!.locality!;
                  customerPinCode = placeMarkAddress!.postalCode!;
                  log("this is city - $customerCity, pinCode - $customerPinCode");
                });
              },
            ),
          ),
          InkWell(
            focusColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            splashColor: Colors.transparent,
            onTap: () {
              setState(() {
                teAddress.text = _pickedLocationName;
                isAddressProceeded = true;
              });
            },
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.primary,
              ),
              width: SizeConfig.screenWidth,
              padding: const EdgeInsets.all(15.0),
              child: const Center(child: CustomText(text: "Proceed", size: 16, color: AppColors.white)),
            ),
          )
        ],
      );
    } else {
      return Form(
        key: customerModificationFormKey,
        child: Padding(
          padding: const EdgeInsets.only(right: 15.0, left: 15.0),
          child: Center(
            child: SizedBox(width: Responsive.isMobile(context) ? (SizeConfig.screenWidth) : (SizeConfig.screenWidth! / 1.5), child: addCustomerUi(context)),
          ),
        ),
      );
    }
  }

  Widget addCustomerUi(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(
            height: SizeConfig.blockSizeHorizontal! * 4,
          ),
          CustomTextField(
              controller: teAddress,
              context: context,
              isReadOnly: true,
              onValidation: normalTextValidation,
              errorMsg: "Please enter address",
              labelText: "Address",
              hintText: "Enter Address",
              inputType: TextInputType.text,
              actionType: TextInputAction.next),
          CustomTextButton(
              onPressed: () async {
                await _getCurrentLocation();
                setState(() {
                  isAddressProceeded = false;
                });
              },
              textColor: AppColors.link,
              textTitle: "Change Address Info",
              textSize: 14),
          if (widget.pageTypeId.toString() != "1")
          SizedBox(
            height: SizeConfig.blockSizeHorizontal! * 4,
          ),
          if (isImageClicked && widget.pageTypeId.toString() != "1")
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                InkWell(
                  focusColor: Colors.transparent,
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                  onTap: () {
                    imageView(context, true, customerImage, null);
                  },
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: customerImage != null ? FileImage(customerImage!) : null,
                    child: customerImage == null
                        ? const Icon(Icons.person, size: 50) // Placeholder icon if no image
                        : null,
                  ),
                ),
                CustomElevatedButton(
                    onPressed: () async {
                      customerImage = await takeImage(context, false);
                      if (customerImage != null) {
                        isImageClicked = true;
                      } else {
                        isImageClicked = false;
                      }
                      setState(() {});
                    },
                    fixedSizeWidth: 2,
                    backgroundColor: AppColors.error,
                    textTitle: "Try Again "),
              ],
            ),
          if (!isImageClicked && widget.pageTypeId.toString() != "1")
            CustomElevatedButton(
                backgroundColor: AppColors.secondary,
                onPressed: () async {
                  customerImage = await takeImage(context, false);
                  if (customerImage != null) {
                    isImageClicked = true;
                  } else {
                    isImageClicked = false;
                  }
                  setState(() {});
                },
                fixedSizeWidth: 1,
                textTitle: "Click to take a Image 📸"),
          SizedBox(
            height: SizeConfig.blockSizeHorizontal! * 4,
          ),
          CustomTextField(
              controller: teShopName, context: context, onValidation: normalTextValidation, errorMsg: "Please enter shop name", labelText: "Shop Name", hintText: "Enter Shop Name", inputType: TextInputType.text, actionType: TextInputAction.next),
          SizedBox(
            height: SizeConfig.blockSizeHorizontal! * 4,
          ),
          CustomTextField(
              controller: teOwnerName, context: context, onValidation: normalTextValidation, errorMsg: "Please enter owner name", labelText: "Owner Name", hintText: "Enter Owner Name", inputType: TextInputType.text, actionType: TextInputAction.next),
          SizedBox(
            height: SizeConfig.blockSizeHorizontal! * 4,
          ),
          CustomTextField(
              controller: tePrimaryContact,
              context: context,
              onValidation: phoneNumberValidation,
              errorMsg: "Please enter primary contact",
              onChanged: (String? value) {
                final RegExp regex = RegExp(r'^(0|[1-9]\d*)$');
                if (!regex.hasMatch(value!)) {
                  setState(() {
                    tePrimaryContact.text = "";
                  });
                }
              },
              labelText: "Primary Contact",
              hintText: "Enter Primary Contact",
              inputType: TextInputType.phone,
              actionType: TextInputAction.next),
          if (widget.pageTypeId.toString() == "1")
          SizedBox(
            height: SizeConfig.blockSizeHorizontal! * 4,
          ),
          if (widget.pageTypeId.toString() == "1")
          CustomTextField(
              controller: teEmail,
              context: context,
              errorMsg: "Please enter Email",
              labelText: "Email",
              hintText: "Enter Email No.",
              onValidation: mailOnlyTypedTextValidation,
              inputType: TextInputType.text,
              actionType: TextInputAction.next),
          SizedBox(
            height: SizeConfig.blockSizeHorizontal! * 4,
          ),
          CustomTextField(
              controller: teGST,
              context: context,
              errorMsg: "Please enter gst",
              labelText: "GST",
              hintText: "Enter GST No.",
              inputType: TextInputType.text,
              actionType: TextInputAction.next),
          SizedBox(
            height: SizeConfig.blockSizeHorizontal! * 4,
          ),
          CustomTextField(
              controller: teState,
              context: context,
              onValidation: normalTextValidation,
              errorMsg: "Please Select State",
              labelText: "State",
              hintText: "Select State",
              isReadOnly: true,
              isDatePicker: false,
              onTap: (BuildContext context, String value) async {
                Map outputData = await customNavigation(context, const SearchStatePage(), true) ?? {};
                if (outputData.isNotEmpty) {
                  teState.text = outputData['state_name'];
                  dpSelectedState = outputData['state_id'];
                  setState(() {});
                }
              },
              inputType: TextInputType.text,
              actionType: TextInputAction.next),
          SizedBox(
            height: SizeConfig.blockSizeHorizontal! * 4,
          ),
          if (widget.pageTypeId.toString() == "2" || widget.pageTypeId.toString() == "3" )
          CustomTextField(
              controller: teDistributor,
              context: context,
              errorMsg: "Please Select Distributor",
              labelText: "Distributor",
              hintText: "Select Distributor",
              isReadOnly: true,
              isDatePicker: false,
              onTap: (BuildContext context, String value) async {
                Map outputData = await customNavigation(context, const SearchDistributorPage(), true) ?? {};
                if (outputData.isNotEmpty) {
                  teDistributor.text = outputData['distributor_name'];
                  dpSelectedDistributor = outputData['distributor_id'];
                  setState(() {});
                }
              },
              inputType: TextInputType.text,
              actionType: TextInputAction.next),
          SizedBox(
            height: SizeConfig.blockSizeHorizontal! * 4,
          ),
          if (widget.pageTypeId.toString() == "3")
            CustomDropDown(
                selectedID: dpSelectedType,
                menuList: typeList,
                onChange: (String? value) {
                  setState(() {
                    dpSelectedType = value!;
                  });
                },
                labelText: "Type",
                zeroIndexCheck: false),
          if (widget.pageTypeId.toString() == "3")
            SizedBox(
              height: SizeConfig.blockSizeHorizontal! * 4,
            ),
          if (widget.customerID.toString() != "0")
            CustomTextField(
                controller: teArea,
                context: context,
                onValidation: normalTextValidation,
                errorMsg: "Please Select Area",
                labelText: "Area",
                hintText: "Select Area",
                isReadOnly: true,
                isDatePicker: false,
                onTap: (BuildContext context, String value) async {
                  Map outputData = await customNavigation(context, const SearchAreaPage(), true) ?? {};
                  if (outputData.isNotEmpty) {
                    teArea.text = outputData['area_name'];
                    dpSelectedArea = outputData['area_id'];
                    dpSelectedRoute = outputData['route_id'];
                    setState(() {});
                  }
                },
                inputType: TextInputType.text,
                actionType: TextInputAction.next),
          if (widget.customerID.toString() != "0")
            SizedBox(
              height: SizeConfig.blockSizeHorizontal! * 4,
            ),
          CustomElevatedButton(
              onPressed: () {
                if (widget.pageTypeId.toString() == "1") {
                  submitAddDealer(context);
                }else{
                  submitAddCustomer(context);
                }
              },
              fixedSizeWidth: 2.5,
              textTitle: "Submit"),
          SizedBox(
            height: SizeConfig.blockSizeHorizontal! * 4,
          ),
        ],
      ),
    );
  }

  submitAddDealer(BuildContext context) async {
    if (customerModificationFormKey.currentState!.validate()) {
      customLoadingAlert(context);

      var dataOutput = await CallApiRequest(apiUrl: customerAddDealerApiUrl, showErrorMsg: true, body: {
        "customer_id": widget.customerID.toString(),
        "shop_name": teShopName.text.trim().toString(),
        "owner_name": teOwnerName.text.trim().toString(),
        "email": teEmail.text.trim().toString(),
        "city": customerCity.toString(),
        "pin_code": customerPinCode.toString(),
        "state_id": dpSelectedState.toString(),
        "mobile_no": tePrimaryContact.text.trim().toString(),
        "gst_no": teGST.text.trim().toString(),
        "lat": _currentLocation.latitude.toString(),
        "long": _currentLocation.longitude.toString(),
        "address": teAddress.text.trim().toString(),
        "added_by": UserSimplePreferences.getUserId().toString(),
        "area_id": (widget.customerID.toString() != "0") ? dpSelectedArea : UserSimplePreferences.getAreaId().toString(),
        "route_id": (widget.customerID.toString() != "0") ? dpSelectedRoute : UserSimplePreferences.getRouteId().toString(),
        "distributor_id": dpSelectedDistributor.toString(),
        "customer_type_id": widget.pageTypeId.toString(),
        "customer_sub_type_id": typeList.elementAt(int.parse(dpSelectedType)).id.toString(),
      },).sendRequest();

      if (context.mounted) Navigator.of(context).pop();

      if (dataOutput != null) {
        CustomerModificationModel? dataOutputResponse = CustomerModificationModel.fromJson(dataOutput);
        if (dataOutputResponse.success!) {
          toast(dataOutputResponse.message!, AppColors.success, Colors.white, 16.0);
          if (context.mounted) Navigator.of(context).pop(true);
        } else {
          toast(dataOutputResponse.message!, AppColors.error, Colors.white, 16.0);
          if (context.mounted) customerExistAlert(context, dataOutputResponse.shop!, dataOutputResponse.area!, dataOutputResponse.route!);
        }
      }
    }
  }

  submitAddCustomer(BuildContext context) async {
    if (customerModificationFormKey.currentState!.validate()) {
      if (widget.pageTypeId.toString() == "3" && dpSelectedType == "0"){
        toast("Please Select Customer Type", AppColors.error, AppColors.white, 16);
        return;
      }

      if (customerImage == null) {
        toast("Please take image", AppColors.error, AppColors.white, 16);
        return;
      }

      customLoadingAlert(context);

      String addressData = (teAddress.text.length > 80) ? "${teAddress.text.trim().substring(0, 80)}..." : teAddress.text.trim();
      String shopNameData = (teShopName.text.length > 60) ? "${teShopName.text.trim().substring(0, 60)}..." : teShopName.text.trim();
      var watermarkText = "${shopNameData.toString()} - ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year} ${DateTime.now().hour}:${DateTime.now().minute}:${DateTime.now().second} ${DateTime.now().timeZoneName}"
          "\n\nAdded By : ${UserSimplePreferences.getUserFullName().toString()}"
          "\n${_currentLocation.latitude.toString()}, ${_currentLocation.longitude.toString()}"
          "\n${addressData.toString()}";

      final originalImage = img.decodeImage(await customerImage!.readAsBytes());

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

      http.MultipartFile? multipartFile = http.MultipartFile('image', stream, length, filename: path.basename(customerImage!.path));

      var dataOutput = await CallMultiPartRequest(apiUrl: customerAddApiUrl, showErrorMsg: true, body: {
        "customer_id": widget.customerID.toString(),
        "shop_name": teShopName.text.trim().toString(),
        "name": teOwnerName.text.trim().toString(),
        "city": customerCity.toString(),
        "zip": customerPinCode.toString(),
        "state": dpSelectedState.toString(),
        "mobile": tePrimaryContact.text.trim().toString(),
        "gst": teGST.text.trim().toString(),
        "lat": _currentLocation.latitude.toString(),
        "lng": _currentLocation.longitude.toString(),
        "address": teAddress.text.trim().toString(),
        "added_by": UserSimplePreferences.getUserId().toString(),
        "area": (widget.customerID.toString() != "0") ? dpSelectedArea : UserSimplePreferences.getAreaId().toString(),
        "route": (widget.customerID.toString() != "0") ? dpSelectedRoute : UserSimplePreferences.getRouteId().toString(),
        "stockist": dpSelectedDistributor.toString(),
        "customer_type_id": widget.pageTypeId.toString(),
        "type_id": typeList.elementAt(int.parse(dpSelectedType)).id.toString(),
        "watermark": watermarkText.toString(),
      }, files: [
        multipartFile
      ]).sendRequest();

      if (context.mounted) Navigator.of(context).pop();

      if (dataOutput != null) {
        CustomerModificationModel? dataOutputResponse = CustomerModificationModel.fromJson(dataOutput);
        if (dataOutputResponse.success!) {
          toast(dataOutputResponse.message!, AppColors.success, Colors.white, 16.0);
          if (customerImage != null && await customerImage!.exists() == true) {
            customerImage!.delete();
          }
          if (context.mounted) Navigator.of(context).pop(true);
        } else {
          toast(dataOutputResponse.message!, AppColors.error, Colors.white, 16.0);
          if (context.mounted) customerExistAlert(context, dataOutputResponse.shop!, dataOutputResponse.area!, dataOutputResponse.route!);
        }
      }
    }
  }

  customerExistAlert(BuildContext context, String name, String areaName, String routeName) {
    AlertDialog alert = AlertDialog(
      backgroundColor: AppColors.white,
      elevation: 0,
      title: const CustomText(text: "Customer Exists", size: 16, fontWeight: FontWeight.w600),
      actions: [
        CustomTextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            textTitle: "Close",
            textSize: 16),
      ],
      content: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CustomText(
            text: "Shop Name :",
            size: 16,
            fontWeight: FontWeight.w500,
          ),
          CustomText(
            text: name,
            size: 14,
          ),
          const Divider(),
          const CustomText(
            text: "Area Name :",
            size: 16,
            fontWeight: FontWeight.w500,
          ),
          CustomText(
            text: areaName,
            size: 14,
          ),
        ],
      ),
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }
}

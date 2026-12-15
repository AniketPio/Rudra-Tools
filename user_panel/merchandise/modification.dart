import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/common_model/common_model.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_elevated_button.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/search_customer.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/search_merchandise.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class MerchandiseModificationPage extends StatefulWidget {
  const MerchandiseModificationPage({super.key});

  @override
  State<MerchandiseModificationPage> createState() => _MerchandiseModificationPageState();
}

class _MerchandiseModificationPageState extends State<MerchandiseModificationPage> {
  TextEditingController teCustomer = TextEditingController();
  TextEditingController teMerchName = TextEditingController();
  TextEditingController teMerchDate = TextEditingController();
  TextEditingController teMerchQuantity = TextEditingController();

  String dpSelectedCustomerId = "0", dpSelectedMerchId = "0";

  final merchModificationFormKey = GlobalKey<FormState>();

  @override
  void dispose() {
    super.dispose();
    teCustomer.dispose();
    teMerchDate.dispose();
    teMerchName.dispose();
    teMerchQuantity.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        surfaceTintColor: AppColors.primary,
        foregroundColor: AppColors.white,
        title: const CustomText(
          text: "Request Merchandise",
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
      body: buildUi(context),
    );
  }

  Widget buildUi(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Center(
          child: SizedBox(
            width: Responsive.isMobile(context) ? (SizeConfig.screenWidth) : (SizeConfig.screenWidth! / 1.5),
            child: Form(
              key: merchModificationFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: Responsive.isMobile(context) ? MainAxisAlignment.start : MainAxisAlignment.center,
                children: [
                  CustomTextField(
                      controller: teCustomer,
                      context: context,
                      onValidation: normalTextValidation,
                      errorMsg: "Please Select Customer",
                      labelText: "Customer",
                      hintText: "Select Customer",
                      isReadOnly: true,
                      isDatePicker: false,
                      onTap: (BuildContext context, String value) async {
                        Map outputData = await customNavigation(context, const SearchCustomerPage(), true) ?? {};
                        if (outputData.isNotEmpty) {
                          teCustomer.text = outputData['customer_name'];
                          dpSelectedCustomerId = outputData['customer_id'];
                          setState(() {});
                        }
                      },
                      inputType: TextInputType.text,
                      actionType: TextInputAction.next),
                  SizedBox(
                    height: SizeConfig.blockSizeHorizontal! * 4,
                  ),
                  CustomTextField(
                      controller: teMerchName,
                      context: context,
                      onValidation: normalTextValidation,
                      errorMsg: "Please Select Merchandise",
                      labelText: "Merchandise",
                      hintText: "Select Merchandise",
                      isReadOnly: true,
                      isDatePicker: false,
                      onTap: (BuildContext context, String value) async {
                        Map outputData = await customNavigation(context, const SearchMerchandisePage(), true) ?? {};
                        if (outputData.isNotEmpty) {
                          teMerchName.text = outputData['merchandise_name'];
                          dpSelectedMerchId = outputData['merchandise_id'];
                          setState(() {});
                        }
                      },
                      inputType: TextInputType.text,
                      actionType: TextInputAction.next),
                  SizedBox(
                    height: SizeConfig.blockSizeHorizontal! * 4,
                  ),
                  CustomTextField(
                      controller: teMerchDate,
                      context: context,
                      onValidation: normalTextValidation,
                      errorMsg: "Please select date",
                      labelText: "Date",
                      hintText: "Select date",
                      inputType: TextInputType.text,
                      isReadOnly: true,
                      isDatePicker: true,
                      onTap: () {},
                      onDatePickerSubmit: (value) {
                        teMerchDate.text = value;
                        setState(() {});
                      },
                      isDatePickerPredicate: false,
                      datePickerInitialDate: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
                      datePickerFirstDate: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
                      datePickerLastDate: DateTime(DateTime.now().year + 5, DateTime.now().month, DateTime.now().day),
                      actionType: TextInputAction.next),
                  SizedBox(
                    height: SizeConfig.blockSizeHorizontal! * 4,
                  ),
                  CustomTextField(
                      controller: teMerchQuantity,
                      context: context,
                      onValidation: normalTextValidation,
                      errorMsg: "Please enter quantity",
                      onChanged: (String? value) {
                        final RegExp regex = RegExp(r'^(0|[1-9]\d*)$');
                        if (!regex.hasMatch(value!)) {
                          setState(() {
                            teMerchQuantity.text = "";
                          });
                        }
                      },
                      labelText: "Quantity",
                      hintText: "Enter Quantity",
                      inputType: TextInputType.number,
                      actionType: TextInputAction.next),
                  SizedBox(
                    height: SizeConfig.blockSizeHorizontal! * 4,
                  ),
                  CustomElevatedButton(
                      onPressed: () {
                        submitFormOption(context);
                      },
                      fixedSizeWidth: 2.5,
                      backgroundColor: AppColors.primary,
                      textTitle: "Submit")
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  submitFormOption(BuildContext context) async {
    if (merchModificationFormKey.currentState!.validate()) {
      File? visitImage = await takeImage(context, false);
      if (visitImage == null) {
        toast("Image not found, Please try again!!!", AppColors.error, AppColors.white, 16);
        return;
      }
      customLoadingAlert(context);

      var watermarkText = "Request by,"
          "\n${UserSimplePreferences.getUserFullName().toString()} - ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year} ${DateTime.now().hour}:${DateTime.now().minute}:${DateTime.now().second} ${DateTime.now().timeZoneName}"
          "\n\nFor ${teCustomer.text.trim().toString()}";

      final originalImage = img.decodeImage(await visitImage.readAsBytes());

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

      http.MultipartFile? multipartFile = http.MultipartFile('image', stream, length, filename: path.basename(visitImage.path));

      var dataOutput = await CallMultiPartRequest(apiUrl: addMerchandiseApiUrl, showErrorMsg: true, body: {
        "user_id": UserSimplePreferences.getUserId().toString(),
        "cust_id": dpSelectedCustomerId.toString(),
        "mer_id": dpSelectedMerchId.toString(),
        "quantity": teMerchQuantity.text.trim().toString(),
        "date": teMerchDate.text.trim().toString(),
        "watermark": watermarkText.toString(),
      }, files: [
        multipartFile
      ]).sendRequest();

      if (context.mounted) Navigator.of(context).pop();

      if (dataOutput != null) {
        CommonModel? dataOutputResponse = CommonModel.fromJson(dataOutput);
        if (dataOutputResponse.success!) {
          toast(dataOutputResponse.msg!, AppColors.success, Colors.white, 16.0);
          if (await visitImage.exists() == true) {
            visitImage.delete();
          }
          if (context.mounted) Navigator.of(context).pop(true);
        } else {
          toast(dataOutputResponse.msg!, AppColors.error, Colors.white, 16.0);
        }
      }
    }
  }
}

import 'dart:developer';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/common_model/common_model.dart';
import 'package:adminsalesbaordnew/common_model/dropdown_model.dart' as dpm;
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_dropdown.dart';
import 'package:adminsalesbaordnew/custom_code/custom_elevated_button.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class ExpenseModificationPage extends StatefulWidget {
  const ExpenseModificationPage({super.key});

  @override
  State<ExpenseModificationPage> createState() => _ExpenseModificationPageState();
}

class _ExpenseModificationPageState extends State<ExpenseModificationPage> {
  bool isDataLoading = true, isImageClicked = false;
  dpm.DropdownModel? expTypeApiResponse;
  List<dpm.Result> expTypeList = [];

  TextEditingController teExpenseDate = TextEditingController();
  TextEditingController teExpenseAmount = TextEditingController();
  TextEditingController teExpenseParticulars = TextEditingController();
  TextEditingController teExpenseDistrict = TextEditingController();
  String dpSelectedExpTypeId = "0";

  final expenseModificationFormKey = GlobalKey<FormState>();

  File? expenseImage;

  Future fetchExpenseTypes() async {
    setState(() {
      isDataLoading = true;
    });

    var expTypeApi = await CallApiRequest(
      apiUrl: expenseTypesApiUrl,
      body: {"user_id": UserSimplePreferences.getUserId().toString()},
    ).sendRequest();

    if (expTypeApi != null) {
      expTypeApiResponse = dpm.DropdownModel.fromJson(expTypeApi);
      if (expTypeApiResponse!.success!) {
        if (expTypeList.isNotEmpty) expTypeList.clear();
        expTypeList = expTypeApiResponse!.result!;
      }
    } else {
      if (mounted) apiCallFailAlert(context, false);
    }

    isDataLoading = false;
    setState(() {});
  }

  @override
  void initState() {
    isDataLoading = true;
    super.initState();
    Future.delayed(Duration.zero, () async {
      await fetchExpenseTypes();
    });
  }

  @override
  void dispose() {
    teExpenseAmount.dispose();
    teExpenseDate.dispose();
    teExpenseDistrict.dispose();
    teExpenseParticulars.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        surfaceTintColor: AppColors.primary,
        foregroundColor: AppColors.white,
        title: const CustomText(text: "Add Expense", fontWeight: FontWeight.w600, color: AppColors.white),
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
    );
  }

  Widget buildUi(BuildContext context) {
    if (expTypeApiResponse!.success!) {
      if (Responsive.isMobile(context)) {
        return Padding(
          padding: EdgeInsets.only(right: 10.0, left: 10.0, top: SizeConfig.blockSizeHorizontal! * 4),
          child: SingleChildScrollView(child: addExpenseUi(context)),
        );
      } else {
        return Padding(
          padding: EdgeInsets.only(right: 10.0, left: 10.0, top: SizeConfig.blockSizeHorizontal! * 4),
          child: Center(
            child: SingleChildScrollView(
              child: SizedBox(width: SizeConfig.screenWidth! / 1.5, child: addExpenseUi(context)),
            ),
          ),
        );
      }
    } else {
      return const Center(
        child: CustomText(
          text: "No Expense Types Found",
          size: 16,
          fontWeight: FontWeight.w300,
          color: AppColors.iconGray,
        ),
      );
    }
  }

  Widget addExpenseUi(BuildContext context) {
    // var ifOther = expTypeList.elementAt(int.tryParse(dpSelectedExpTypeId)??"0").value;
    return Form(
      key: expenseModificationFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          if (isImageClicked)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                InkWell(
                  focusColor: Colors.transparent,
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                  onTap: () {
                    imageView(context, true, expenseImage, null);
                  },
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: expenseImage != null ? FileImage(expenseImage!) : null,
                    child: expenseImage == null
                        ? const Icon(Icons.person, size: 50) // Placeholder icon if no image
                        : null,
                  ),
                ),
                CustomElevatedButton(
                  onPressed: () async {
                    expenseImage = await takeImage(context, false);
                    if (expenseImage != null) {
                      isImageClicked = true;
                    } else {
                      isImageClicked = false;
                    }
                    setState(() {});
                  },
                  fixedSizeWidth: 2,
                  backgroundColor: AppColors.error,
                  textTitle: "Try Again",
                ),
              ],
            ),
          if (!isImageClicked)
            CustomElevatedButton(
              backgroundColor: AppColors.secondary,
              onPressed: () async {
                expenseImage = await takeImage(context, false);
                if (expenseImage != null) {
                  isImageClicked = true;
                } else {
                  isImageClicked = false;
                }
                setState(() {});
              },
              fixedSizeWidth: 1,
              textTitle: "Click to take a Image 📸",
            ),
          SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
          CustomTextField(
            controller: teExpenseDate,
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
              teExpenseDate.text = value;
              setState(() {});
            },
            isDatePickerPredicate: false,
            datePickerInitialDate: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
            datePickerFirstDate: DateTime(DateTime.now().year, DateTime.now().month - 2, DateTime.now().day),
            datePickerLastDate: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
            actionType: TextInputAction.next,
          ),
          SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
          CustomDropDown(
            selectedID: dpSelectedExpTypeId,
            menuList: expTypeList,
            onChange: (String? value) {
              setState(() {
                dpSelectedExpTypeId = value!;
              });
              log("dpdpSelectedExpTypeId:${dpSelectedExpTypeId}");
            },
            labelText: "Type",
            zeroIndexCheck: false,
          ),
          SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
          if (dpSelectedExpTypeId == "4") ...[
            CustomTextField(
              controller: teExpenseParticulars,
              context: context,
              onValidation: normalTextValidation,
              errorMsg: "Please enter particulars",
              labelText: "Particulars",
              hintText: "Enter particulars",
              inputType: TextInputType.text,
              actionType: TextInputAction.next,
            ),
            SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
          ],
          CustomTextField(
            controller: teExpenseAmount,
            context: context,
            onValidation: normalTextValidation,
            onChanged: (String? value) {
              final RegExp regex = RegExp(r'^(0|[1-9]\d*)$');
              if (!regex.hasMatch(value!)) {
                setState(() {
                  teExpenseAmount.text = "";
                });
              }
            },
            errorMsg: "Please enter amount",
            labelText: "Amount",
            hintText: "Enter amount",
            inputType: TextInputType.number,
            actionType: TextInputAction.next,
          ),
          SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
          // CustomTextField(
          //     controller: teExpenseDistrict, context: context, onValidation: normalTextValidation, errorMsg: "Please enter district", labelText: "District", hintText: "Enter district", inputType: TextInputType.text, actionType: TextInputAction.done),
          // SizedBox(
          //   height: SizeConfig.blockSizeHorizontal! * 4,
          // ),
          CustomElevatedButton(
            onPressed: () {
              submitFormOption(context);
            },
            fixedSizeWidth: 2.5,
            backgroundColor: AppColors.primary,
            textTitle: "Submit",
          ),
        ],
      ),
    );
  }

  submitFormOption(BuildContext context) async {
    if (expenseModificationFormKey.currentState!.validate()) {
      if (expenseImage == null) {
        toast("Pleases Click Image", AppColors.error, AppColors.white, 16);
        return;
      }
        customLoadingAlert(context);

      Map? dataOutput;



      var watermarkText =
          "Expense by,"
          "\n${UserSimplePreferences.getUserFullName().toString()} - ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year} ${DateTime.now().hour}:${DateTime.now().minute}:${DateTime.now().second} ${DateTime.now().timeZoneName}"
          "\n\nFor ${expTypeList.elementAt(int.parse(dpSelectedExpTypeId)).value.toString()}";

      final originalImage = img.decodeImage(await expenseImage!.readAsBytes());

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

      http.MultipartFile? multipartFile = http.MultipartFile(
        'image',
        stream,
        length,
        filename: path.basename(expenseImage!.path),
      );

      dataOutput = await CallMultiPartRequest(
        apiUrl: saveExpenseTypesApiUrl,
        showErrorMsg: true,
        body: {
          "user_id": UserSimplePreferences.getUserId().toString(),
          "date": teExpenseDate.text.trim().toString(),
          "expense": teExpenseAmount.text.trim().toString(),
          "type": expTypeList.elementAt(int.parse(dpSelectedExpTypeId)).id.toString(),
          "note": teExpenseParticulars.text.trim().toString(),
          "district": teExpenseDistrict.text.trim().toString(),
          "is_image": "1",
          "watermark": watermarkText.toString(),
        },
        files: [multipartFile],
      ).sendRequest();

      if (context.mounted) Navigator.of(context).pop();

      if (dataOutput != null) {
        CommonModel? dataOutputResponse = CommonModel.fromJson(dataOutput);
        if (dataOutputResponse.success!) {
          toast(dataOutputResponse.msg!, AppColors.success, Colors.white, 16.0);
          if (expenseImage != null && await expenseImage!.exists() == true) {
            expenseImage!.delete();
          }
          if (context.mounted) Navigator.of(context).pop(true);
        } else {
          toast(dataOutputResponse.msg!, AppColors.error, Colors.white, 16.0);
        }
      }
    }
  }
}

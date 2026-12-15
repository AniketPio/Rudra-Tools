import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:geolocator/geolocator.dart';
import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/common_model/common_model.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_elevated_button.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/search_customer.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class VisitModificationPage extends StatefulWidget {
  final String customerId;

  const VisitModificationPage({super.key, required this.customerId});

  @override
  State<VisitModificationPage> createState() => _VisitModificationPageState();
}

class _VisitModificationPageState extends State<VisitModificationPage> {
  TextEditingController teVisitNote = TextEditingController();
  TextEditingController teVisitNextDate = TextEditingController();

  final visitModificationFormKey = GlobalKey<FormState>();

  TextEditingController teCustomer = TextEditingController();
  String dpSelectedCustomerId = "0";

  @override
  void initState() {
    dpSelectedCustomerId = widget.customerId;
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    teVisitNote.dispose();
    teVisitNextDate.dispose();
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
          text: "Mark Visit",
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
      body: buildUi(context),
    );
  }

  Widget buildUi(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Center(
        child: SizedBox(
          width: Responsive.isMobile(context) ? (SizeConfig.screenWidth) : (SizeConfig.screenWidth! / 1.5),
          child: Form(
            key: visitModificationFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.customerId == "0")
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
                if (widget.customerId == "0")
                  SizedBox(
                    height: SizeConfig.blockSizeHorizontal! * 4,
                  ),
                CustomTextField(controller: teVisitNote, context: context, onValidation: normalTextValidation, errorMsg: "Please enter note", labelText: "Note", hintText: "Enter note", inputType: TextInputType.text, actionType: TextInputAction.done),
                SizedBox(
                  height: SizeConfig.blockSizeHorizontal! * 4,
                ),
                CustomTextField(
                    controller: teVisitNextDate,
                    context: context,
                    onValidation: normalTextValidation,
                    errorMsg: "Please select next date",
                    labelText: "Next Date",
                    hintText: "Select next date",
                    inputType: TextInputType.text,
                    isReadOnly: true,
                    isDatePicker: true,
                    onTap: () {},
                    onDatePickerSubmit: (value) {
                      teVisitNextDate.text = value;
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
    );
  }

  submitFormOption(BuildContext context) async {
    if (visitModificationFormKey.currentState!.validate()) {
      customLoadingAlert(context);

      Position? visitPosition;
      String visitAddress = "No Address Found.";

      Map gpsData = await takeGPSData(context, true);
      if (gpsData["position"] != null) {
        visitPosition = gpsData["position"];
        visitAddress = gpsData["address"];
      } else {
        toast("Location not found, Please try again!!!", AppColors.error, AppColors.white, 16);
        return;
      }

      var dataOutput = await CallApiRequest(
        apiUrl: addVisitApiUrl,
        body: {
          "user_id": UserSimplePreferences.getUserId().toString(),
          "cust_id": dpSelectedCustomerId.toString(),
          "lat": visitPosition!.latitude.toString(),
          "lng": visitPosition.longitude.toString(),
          "address": visitAddress.trim().toString(),
          "next_visit": teVisitNextDate.text.trim().toString(),
          "comment": teVisitNote.text.trim().toString(),
        },
      ).sendRequest();

      if (context.mounted) Navigator.of(context).pop();

      if (dataOutput != null) {
        CommonModel? dataOutputResponse = CommonModel.fromJson(dataOutput);
        if (dataOutputResponse.success!) {
          toast(dataOutputResponse.msg!, AppColors.success, Colors.white, 16.0);
          if (context.mounted) Navigator.of(context).pop(true);
        } else {
          toast(dataOutputResponse.msg!, AppColors.error, Colors.white, 16.0);
        }
      }

    }
  }
}

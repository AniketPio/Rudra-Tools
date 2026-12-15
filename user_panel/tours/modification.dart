import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/common_model/common_model.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_elevated_button.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/search_area.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/search_route.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class ToursModificationPage extends StatefulWidget {
  final String tourId, tourDate, tourCalls;

  const ToursModificationPage({super.key, required this.tourId, this.tourDate = "", this.tourCalls = ""});

  @override
  State<ToursModificationPage> createState() => _ToursModificationPageState();
}

class _ToursModificationPageState extends State<ToursModificationPage> {
  TextEditingController teTourDate = TextEditingController();
  TextEditingController teTourCalls = TextEditingController();
  TextEditingController teTourArea = TextEditingController();
  TextEditingController teTourRoute = TextEditingController();
  String dpSelectedAreaId = "0", dpSelectedRouteId = "0";

  final tourModificationFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    if (widget.tourId != "0") {
      dpSelectedAreaId = widget.tourId;
      teTourDate.text = widget.tourDate;
      teTourCalls.text = widget.tourCalls;
    }
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    teTourDate.dispose();
    teTourCalls.dispose();
    teTourArea.dispose();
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
          text: "Modify Tour Plan",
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
            key: tourModificationFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: Responsive.isMobile(context) ? MainAxisAlignment.start : MainAxisAlignment.center,
              children: [
                CustomTextField(
                    controller: teTourArea,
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
                        teTourArea.text = outputData['area_name'];
                        dpSelectedAreaId = outputData['area_id'];
                        setState(() {});
                      }
                    },
                    inputType: TextInputType.text,
                    actionType: TextInputAction.next),
                SizedBox(
                  height: SizeConfig.blockSizeHorizontal! * 4,
                ),
                CustomTextField(
                  controller: teTourRoute,
                  context: context,
                  onValidation: normalTextValidation,
                  errorMsg: "Please Select Route",
                  labelText: "Route",
                  hintText: "Select Route",
                  isReadOnly: true,
                  isDatePicker: false,
                  onTap: (BuildContext context, String value) async {
                    Map outputData = await customNavigation(context, SearchRoutePage(areaId: dpSelectedAreaId), true);
                    if (outputData.isNotEmpty) {
                      teTourRoute.text = outputData['route_name'];
                      dpSelectedRouteId = outputData['route_id'];
                      setState(() {});
                    }
                  },
                  inputType: TextInputType.text,
                  actionType: TextInputAction.next,
                ),
                SizedBox(
                  height: SizeConfig.blockSizeHorizontal! * 4,
                ),
                CustomTextField(
                    controller: teTourDate,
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
                      teTourDate.text = value;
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
                    controller: teTourCalls,
                    context: context,
                    onValidation: normalTextValidation,
                    onChanged: (String? value) {
                      final RegExp regex = RegExp(r'^(0|[1-9]\d*)$');
                      if (!regex.hasMatch(value!)) {
                        setState(() {
                          teTourCalls.text = "";
                        });
                      }
                    },
                    errorMsg: "Please enter calls",
                    labelText: "Total Calls",
                    hintText: "Enter total calls",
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
    );
  }

  submitFormOption(BuildContext context) async {
    if (tourModificationFormKey.currentState!.validate()) {
      customLoadingAlert(context);
      var addTourApi = await CallApiRequest(apiUrl: addTourApiUrl, body: {
        "user_id": UserSimplePreferences.getUserId().toString(),
        "tour_id": widget.tourId.toString(),
        "date": teTourDate.text.trim().toString(),
        "area": dpSelectedAreaId.toString(),
        "route": dpSelectedRouteId.toString(),
        "calls": teTourCalls.text.trim().toString(),
      }).sendRequest();
      if (context.mounted) Navigator.of(context).pop();

      if (addTourApi != null) {
        CommonModel addTourApiResponse = CommonModel.fromJson(addTourApi);
        if (addTourApiResponse.success!) {
          toast(addTourApiResponse.msg!, AppColors.success, AppColors.white, 16);
          if (context.mounted) Navigator.of(context).pop(true);
        }
      } else {
        if (context.mounted) apiCallFailAlert(context, false);
      }
    }
  }
}

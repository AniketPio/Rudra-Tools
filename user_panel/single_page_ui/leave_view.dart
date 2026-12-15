import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:intl/intl.dart';
import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/common_model/common_model.dart';
import 'package:adminsalesbaordnew/custom_code/custom_bottom_sheet.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/leave_model.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/side_bar_view.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class LeaveViewPage extends StatefulWidget {
  const LeaveViewPage({super.key});

  @override
  State<LeaveViewPage> createState() => _LeaveViewPageState();
}

class _LeaveViewPageState extends State<LeaveViewPage> {
  bool isDataLoading = true;
  LeaveModel? leaveApiResponse;
  List<Result> leaveList = [];

  TextEditingController teReason = TextEditingController();
  TextEditingController teFromDate = TextEditingController();
  TextEditingController teToDate = TextEditingController();

  Future fetchLeave() async {
    setState(() {
      isDataLoading = true;
    });

    var leaveApi = await CallApiRequest(apiUrl: leaveApiUrl, requestType: 1, body: {"user_id": UserSimplePreferences.getUserId().toString()}).sendRequest();

    if (leaveApi != null) {
      leaveApiResponse = LeaveModel.fromJson(leaveApi);
      if (leaveApiResponse!.success!) {
        if (leaveList.isNotEmpty) leaveList.clear();
        leaveList = leaveApiResponse!.result!;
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
      await fetchLeave();
    });
  }

  @override
  void dispose() {
    teReason.dispose();
    teFromDate.dispose();
    teToDate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget? floatButton;
    if (!isDataLoading) {
      floatButton = FloatingActionButton(
        onPressed: () {
          bottomSheetAddLeaveUi(context);
        },
        child: const Icon(Icons.add),
      );
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        surfaceTintColor: AppColors.primary,
        foregroundColor: AppColors.white,
        title: const CustomText(
          text: "Leave",
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
      floatingActionButton: floatButton,
    );
  }

  Widget buildUi(BuildContext context) {
    if (leaveApiResponse!.success!) {
      return Padding(
        padding: const EdgeInsets.only(right: 10.0, left: 10.0),
        child: Row(
          children: [
            if (!Responsive.isMobile(context)) const SideBarViewPage(),
            if (!Responsive.isMobile(context))
              const SizedBox(
                width: 15,
              ),
            Expanded(
              child: Column(
                children: [
                  SizedBox(
                    height: SizeConfig.blockSizeHorizontal! * 4,
                  ),
                  Expanded(child: listViewUi(context)),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      return const Center(
        child: CustomText(
          text: "No Record Found",
          size: 16,
          fontWeight: FontWeight.w300,
          color: AppColors.iconGray,
        ),
      );
    }
  }

  Widget listViewUi(BuildContext context) {
    return ListView.builder(
        itemCount: leaveList.length,
        itemBuilder: (context, index) {
          Result leaveItem = leaveList.elementAt(index);
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.white,
            ),
            padding: const EdgeInsets.all(10),
            margin: (index == (leaveList.length - 1)) ? EdgeInsets.only(bottom: SizeConfig.blockSizeHorizontal! * 22) : const EdgeInsets.only(bottom: 10),
            width: SizeConfig.screenWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: leaveItem.status,
                  fontWeight: FontWeight.w300,
                  color: AppColors.success,
                  size: 12,
                ),
                CustomText(
                  text: "Reason : ${leaveItem.title}",
                  size: 16,
                  fontWeight: FontWeight.w500,
                ),
                CustomText(
                  text: "From Date : ${leaveItem.start}",
                  size: 14,
                  color: AppColors.iconGray,
                ),
                CustomText(
                  text: "To Date : ${leaveItem.end}",
                  size: 14,
                  color: AppColors.iconGray,
                ),
                CustomText(
                  text: "No. of Days : ${leaveItem.noOfDays}",
                  size: 14,
                  color: AppColors.iconGray,
                ),
              ],
            ),
          );
        });
  }

  bottomSheetAddLeaveUi(BuildContext context) {
    final tourModificationFormKey = GlobalKey<FormState>();

    teReason.text = "";
    teFromDate.text = "";
    teToDate.text = "";

    DateTime toDatePickerInitialDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day + 1);
    DateTime toDatePickerFirstDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day + 1);

    CustomBottomSheet(
      context: context,
      formKey: tourModificationFormKey,
      id: 0,
      title: "Add Leave",
      titleSubmitButton: 'Submit',
      onClosePressed: () {
        teReason.text = "";
        teFromDate.text = "";
        teToDate.text = "";
        Navigator.of(context).pop();
      },
      onSubmitPressed: () async {
        if (tourModificationFormKey.currentState!.validate()) {
          customLoadingAlert(context);

          var leaveAddApi = await CallApiRequest(apiUrl: leaveApiUrl, body: {
            "user_id": UserSimplePreferences.getUserId().toString(),
            "reason": teReason.text.trim().toString(),
            "from": teFromDate.text.trim().toString(),
            "to": teToDate.text.trim().toString(),
          }).sendRequest();

          if (context.mounted) Navigator.of(context).pop();

          if (leaveAddApi != null) {
            CommonModel? addLeaveApiResponse = CommonModel.fromJson(leaveAddApi);
            if (addLeaveApiResponse.success!) {
              if (context.mounted) Navigator.of(context).pop();
              toast(addLeaveApiResponse.msg!, AppColors.success, AppColors.white, 16);
              fetchLeave();
            }
          } else {
            if (context.mounted) apiCallFailAlert(context, false);
          }
        }
      },
      widget: StatefulBuilder(builder: (BuildContext context, StateSetter setStateSet) {
        return Padding(
          padding: Responsive.isMobile(context) ? EdgeInsets.zero : const EdgeInsets.only(left: 20.0, right: 20.0),
          child: Column(
            children: [
              SizedBox(
                height: SizeConfig.blockSizeHorizontal! * 2,
              ),
              CustomTextField(
                  controller: teReason,
                  context: context,
                  errorMsg: "Please end reason",
                  onValidation: normalTextValidation,
                  labelText: "",
                  isLabelVisible: false,
                  hintText: "Enter reason",
                  inputType: TextInputType.text,
                  actionType: TextInputAction.next),
              SizedBox(
                height: SizeConfig.blockSizeHorizontal! * 2,
              ),
              CustomTextField(
                  controller: teFromDate,
                  context: context,
                  onValidation: normalTextValidation,
                  errorMsg: "Please select from date",
                  labelText: "From Date",
                  isLabelVisible: false,
                  hintText: "Select from date",
                  inputType: TextInputType.text,
                  isReadOnly: true,
                  isDatePicker: true,
                  onTap: () {},
                  onDatePickerSubmit: (value) {
                    teFromDate.text = value;
                    teToDate.text = value;
                    toDatePickerInitialDate = DateTime.parse(DateFormat("yyyy-MM-dd").format(DateFormat("dd-MM-yyyy").parse(teFromDate.text)));
                    toDatePickerFirstDate = DateTime.parse(DateFormat("yyyy-MM-dd").format(DateFormat("dd-MM-yyyy").parse(teFromDate.text)));
                    setStateSet(() {});
                    setState(() {});
                  },
                  isDatePickerPredicate: false,
                  datePickerInitialDate: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day + 1),
                  datePickerFirstDate: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day + 1),
                  datePickerLastDate: DateTime(DateTime.now().year + 5, DateTime.now().month, DateTime.now().day),
                  actionType: TextInputAction.next),
              SizedBox(
                height: SizeConfig.blockSizeHorizontal! * 2,
              ),
              CustomTextField(
                  controller: teToDate,
                  context: context,
                  onValidation: normalTextValidation,
                  errorMsg: "Please select to date",
                  labelText: "To Date",
                  isLabelVisible: false,
                  hintText: "Select to date",
                  inputType: TextInputType.text,
                  isReadOnly: true,
                  isDatePicker: true,
                  onTap: () {},
                  onDatePickerSubmit: (value) {
                    setState(() {
                      teToDate.text = value;
                    });
                  },
                  isDatePickerPredicate: false,
                  datePickerInitialDate: toDatePickerInitialDate,
                  datePickerFirstDate: toDatePickerFirstDate,
                  datePickerLastDate: DateTime(DateTime.now().year + 5, DateTime.now().month, DateTime.now().day),
                  actionType: TextInputAction.done),
            ],
          ),
        );
      }),
    ).show();
  }
}

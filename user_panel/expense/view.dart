import 'dart:developer';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/common_model/common_model.dart';
import 'package:adminsalesbaordnew/common_model/dropdown_model.dart' as dpm;
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_dropdown.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_image_view.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/expense/modification.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/expenses_model.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class ExpenseViewPage extends StatefulWidget {
  const ExpenseViewPage({super.key});

  @override
  State<ExpenseViewPage> createState() => _ExpenseViewPageState();
}

class _ExpenseViewPageState extends State<ExpenseViewPage> {
  bool isDataLoading = true;
  ExpenseViewModel? expenseApiResponse;
  List<ExpenseResult> expenseList = [];
  List<dpm.Result> userList = [];

  String dpSelectedUserId = "0";
  String selectedUserId = "";
  bool isSearchOptionVisible = false;

  bool get isApprover => UserSimplePreferences.getUserType().toString() == "2";
  bool get canSelectUser => UserSimplePreferences.getUserType().toString() != "4";

  Future fetchExpense(String userId, {bool isFirstTime = false}) async {
    setState(() {
      isDataLoading = true;
    });

    selectedUserId = userId;

    var expenseApi = await CallApiRequest(apiUrl: expensesApiUrl, body: {"user_id": userId}).sendRequest();

    if (expenseApi != null) {
      expenseApiResponse = ExpenseViewModel.fromJson(expenseApi);
      if (expenseList.isNotEmpty) expenseList.clear();
      if (expenseApiResponse!.success!) {
        expenseList = expenseApiResponse!.result ?? [];
      }
    } else {
      if (mounted) apiCallFailAlert(context, false);
    }

    if (isFirstTime && canSelectUser) {
      var usersApi = await CallApiRequest(apiUrl: soListApiUrl, body: {"user_id": UserSimplePreferences.getUserId().toString()}).sendRequest();
      if (usersApi != null) {
        dpm.DropdownModel usersApiResponse = dpm.DropdownModel.fromJson(usersApi);
        if (usersApiResponse.success!) {
          userList = usersApiResponse.result ?? [];
        }
      } else {
        if (mounted) apiCallFailAlert(context, false);
      }
    }

    isDataLoading = false;
    setState(() {});
  }

  Future updateExpenseStatus(String updateId, String status) async {
    customLoadingAlert(context);

    var statusApi = await CallApiRequest(apiUrl: expenseStatusApiUrl, body: {"id": updateId, "status": status}).sendRequest();

    if (mounted) Navigator.of(context).pop();

    if (statusApi != null) {
      CommonModel statusApiResponse = CommonModel.fromJson(statusApi);
      if (statusApiResponse.success!) {
        toast(statusApiResponse.msg!, AppColors.success, AppColors.white, 16);
        if (selectedUserId != "") fetchExpense(selectedUserId);
      }
    } else {
      if (mounted) apiCallFailAlert(context, true);
    }
  }

  @override
  void initState() {
    isDataLoading = true;
    super.initState();
    selectedUserId = UserSimplePreferences.getUserId().toString();
    Future.delayed(Duration.zero, () async {
      await fetchExpense(selectedUserId, isFirstTime: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget? floatButton;
    if (!isDataLoading) {
      floatButton = FloatingActionButton(
        onPressed: () async {
          // like Kotlin onStart: always reload when coming back from the add page
          await customNavigation(context, const ExpenseModificationPage(), true);
          if (mounted && selectedUserId != "") {
            fetchExpense(selectedUserId);
          }
        },
        child: const Icon(Icons.add),
      );
    }

    return Material(
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          surfaceTintColor: AppColors.primary,
          foregroundColor: AppColors.white,
          title: const CustomText(text: "Expenses", fontWeight: FontWeight.w600, color: AppColors.white),
          bottom: (isSearchOptionVisible && userList.isNotEmpty)
              ? PreferredSize(
            preferredSize: Size.fromHeight(SizeConfig.blockSizeHorizontal! * (Responsive.isMobile(context) ? 18 : 8)),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CustomDropDown(
                selectedID: dpSelectedUserId,
                menuList: userList,
                onChange: (String? value) {
                  dpSelectedUserId = value!;
                  fetchExpense(userList.elementAt(int.parse(value)).id.toString());
                },
                labelText: "select user",
                isLabelVisible: false,
                zeroIndexCheck: false,
              ),
            ),
          )
              : null,
          actions: [
            if (canSelectUser)
              IconButton(
                tooltip: "Select User",
                onPressed: () {
                  setState(() {
                    isSearchOptionVisible = !isSearchOptionVisible;
                  });
                },
                icon: isSearchOptionVisible ? const Icon(Icons.close_rounded) : const Icon(Icons.search_rounded),
              ),

          ],
        ),
        body: isDataLoading ? customLoading(context) : buildUi(context),
        floatingActionButton: floatButton,
      ),
    );
  }

  Widget buildUi(BuildContext context) {
    if (expenseApiResponse != null && expenseApiResponse!.success! && expenseList.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(right: 10.0, left: 10.0),
        child: Column(
          children: [
            SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
            Expanded(child: listViewUi(context)),
          ],
        ),
      );
    } else {
      return const Center(
        child: CustomText(text: "No Record Found", size: 16, fontWeight: FontWeight.w300, color: AppColors.iconGray),
      );
    }
  }

  String approvalText(String? approval) {
    switch (approval) {
      case "0":
        return "Rejected";
      case "1":
        return "Approved";
      case "2":
        return "Pending By RSM";
      default:
        return approval.toString();
    }
  }

  Widget listViewUi(BuildContext context) {
    return ListView.builder(
      itemCount: expenseList.length,
      itemBuilder: (context, index) {
        ExpenseResult expItem = expenseList.elementAt(index);
        String imageUrl = expItem.imgExpense ?? "";
        log("$index image: ${imageUrl}");

        return Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: AppColors.white),
          padding: const EdgeInsets.all(10),
          margin: (index == (expenseList.length - 1)) ? EdgeInsets.only(bottom: SizeConfig.blockSizeHorizontal! * 22) : const EdgeInsets.only(bottom: 10),
          width: SizeConfig.screenWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(text: "Expense : ${expItem.allowName}", size: 16, fontWeight: FontWeight.w500),
                        CustomText(text: "Date : ${expItem.allowDate}", size: 14, color: AppColors.iconGray),
                        CustomText(text: "Amount : ${expItem.allowAmt}", size: 14, color: AppColors.iconGray),
                        CustomText(text: "Note : ${expItem.note}", size: 14, color: AppColors.iconGray),
                        CustomText(text: "Approval : ${approvalText(expItem.approval)}", size: 14, color: AppColors.iconGray),
                      ],
                    ),
                  ),
                  if (imageUrl.isNotEmpty)
                    InkWell(
                      splashColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      focusColor: Colors.transparent,
                      onTap: () async {
                        bool isLaunched = await launchUrl(Uri.parse(imageUrl), mode: LaunchMode.externalApplication);
                        if (!isLaunched) {
                          toast("Unable to open image", AppColors.error, AppColors.white, 16);
                        }
                      },
                      child: CustomImageView(url: imageUrl, height: 60, width: 60, radius: 10),
                    ),
                ],
              ),
              // approve / reject only for level 2 and only while pending
              if (isApprover && expItem.approval == "2" && expItem.updateId != null) ...[
                const Divider(thickness: 0.5, color: AppColors.iconGray),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    statusButtonUi("Approve", AppColors.success, () => updateExpenseStatus(expItem.updateId!, "1")),
                    statusButtonUi("Reject", AppColors.error, () => updateExpenseStatus(expItem.updateId!, "0")),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget statusButtonUi(String title, Color color, Function() onTap) {
    return InkWell(
      splashColor: Colors.transparent,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      focusColor: Colors.transparent,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0), color: color),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: CustomText(text: title, size: 14, color: AppColors.white),
      ),
    );
  }


}
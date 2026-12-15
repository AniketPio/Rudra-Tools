import 'dart:developer';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_dropdown.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/visits_model.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/side_bar_view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/visit/modification.dart';
import 'package:adminsalesbaordnew/common_model/dropdown_model.dart' as dpm;

import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class VisitViewPage extends StatefulWidget {
  final String customerId, attendanceStatus;

  const VisitViewPage({super.key, this.customerId = "0", required this.attendanceStatus});

  @override
  State<VisitViewPage> createState() => _VisitViewPageState();
}

class _VisitViewPageState extends State<VisitViewPage> {
  bool isDataLoading = true;
  VisitsModel? visitsApiResponse;
  List<Result> visitsList = [];
  List<dpm.Result> userList = [];
  String userId = "";
  String fromDate = "";
  String toDate = "";
  String dpSelectedUserId = "0";
  bool isSearchOptionVisible = false;

  Future fetchVisits(String userId, bool isFirstTime) async {
    setState(() {
      isDataLoading = true;
    });

    var visitApi = await CallApiRequest(
      apiUrl: visitsApiUrl,
      body: {"user_id": userId, "customer_id": widget.customerId, "from_date": fromDate, "to_date": toDate},
    ).sendRequest();

    if (visitApi != null) {
      visitsApiResponse = VisitsModel.fromJson(visitApi);
      if (visitsApiResponse!.success!) {
        if (visitsList.isNotEmpty) visitsList.clear();
        visitsList = visitsApiResponse!.result!;
      }
    } else {
      if (mounted) apiCallFailAlert(context, false);
    }

    if (isFirstTime && (UserSimplePreferences.getUserType().toString() != "4")) {
      var usersApi = await CallApiRequest(
        apiUrl: soUnderAsmApiUrl,
        body: {"user_id": UserSimplePreferences.getUserId().toString()},
      ).sendRequest();
      if (usersApi != null) {
        dpm.DropdownModel usersApiResponse = dpm.DropdownModel.fromJson(usersApi);
        if (usersApiResponse.success!) {
          userList = usersApiResponse.result!;
        }
      } else {
        if (mounted) apiCallFailAlert(context, false);
      }
    }

    isDataLoading = false;
    setState(() {});
  }

  @override
  void initState() {
    isDataLoading = true;
    super.initState();
    Future.delayed(Duration.zero, () async {
      setState(() {
              userId = UserSimplePreferences.getUserId().toString();
            });
      await fetchVisits(userId, true);
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget? floatButton;
    if ((widget.attendanceStatus == "in") && (widget.customerId == "0") && (!isDataLoading)) {
      floatButton = FloatingActionButton(
        onPressed: () async {
          bool isDataUpdated = await customNavigation(
            context,
            const VisitModificationPage(customerId: "0"),
            true,
          );
          if (isDataUpdated) {
            fetchVisits(UserSimplePreferences.getUserId().toString(), false);
          }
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
        title: const CustomText(text: "Visits", fontWeight: FontWeight.w600, color: AppColors.white),
        bottom: isSearchOptionVisible
            ? PreferredSize(
                preferredSize: Size.fromHeight(
                  SizeConfig.blockSizeHorizontal! * (Responsive.isMobile(context) ? 18 : 8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CustomDropDown(
                    selectedID: dpSelectedUserId,
                    menuList: userList,
                    onChange: (String? value) {
                      setState(() {
                        userId =userList.elementAt(int.parse(value!)).id.toString();
                                            });
                      fetchVisits(userId, false);
                    },
                    labelText: "select user",
                    isLabelVisible: false,
                    zeroIndexCheck: false,
                  ),
                ),
              )
            : null,
        actions: [
          if (UserSimplePreferences.getUserType().toString() != "4")
            IconButton(
              onPressed: () {
                setState(() {
                  isSearchOptionVisible = !isSearchOptionVisible;
                });
              },
              icon: isSearchOptionVisible
                  ? const Icon(Icons.close_rounded)
                  : const Icon(Icons.search_rounded),
            ),
          IconButton(
            onPressed: () {
              showDateRangeDialog(context);
            },
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
      // floatingActionButton: floatButton,
    );
  }

  Future<void> showDateRangeDialog(BuildContext context) async {
    DateTime? start;
    DateTime? end;
    final ctrl1 = TextEditingController();
    final ctrl2 = TextEditingController();

    return showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Select Dates"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ctrl1,
              readOnly: true,
              decoration: const InputDecoration(hintText: "Start Date", prefixIcon: Icon(Icons.event)),
              onTap: () async {
                start = await showDatePicker(
                  context: ctx,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                // if (start != null) ctrl1.text = start.toString().split(' ')[0];
                if (start != null) ctrl1.text = DateFormat('dd-MM-yyyy').format(start!);
              },
            ),
            TextField(
              controller: ctrl2,
              readOnly: true,
              decoration: const InputDecoration(hintText: "End Date", prefixIcon: Icon(Icons.event)),
              onTap: () async {
                end = await showDatePicker(
                  context: ctx,
                  initialDate: start ?? DateTime.now(),
                  firstDate: start ?? DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (end != null) ctrl2.text = DateFormat('dd-MM-yyyy').format(end!);
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CANCEL")),
          ElevatedButton(
            onPressed: () async {
              if (start != null && end != null) {
                log("From: $start To: $end");
                Navigator.pop(ctx);
                setState(() {
                  fromDate = start.toString();
                  toDate = end.toString();
                });
                await fetchVisits(userId, true);
              }
            },
            child: const Text("SUBMIT"),
          ),
        ],
      ),
    );
  }

  Widget buildUi(BuildContext context) {
    if (visitsApiResponse!.success!) {
      return Padding(
        padding: const EdgeInsets.only(right: 10.0, left: 10.0),
        child: Row(
          children: [
            if (!Responsive.isMobile(context)) const SideBarViewPage(),
            if (!Responsive.isMobile(context)) const SizedBox(width: 15),
            Expanded(
              child: Column(
                children: [
                  SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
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
      itemCount: visitsList.length,
      itemBuilder: (context, index) {
        Result visitItem = visitsList.elementAt(index);

        String title = visitItem.shopName!.trim();

        if (visitItem.shopName!.length > 60) {
          title = "${visitItem.shopName!.trim().substring(0, 60)}...";
        }

        return Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: AppColors.white),
          padding: const EdgeInsets.all(10),
          margin: (index == (visitsList.length - 1))
              ? EdgeInsets.only(bottom: SizeConfig.blockSizeHorizontal! * 22)
              : const EdgeInsets.only(bottom: 10),
          width: SizeConfig.screenWidth,
          child: Material(
            color: Colors.transparent,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: CustomText(text: title, size: 16, fontWeight: FontWeight.w500),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (visitItem.comment != null) SizedBox(height: SizeConfig.blockSizeHorizontal! * 2),
                  CustomText(text: "User: ${visitItem.userName}", size: 14, color: AppColors.iconGray),
                  CustomText(text: "Next Date: ${visitItem.nextDate}", size: 14, color: AppColors.iconGray),
                  if (visitItem.comment != null)
                    CustomText(text: "Note: ${visitItem.comment}", size: 14, color: AppColors.iconGray),
                  CustomText(text: "Date: ${visitItem.visitDate}", size: 14, color: AppColors.iconGray),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

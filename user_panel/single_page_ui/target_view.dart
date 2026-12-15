import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_dropdown.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/target_model.dart';
import 'package:adminsalesbaordnew/common_model/dropdown_model.dart' as dpm;
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/side_bar_view.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class TargetViewPage extends StatefulWidget {
  const TargetViewPage({super.key});

  @override
  State<TargetViewPage> createState() => _TargetViewPageState();
}

class _TargetViewPageState extends State<TargetViewPage> {
  bool isDataLoading = true;
  TargetsModel? targetApiResponse;
  List<Result> targetList = [];
  List<dpm.Result> userList = [];

  String dpSelectedUserId = "0";
  bool isSearchOptionVisible = false;

  Future fetchVisits(String userId, bool isFirstTime) async {
    setState(() {
      isDataLoading = true;
    });

    var visitApi = await CallApiRequest(apiUrl: targetApiUrl, body: {"user_id": userId}).sendRequest();

    if (visitApi != null) {
      targetApiResponse = TargetsModel.fromJson(visitApi);
      if (targetApiResponse!.success!) {
        if (targetList.isNotEmpty) targetList.clear();
        targetList = targetApiResponse!.result!;
      }
    } else {
      if (mounted) apiCallFailAlert(context, false);
    }

    if (isFirstTime && (UserSimplePreferences.getUserType().toString() != "4")) {
      var usersApi = await CallApiRequest(apiUrl: soUnderAsmApiUrl, body: {"user_id": UserSimplePreferences.getUserId().toString()}).sendRequest();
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
      await fetchVisits(UserSimplePreferences.getUserId().toString(), true);
    });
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
          text: "Targets",
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
        bottom: isSearchOptionVisible
            ? PreferredSize(
                preferredSize: Size.fromHeight(SizeConfig.blockSizeHorizontal! * (Responsive.isMobile(context) ? 18 : 8)),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CustomDropDown(
                      selectedID: dpSelectedUserId,
                      menuList: userList,
                      onChange: (String? value) {
                        fetchVisits(userList.elementAt(int.parse(value!)).id.toString(), false);
                      },
                      labelText: "select user",
                      isLabelVisible: false,
                      zeroIndexCheck: false),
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
                icon: isSearchOptionVisible ? const Icon(Icons.close_rounded) : const Icon(Icons.search_rounded)),
        ],
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
    );
  }

  Widget buildUi(BuildContext context) {
    if (targetApiResponse!.success!) {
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
        itemCount: targetList.length,
        itemBuilder: (context, index) {
          Result targetItem = targetList.elementAt(index);

          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.white,
            ),
            padding: const EdgeInsets.all(10),
            margin: (index == (targetList.length - 1)) ? EdgeInsets.only(bottom: SizeConfig.blockSizeHorizontal! * 22) : const EdgeInsets.only(bottom: 10),
            width: SizeConfig.screenWidth,
            child: Material(
            color: Colors.transparent,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: CustomText(
                text: "Name : ${targetItem.userName}",
                size: 16,
                fontWeight: FontWeight.w500,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: "Target : ${targetItem.target}",
                    size: 14,
                    color: AppColors.iconGray,
                  ),
                  CustomText(
                    text: "Achieved : ${targetItem.achieved}",
                    size: 14,
                    color: AppColors.iconGray,
                  ),
                  CustomText(
                    text: "From : ${targetItem.startDate}",
                    size: 14,
                    color: AppColors.iconGray,
                  ),
                  CustomText(
                    text: "To : ${targetItem.endDate}",
                    size: 14,
                    color: AppColors.iconGray,
                  ),
                ],
              ),
            ),
            ),
          );
        });
  }
}

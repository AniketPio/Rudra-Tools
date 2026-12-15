import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_bottom_sheet.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_dropdown.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/tours_model.dart';
import 'package:adminsalesbaordnew/common_model/dropdown_model.dart' as dpm;
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/side_bar_view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/tours/modification.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class TourViewPage extends StatefulWidget {
  const TourViewPage({super.key});

  @override
  State<TourViewPage> createState() => _TourViewPageState();
}

class _TourViewPageState extends State<TourViewPage> {
  bool isDataLoading = true;
  ToursModel? toursApiResponse;
  List<Result> toursList = [];
  List<dpm.Result> userList = [];

  String dpSelectedUserId = "0";
  bool isSearchOptionVisible = false;

  Future fetchTours(String userId, bool isFirstTime) async {
    setState(() {
      isDataLoading = true;
    });

    var tourApi = await CallApiRequest(apiUrl: tourApiUrl, body: {"user_id": userId}).sendRequest();

    if (tourApi != null) {
      toursApiResponse = ToursModel.fromJson(tourApi);
      if (toursApiResponse!.success!) {
        if (toursList.isNotEmpty) toursList.clear();
        toursList = toursApiResponse!.result!;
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
      await fetchTours(UserSimplePreferences.getUserId().toString(), true);
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget? floatButton;
    if (!isDataLoading) {
      bool isApplied = false;
      if (UserSimplePreferences.getUserType().toString() == "4") {
        isApplied = true;
      } else {
        if (userList.isNotEmpty && (userList.elementAt(int.parse(dpSelectedUserId)).id.toString() == UserSimplePreferences.getUserId().toString())) {
          isApplied = true;
        }
      }

      if (isApplied) {
        floatButton = FloatingActionButton(
          onPressed: () async {
            bool isDataUpdated = await customNavigation(context, const ToursModificationPage(tourId: "0"), true) ?? false;
            if (isDataUpdated) {
              fetchTours(UserSimplePreferences.getUserId().toString(), false);
            }
          },
          child: const Icon(Icons.add),
        );
      }
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        surfaceTintColor: AppColors.primary,
        foregroundColor: AppColors.white,
        title: const CustomText(
          text: "Tours",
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
                        dpSelectedUserId = value!;
                        fetchTours(userList.elementAt(int.parse(dpSelectedUserId)).id.toString(), false);
                        setState(() {});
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
      floatingActionButton: floatButton,
    );
  }

  Widget buildUi(BuildContext context) {
    if (toursApiResponse!.success!) {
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
        itemCount: toursList.length,
        itemBuilder: (context, index) {
          Result tourItem = toursList.elementAt(index);

          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.white,
            ),
            padding: const EdgeInsets.all(10),
            margin: (index == (toursList.length - 1)) ? EdgeInsets.only(bottom: SizeConfig.blockSizeHorizontal! * 22) : const EdgeInsets.only(bottom: 10),
            width: SizeConfig.screenWidth,
            child: Material(
              color: Colors.transparent,
              child: ListTile(
                onTap: () {
                  bottomSheetTourDetailsUi(context, tourItem.month.toString(), tourItem.monthDetails!);
                },
                contentPadding: EdgeInsets.zero,
                title: CustomText(
                  text: tourItem.month,
                  size: 16,
                  fontWeight: FontWeight.w500,
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded),
              ),
            ),
          );
        });
  }

  bottomSheetTourDetailsUi(BuildContext context, String title, List<MonthDetails> detailsList) {
    final sheetFormKey = GlobalKey<FormState>();

    CustomBottomSheet(
      context: context,
      formKey: sheetFormKey,
      id: 0,
      title: title,
      isActionButtons: true,
      actionChildren: [const SizedBox()],
      titleSubmitButton: '',
      onClosePressed: () {
        Navigator.of(context).pop();
      },
      scrollPhysics: const AlwaysScrollableScrollPhysics(),
      onSubmitPressed: null,
      widget: StatefulBuilder(builder: (BuildContext context, StateSetter setStateSet) {
        return Padding(
            padding: Responsive.isMobile(context) ? EdgeInsets.zero : const EdgeInsets.only(left: 20.0, right: 20.0),
            child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: detailsList.length,
                itemBuilder: (context, index) {
                  MonthDetails detailItem = detailsList.elementAt(index);

                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: AppColors.barBg,
                    ),
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 10),
                    width: SizeConfig.screenWidth,
                    child: Material(
                      color: Colors.transparent,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: CustomText(
                          text: detailItem.tourDate,
                          size: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            CustomText(
                              text: "Area : ${detailItem.areaName}",
                              size: 14,
                              fontWeight: FontWeight.w400,
                            ),
                            CustomText(
                              text: "Route : ${detailItem.routeName}",
                              size: 14,
                              fontWeight: FontWeight.w400,
                            ),
                            CustomText(
                              text: "Target Calls : ${detailItem.targetCall}",
                              size: 14,
                              fontWeight: FontWeight.w400,
                            ),
                            CustomText(
                              text: "Added By : ${detailItem.addedByMe}",
                              size: 14,
                              fontWeight: FontWeight.w400,
                            ),
                            CustomText(
                              text: "To User : ${detailItem.userName}",
                              size: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ],
                        ),
                        trailing: detailItem.isEditable!
                            ? IconButton(
                                onPressed: () async {
                                  Navigator.of(context).pop();
                                  bool isDataUpdated = await customNavigation(
                                      context,
                                      ToursModificationPage(
                                        tourId: detailItem.tpId.toString(),
                                        tourDate: detailItem.tourDate.toString(),
                                        tourCalls: detailItem.targetCall.toString(),
                                      ),
                                      true);
                                  if (isDataUpdated) {
                                    fetchTours(UserSimplePreferences.getUserId().toString(), false);
                                  }
                                },
                                icon: const Icon(Icons.edit),
                              )
                            : null,
                      ),
                    ),
                  );
                }));
      }),
    ).show();
  }
}

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_dropdown.dart';
import 'package:adminsalesbaordnew/custom_code/custom_elevated_button.dart';
import 'package:adminsalesbaordnew/custom_code/custom_expansion_tile.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_image_view.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/attendance_model.dart';
import 'package:adminsalesbaordnew/common_model/dropdown_model.dart' as dpm;
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/side_bar_view.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class AttendanceViewPage extends StatefulWidget {
  const AttendanceViewPage({super.key});

  @override
  State<AttendanceViewPage> createState() => _AttendanceViewPageState();
}

class _AttendanceViewPageState extends State<AttendanceViewPage> {
  bool isDataLoading = true;
  AttendanceModel? attendanceApiResponse;
  List<Result> attendanceList = [];
  List<dpm.Result> userList = [];

  String dpSelectedUserId = "0";
  bool isSearchOptionVisible = false;

  Future fetchAttendance(String userId, bool isFirstTime) async {
    setState(() {
      isDataLoading = true;
    });

    var attendanceApi = await CallApiRequest(apiUrl: attendanceApiUrl, body: {"user_id": userId}).sendRequest();

    if (attendanceApi != null) {
      attendanceApiResponse = AttendanceModel.fromJson(attendanceApi);
      if (attendanceApiResponse!.success!) {
        if (attendanceList.isNotEmpty) {
          attendanceList.clear();
        }

        attendanceList = attendanceApiResponse!.result!;
      }
    } else {
      if (mounted) apiCallFailAlert(context, false);
    }

    if (isFirstTime && (UserSimplePreferences.getUserType().toString() != "4")) {
      var usersApi = await CallApiRequest(apiUrl: soUnderAsmApiUrl, body: {"user_id": UserSimplePreferences.getUserId().toString()}).sendRequest();
      if (usersApi != null) {
        dpm.DropdownModel usersApiResponse = dpm.DropdownModel.fromJson(usersApi);
        if (usersApiResponse.success!) {
          if (userList.isNotEmpty) {
            userList.clear();
          }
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
      await fetchAttendance(UserSimplePreferences.getUserId().toString(), true);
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
          text: "Attendance",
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
                        fetchAttendance(userList.elementAt(int.parse(value!)).id.toString(), false);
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
    if (attendanceApiResponse!.success!) {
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
        itemCount: attendanceList.length,
        itemBuilder: (context, index) {
          Result attendanceItem = attendanceList.elementAt(index);

          ExpansibleController exController = ExpansibleController();

          return Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0), color: AppColors.white),
            margin: const EdgeInsets.only(bottom: 10.0),
            child: Material(
              color: Colors.transparent,
              child: CustomExpansionTile(
                  controller: exController,
                  title: CustomText(
                    text: attendanceItem.date,
                    size: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  leading: null,
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: SizeConfig.blockSizeHorizontal! * 2,
                      ),
                      CustomText(
                        text: "Day In : ${attendanceItem.startTime}",
                        fontWeight: FontWeight.w300,
                        color: AppColors.black,
                        size: 12,
                      ),
                      if (attendanceItem.status.toString() == "s")
                        const CustomText(
                          text: "Day Out Not Marked",
                          fontWeight: FontWeight.w300,
                          color: AppColors.error,
                          size: 12,
                        ),
                      if (attendanceItem.status.toString() == "p")
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            CustomText(
                              text: "Day Out : ${attendanceItem.endTime}",
                              fontWeight: FontWeight.w300,
                              color: AppColors.black,
                              size: 12,
                            ),
                            CustomText(
                              text: "Spend Time : ${attendanceItem.spend}",
                              fontWeight: FontWeight.w300,
                              color: AppColors.black,
                              size: 12,
                            ),
                          ],
                        ),
                      CustomText(
                        text: "Expense Status : ${attendanceItem.isPaid}",
                        fontWeight: FontWeight.w300,
                        color: AppColors.black,
                        size: 12,
                      ),
                    ],
                  ),
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        onTap: () {
                          showAttendanceInfo(context, false, attendanceItem);
                        },
                        title: const CustomText(
                          text: "Check Day In Info",
                          fontWeight: FontWeight.w300,
                          color: AppColors.black,
                          size: 14,
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                        ),
                      ),
                    ),
                    if (attendanceItem.status.toString() == "p")
                      Material(
                        color: Colors.transparent,
                        child: ListTile(
                          onTap: () {
                            showAttendanceInfo(context, true, attendanceItem);
                          },
                          title: const CustomText(
                            text: "Check Day Out Info",
                            fontWeight: FontWeight.w300,
                            color: AppColors.black,
                            size: 14,
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                          ),
                        ),
                      ),
                  ]),
            ),
          );
        });
  }

  showAttendanceInfo(BuildContext context, bool isDayOut, Result attendanceItem) {
    String title, time, meter, address, latitude, longitude, image;

    title = isDayOut ? "Day Out Details" : "Day In Details";
    time = isDayOut ? attendanceItem.endTime! : attendanceItem.startTime!;
    meter = isDayOut ? attendanceItem.endMeter! : attendanceItem.startMeter!;
    address = isDayOut ? attendanceItem.endAddress! : attendanceItem.startAddress!;
    latitude = isDayOut ? attendanceItem.endLat! : attendanceItem.startLat!;
    longitude = isDayOut ? attendanceItem.endLng! : attendanceItem.startLng!;
    image = isDayOut ? attendanceItem.endImage! : attendanceItem.startImage!;

    AlertDialog alert = AlertDialog(
        backgroundColor: AppColors.white,
        elevation: 0,
        actions: [
          CustomTextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              textTitle: "Close",
              textSize: 16),
        ],
        title: CustomText(
          text: title,
          size: 16,
          fontWeight: FontWeight.w600,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Center(
              child: InkWell(
                focusColor: Colors.transparent,
                highlightColor: Colors.transparent,
                hoverColor: Colors.transparent,
                splashColor: Colors.transparent,
                onTap: () {
                  imageView(context, false, null, image);
                },
                child: CustomImageView(
                  url: image,
                  height: SizeConfig.screenWidth! / 3,
                  width: SizeConfig.screenWidth! / 3,
                  radius: 10,
                ),
              ),
            ),
            SizedBox(
              height: SizeConfig.blockSizeHorizontal! * 4,
            ),
            CustomText(
              text: "Time : $time",
              size: 16,
            ),
            SizedBox(
              height: SizeConfig.blockSizeHorizontal! * 4,
            ),
            CustomText(
              text: "Meter Reading : $meter",
              size: 16,
            ),
            SizedBox(
              height: SizeConfig.blockSizeHorizontal! * 4,
            ),
            CustomText(
              text: "Address : $address",
              size: 16,
            ),
            SizedBox(
              height: SizeConfig.blockSizeHorizontal! * 4,
            ),
            Center(
                child: CustomElevatedButton(
                    onPressed: () {
                      launchUrl(Uri.parse("https://www.google.com/maps/search/?api=1&query=$latitude,$longitude"), mode: LaunchMode.externalApplication);
                    },
                    fixedSizeWidth: 2,
                    textTitle: "Check Location")),
          ],
        ));

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }
}

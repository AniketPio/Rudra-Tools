import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/holiday_model.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/side_bar_view.dart';

class HolidayViewPage extends StatefulWidget {
  const HolidayViewPage({super.key});

  @override
  State<HolidayViewPage> createState() => _HolidayViewPageState();
}

class _HolidayViewPageState extends State<HolidayViewPage> {
  bool isDataLoading = true;
  HolidayModel? holidayApiResponse;
  List<Result> holidayList = [];

  Future fetchHoliday() async {
    setState(() {
      isDataLoading = true;
    });

    var holidayApi = await CallApiRequest(apiUrl: holidayApiUrl, requestType: 1, body: {}).sendRequest();

    if (holidayApi != null) {
      holidayApiResponse = HolidayModel.fromJson(holidayApi);
      if (holidayApiResponse!.success!) {
        if (holidayList.isNotEmpty) holidayList.clear();
        holidayList = holidayApiResponse!.result!;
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
      await fetchHoliday();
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
          text: "Holiday",
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
    );
  }

  Widget buildUi(BuildContext context) {
    if (holidayApiResponse!.success!) {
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
        itemCount: holidayList.length,
        itemBuilder: (context, index) {
          Result holidayItem = holidayList.elementAt(index);
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.white,
            ),
            padding: const EdgeInsets.all(10),
            margin: (index == (holidayList.length - 1)) ? EdgeInsets.only(bottom: SizeConfig.blockSizeHorizontal! * 22) : const EdgeInsets.only(bottom: 10),
            width: SizeConfig.screenWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: holidayItem.title,
                  size: 16,
                  fontWeight: FontWeight.w500,
                ),
                CustomText(
                  text: "Start : ${holidayItem.start}",
                  size: 14,
                  color: AppColors.iconGray,
                ),
                CustomText(
                  text: "End : ${holidayItem.end}",
                  size: 14,
                  color: AppColors.iconGray,
                ),
              ],
            ),
          );
        });
  }
}

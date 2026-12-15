import 'dart:developer';
import 'dart:io';
import 'package:adminsalesbaordnew/custom_code/whats_new.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/customer/dealerView.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/app_info_and_api/app_information.dart';
import 'package:adminsalesbaordnew/custom_code/custom_bar_chart.dart';
import 'package:adminsalesbaordnew/custom_code/custom_bottom_sheet.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_dropdown.dart';
import 'package:adminsalesbaordnew/custom_code/custom_elevated_button.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_line_chart.dart';
import 'package:adminsalesbaordnew/custom_code/custom_popup_menu.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/customer/customers.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/customer/modification.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/expense/view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/dashboard_model.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/order/view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/attendance/modification.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/profile_view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/search_options.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/side_bar_view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/target_view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/tours/view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/visit/view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/leave_view.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';
import 'package:adminsalesbaordnew/common_model/dropdown_model.dart' as dpm;

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool isAddOptionShow = false, isDataLoading = true;
  final ScrollController _scrollController = ScrollController();
  DashboardModel? dashboardApiResponse;

  List<BarChartGroupData> visitOverviewItems = [];
  List<String> visitOverviewTitles = [];
  List<ResultArea> areaList = [];
  List<dpm.Result> dropDownAreaList = [];
  List<ResultRoute> routeList = [];
  List<dpm.Result> dropDownRouteList = [];

  double visitOverviewMaxBarCount = 0;
  String attendance = "";

  void _scrollToTop() {
    _scrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  fetchData() async {
    setState(() {
      isDataLoading = true;
    });

    var dashboardApi = await CallApiRequest(
      apiUrl: dashboardApiUrl,
      body: {
        "user_id": UserSimplePreferences.getUserId().toString(),
        "user_type": UserSimplePreferences.getUserType().toString(),
      },
    ).sendRequest();
    if (dashboardApi != null) {
      dashboardApiResponse = DashboardModel.fromJson(dashboardApi);

      if (visitOverviewItems.isNotEmpty) visitOverviewItems.clear();
      if (visitOverviewTitles.isNotEmpty) visitOverviewTitles.clear();
      if (areaList.isNotEmpty) areaList.clear();
      if (dropDownAreaList.isNotEmpty) dropDownAreaList.clear();
      if (routeList.isNotEmpty) routeList.clear();
      if (dropDownRouteList.isNotEmpty) dropDownRouteList.clear();

      if (dashboardApiResponse!.isActive == false) {
        if (mounted) await logoutUserFunction(context);
        return;
      }

      if ((dashboardApiResponse!.currentUsername != UserSimplePreferences.getUserName().toString()) ||
          (dashboardApiResponse!.currentPassword != UserSimplePreferences.getUserPassword().toString())) {
        if (mounted) await logoutUserFunction(context);
        return;
      }

      if ((dashboardApiResponse!.isInReview! == false) &&
          ((Platform.isIOS && (dashboardApiResponse!.appVersionIos! != appVersionIOS)) ||
              (Platform.isAndroid && (dashboardApiResponse!.appVersionAndroid! != appVersionANDROID)))) {
        if (!mounted) return;
        customNavigation(
          context,
          UpgradePage(
            appUrl: Platform.isAndroid
                ? dashboardApiResponse!.gpStoreLink!
                : dashboardApiResponse!.appleStoreLink!,
            backOption: false,
            newAppVersionIOS: dashboardApiResponse!.appVersionIos!,
            newAppVersionANDROID: dashboardApiResponse!.appVersionAndroid!,
            whatsNew: dashboardApiResponse!.whatsNew!,
          ),
          false,
        );
        return;
      } else {
        appVersionIOS = dashboardApiResponse!.appVersionIos!;
        appVersionANDROID = dashboardApiResponse!.appVersionAndroid!;
        gpStoreLink = dashboardApiResponse!.gpStoreLink!;
        appleStoreLink = dashboardApiResponse!.appleStoreLink!;
        whatsNew = dashboardApiResponse!.whatsNew!;
      }

      if (dashboardApiResponse!.attendanceStatus.toString() == "not_in") {
        toast("Please mark attendance first", AppColors.primary, AppColors.white, 16);
        if (mounted) customNavigation(context, const AttendanceModificationPage(isDayIn: true), false);
        return;
      }

      if (dashboardApiResponse!.attendanceStatus.toString() == "in") {
        periodicLocationService();
      }

      attendance = dashboardApiResponse!.attendanceStatus.toString();
      log("attendance: ${attendance}");

      areaList = dashboardApiResponse!.resultArea!;
      if (areaList.isNotEmpty) {
        dropDownAreaList.add(dpm.Result(id: "0", value: "Select Area"));
        for (var areaItem in areaList) {
          dropDownAreaList.add(dpm.Result(id: areaItem.id, value: areaItem.value));
        }
      }

      routeList = dashboardApiResponse!.resultRoute!;

      ResultVisitOverview visitOverview = dashboardApiResponse!.resultVisitOverview!.elementAt(0);

      if (visitOverviewItems.isNotEmpty) {
        visitOverviewItems.clear();
      }

      if (visitOverviewTitles.isNotEmpty) {
        visitOverviewTitles.clear();
      }

      visitOverviewMaxBarCount = 0;

      for (int i = 0; i < 7; i++) {
        double visitCount = double.parse(visitOverview.visits!.elementAt(i).count.toString());
        double tourCount = double.parse(visitOverview.tours!.elementAt(i).count.toString());

        visitOverviewItems.add(makeGroupData(i, tourCount, visitCount));

        if (visitOverviewMaxBarCount < visitCount) {
          visitOverviewMaxBarCount = visitCount;
        }

        if (visitOverviewMaxBarCount < tourCount) {
          visitOverviewMaxBarCount = tourCount;
        }
      }

      visitOverviewTitles = await fetchBarChartData();

      UserSimplePreferences.setApiLink(dashboardApiResponse!.currentApi!.toString());
    } else {
      if (mounted) apiCallFailAlert(context, true);
    }

    isDataLoading = false;
    setState(() {});
  }

  @override
  void initState() {
    isDataLoading = true;
    super.initState();
    Future.delayed(Duration.zero, () async {
      await fetchData();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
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
        title: const CustomText(text: "Dashboard", fontWeight: FontWeight.w600, color: AppColors.white),
        actions: [
          if (!isDataLoading)
            CustomPopupMenu(
              mainChild: const Icon(Icons.more_vert, color: AppColors.white),
              toolTip: "Profile",
              menuList: [
                CustomPopupMenuItem(
                  onTap: () {
                    customNavigation(context, const UserProfilePage(), true);
                  },
                  context: context,
                  title: "My Profile",
                  isTrailing: false,
                  trailingWidget: const Icon(Icons.person, color: AppColors.iconGray),
                ),
                CustomPopupMenuItem(
                  context: context,
                  title: "Logout",
                  isTrailing: false,
                  onTap: () {
                    logoutDialog(context);
                  },
                  trailingWidget: const Icon(Icons.logout_rounded, color: AppColors.iconGray),
                ),
              ],
            ),
          SizedBox(width: SizeConfig.blockSizeVertical! * 1.5),
        ],
      ),
      body: SafeArea(
        child: PopScope(
          canPop: isCloseApp,
          onPopInvokedWithResult: (value, data) {
            setState(() {
              isCloseApp = onPopInvoked(context, value);
            });
          },
          child: isDataLoading ? customLoading(context) : buildDashboardUi(context),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: (isDataLoading || (UserSimplePreferences.getAreaId().toString() == "0"))
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (isAddOptionShow)
                  Column(
                    children: [
                      customCustomerFloatButtonUi(
                        context,
                        "Dealer",
                        DealerPage(pageTitle: "Dealers", pageTypeId: 1, attendance: attendance),
                        const CustomerModificationPage(
                          pageTitle: 'Add Dealer',
                          pageTypeId: 1,
                          customerID: '0',
                        ),
                      ),
                      customCustomerFloatButtonUi(
                        context,
                        "Sub-dealer",
                        CustomersPage(pageTitle: "Sub-dealers", pageTypeId: 2, attendance: attendance),
                        const CustomerModificationPage(
                          pageTitle: 'Add Sub-dealer',
                          pageTypeId: 2,
                          customerID: '0',
                        ),
                      ),
                      customCustomerFloatButtonUi(
                        context,
                        "Customer",
                        CustomersPage(pageTitle: "Customers", pageTypeId: 3, attendance: attendance),
                        const CustomerModificationPage(
                          pageTitle: 'Add Customer',
                          pageTypeId: 3,
                          customerID: '0',
                        ),
                      ),
                    ],
                  ),
                FloatingActionButton.extended(
                  tooltip: "Customer Types",
                  label: const CustomText(text: "Customer", size: 16, color: AppColors.white),
                  heroTag: "a",
                  onPressed: () {
                    setState(() {
                      isAddOptionShow = !isAddOptionShow;
                    });
                  },
                  icon: isAddOptionShow ? const Icon(Icons.close) : const Icon(Icons.person),
                ),
              ],
            ),
    );
  }

  TextEditingController teOptionSearch = TextEditingController();

  Widget buildDashboardUi(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => fetchData(),
            child: Row(
              children: [
                if (!Responsive.isMobile(context)) const SideBarViewPage(),
                if (!Responsive.isMobile(context)) const SizedBox(width: 15),
                Expanded(
                  child: ListView(
                    controller: _scrollController,
                    children: [
                      SizedBox(height: SizeConfig.blockSizeHorizontal! * 2),
                      dayInOutCardUi(context),
                      SizedBox(
                        height: SizeConfig.blockSizeHorizontal! * (Responsive.isMobile(context) ? 6 : 4),
                      ),
                      areaAndRouteSelectionUi(context),
                      SizedBox(
                        height: SizeConfig.blockSizeHorizontal! * (Responsive.isMobile(context) ? 6 : 4),
                      ),
                      if (UserSimplePreferences.getAreaId().toString() != "0")
                        Column(
                          children: [
                            if (Responsive.isMobile(context)) optionsListUi(context),
                            if (Responsive.isMobile(context))
                              SizedBox(
                                height:
                                    SizeConfig.blockSizeHorizontal! * (Responsive.isMobile(context) ? 6 : 4),
                              ),
                            barChartCardUi(context),
                            SizedBox(
                              height:
                                  SizeConfig.blockSizeHorizontal! * (Responsive.isMobile(context) ? 6 : 4),
                            ),
                            totalCardUi(context),
                            SizedBox(height: SizeConfig.blockSizeHorizontal! * 8),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.introLightColor,
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: ListTile(
                                  onTap: () {
                                    _scrollToTop();
                                  },
                                  leading: const Icon(Icons.rocket),
                                  title: const CustomText(
                                    text: "Go to top",
                                    size: 14,
                                    decoration: TextDecoration.underline,
                                    color: AppColors.black,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: SizeConfig.blockSizeHorizontal! * 2),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (isAddOptionShow)
          InkWell(
            focusColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            splashColor: Colors.transparent,
            onTap: () {
              setState(() {
                isAddOptionShow = !isAddOptionShow;
              });
            },
            child: Container(
              height: SizeConfig.screenHeight,
              width: SizeConfig.screenHeight,
              color: Colors.black.withValues(alpha: 0.6),
            ),
          ),
      ],
    );
  }

  Widget customCustomerFloatButtonUi(
    BuildContext context,
    String title,
    Widget listingWidget,
    Widget addWidget,
  ) {
    return InkWell(
      focusColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      onTap: () {
        customNavigation(context, listingWidget, true);
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: AppColors.primary,
          border: Border.all(color: AppColors.white),
        ),
        margin: const EdgeInsets.only(bottom: 10.0),
        padding:attendance == "in" ? const EdgeInsets.only(left: 10.0) : EdgeInsets.only(left: 10.0,bottom:10.0,top:10.0),
        width: Responsive.isMobile(context) ? (SizeConfig.screenWidth! / 1.2) : (SizeConfig.screenWidth! / 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomText(text: title, color: AppColors.white),
           if( attendance == "in")
                InkWell(
                    focusColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    hoverColor: Colors.transparent,
                    splashColor: Colors.transparent,
                    onTap: () {
                      customNavigation(context, addWidget, true);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                          bottomRight: Radius.circular(9),
                          topRight: Radius.circular(9),
                          topLeft: Radius.circular(0),
                          bottomLeft: Radius.circular(0),
                        ),
                        color: AppColors.white,
                        border: Border.all(color: AppColors.white),
                      ),
                      child: const Icon(Icons.add, color: AppColors.secondary),
                    ),
                  )
          ],
        ),
        ),
    );
  }

  Widget optionsListUi(BuildContext context) {
    return SizedBox(
      height: 90,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          optionCircularCardUi(
            context,
            Icons.search_rounded,
            "Search",
            SearchOptionsPage(attendanceStatus: dashboardApiResponse!.attendanceStatus!),
          ),
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                optionCircularCardUi(context, Icons.shopping_cart, "Orders", const OrdersViewPage()),
                optionCircularCardUi(
                  context,
                  Icons.handshake,
                  "Visits",
                  VisitViewPage(attendanceStatus: dashboardApiResponse!.attendanceStatus!),
                ),
                optionCircularCardUi(context, Icons.airplanemode_active, "Tours", const TourViewPage()),
                optionCircularCardUi(context, Icons.wallet, "Expenses", const ExpenseViewPage()),
                optionCircularCardUi(
                  context,
                  Icons.developer_board_rounded,
                  "Targets",
                  const TargetViewPage(),
                ),
                optionCircularCardUi(context, Icons.calendar_month, "Leaves", const LeaveViewPage()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget dayInOutCardUi(BuildContext context) {
    String greetingMsg = "";
    if ((DateTime.now().hour >= 1) && (DateTime.now().hour < 12)) {
      greetingMsg = "Good Morning";
    } else if ((DateTime.now().hour >= 12) && (DateTime.now().hour < 17)) {
      greetingMsg = "Good Afternoon";
    } else if (DateTime.now().hour >= 17) {
      greetingMsg = "Good Evening";
    } else {
      greetingMsg = "-";
    }

    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: AppColors.white),
      padding: const EdgeInsets.all(10),
      width: SizeConfig.screenWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(text: greetingMsg, size: 14, color: AppColors.iconGray),
                  CustomText(
                    text: DateFormat("EEEE, dd/MM/yyyy").format(DateTime.now()),
                    size: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
              if (dashboardApiResponse!.attendanceStatus.toString() == "in")
                CustomElevatedButton(
                  onPressed: () {
                    customNavigation(context, const AttendanceModificationPage(isDayIn: false), true);
                  },
                  fixedSizeWidth: Responsive.isMobile(context) ? 3 : 4,
                  textTitle: "Day-Out",
                  backgroundColor: AppColors.error,
                ),
            ],
          ),
          SizedBox(height: SizeConfig.blockSizeHorizontal! * 8),
          IntrinsicHeight(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    const CustomText(
                      text: "Day In",
                      size: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.success,
                    ),
                    CustomText(text: dashboardApiResponse!.dayInTime, size: 14, color: AppColors.iconGray),
                  ],
                ),
                const VerticalDivider(color: Colors.black),
                Column(
                  children: [
                    const CustomText(text: "Spend", size: 16, fontWeight: FontWeight.w600),
                    CustomText(text: dashboardApiResponse!.spendTime, size: 14, color: AppColors.iconGray),
                  ],
                ),
                const VerticalDivider(color: Colors.black),
                Column(
                  children: [
                    const CustomText(
                      text: "Day Out",
                      size: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.error,
                    ),
                    CustomText(text: dashboardApiResponse!.dayOutTime, size: 14, color: AppColors.iconGray),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
        ],
      ),
    );
  }

  Widget areaAndRouteSelectionUi(BuildContext context) {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: AppColors.white),
      padding: const EdgeInsets.all(10),
      width: SizeConfig.screenWidth,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: Colors.transparent,
            child: ListTile(
              onTap: () {
                bottomSheetSelectAreaRouteUi(context);
              },
              contentPadding: const EdgeInsets.only(left: 10.0),
              title: const CustomText(text: "Current Area & Route", size: 16, fontWeight: FontWeight.w600),
              subtitle: const CustomText(
                text: "click to change area and route",
                size: 10,
                color: AppColors.iconGray,
              ),
              trailing: const IconButton(onPressed: null, icon: Icon(Icons.route)),
            ),
          ),
          if (UserSimplePreferences.getAreaId().toString() != "0")
            Padding(
              padding: const EdgeInsets.only(left: 10.0),
              child: CustomText(text: "Area: ${UserSimplePreferences.getAreaName().toString()}", size: 12),
            ),
          if (UserSimplePreferences.getRouteId().toString() != "0")
            Padding(
              padding: const EdgeInsets.only(left: 10.0),
              child: CustomText(text: "Route: ${UserSimplePreferences.getRouteName().toString()}", size: 12),
            ),
        ],
      ),
    );
  }

  Widget lineChartCardUi(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.white),
      ),
      padding: const EdgeInsets.all(10.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(text: "Sales Overview", size: 18, fontWeight: FontWeight.w600),
                  CustomText(
                    text: "Last 5 Months Data",
                    size: 12,
                    fontWeight: FontWeight.w300,
                    color: AppColors.iconGray,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
          SizedBox(
            height: SizeConfig.screenWidth! / 2.3,
            child: Padding(
              padding: const EdgeInsets.only(left: 5.0, right: 5.0, top: 10.0),
              child: CustomLineChart(),
            ),
          ),
        ],
      ),
    );
  }

  Widget barChartCardUi(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.white),
      ),
      padding: const EdgeInsets.all(10.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomText(text: "Visits Overview", size: 18, fontWeight: FontWeight.w600),
                  CustomText(
                    text: "Last 7 Days Visits Against Tours",
                    size: 12,
                    fontWeight: FontWeight.w300,
                    color: AppColors.iconGray,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        height: 10,
                        width: 10,
                        color: AppColors.primary,
                        margin: const EdgeInsets.only(right: 10),
                      ),
                      const CustomText(text: "Tours", size: 14),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        height: 10,
                        width: 10,
                        color: AppColors.secondary,
                        margin: const EdgeInsets.only(right: 10),
                      ),
                      const CustomText(text: "Visits", size: 14),
                    ],
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: SizeConfig.blockSizeHorizontal! * 6),
          Container(
            color: AppColors.white,
            height: Responsive.isMobile(context)
                ? (SizeConfig.screenWidth! / 1.8)
                : (SizeConfig.screenWidth! / 2.5),
            width: SizeConfig.screenWidth,
            child: Padding(
              padding: const EdgeInsets.only(left: 0.0, right: 0.0, top: 10.0),
              child: CustomBarChart(
                items: visitOverviewItems,
                titles: visitOverviewTitles,
                maxBarCount: visitOverviewMaxBarCount,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget totalCardUi(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(text: "Month's Summary", size: 18, fontWeight: FontWeight.w600),
              CustomText(
                text: "All about this month",
                size: 12,
                fontWeight: FontWeight.w300,
                color: AppColors.iconGray,
              ),
            ],
          ),
        ),
        SizedBox(height: SizeConfig.blockSizeHorizontal! * 2),
        Wrap(
          spacing: 10.0,
          runSpacing: 10.0,
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            totalItemUi(
              context,
              dashboardApiResponse!.resultMonthCount!.elementAt(0).monthTourCount!,
              "Tours",
            ),
            totalItemUi(
              context,
              dashboardApiResponse!.resultMonthCount!.elementAt(0).monthVisitCount!,
              "Visits",
            ),
            totalItemUi(
              context,
              dashboardApiResponse!.resultMonthCount!.elementAt(0).monthCustomerCount!,
              "Customers",
            ),
            totalItemUi(
              context,
              dashboardApiResponse!.resultMonthCount!.elementAt(0).monthAttendanceCount!,
              "Attendance",
            ),
            totalItemUi(
              context,
              dashboardApiResponse!.resultMonthCount!.elementAt(0).monthLeavesCount!,
              "Leaves",
            ),
          ],
        ),
      ],
    );
  }

  Widget totalItemUi(BuildContext context, String count, String title) {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: AppColors.white),
      padding: const EdgeInsets.only(top: 20.0, bottom: 20.0),
      width: Responsive.isMobile(context) ? (SizeConfig.screenWidth! / 2.2) : (SizeConfig.screenWidth! / 3.5),
      child: Column(
        children: [
          CustomText(text: count, size: 20, fontWeight: FontWeight.w800, color: AppColors.link),
          CustomText(text: title, size: 16, fontWeight: FontWeight.w500),
          const CustomText(text: "Total Count", size: 12, fontWeight: FontWeight.w300),
        ],
      ),
    );
  }

  String dpSelectedAreaId = "0";
  String dpSelectedRouteId = "0";

  bottomSheetSelectAreaRouteUi(BuildContext context) {
    final areaRouteModificationFormKey = GlobalKey<FormState>();

    CustomBottomSheet(
      context: context,
      formKey: areaRouteModificationFormKey,
      id: 0,
      title: "Area",
      titleSubmitButton: 'Submit',
      onClosePressed: () {
        Navigator.of(context).pop();
      },
      onSubmitPressed: () async {
        String selectedAreaId = dropDownAreaList.elementAt(int.parse(dpSelectedAreaId)).id.toString();
        String selectedRouteId = dropDownRouteList.elementAt(int.parse(dpSelectedRouteId)).id.toString();

        if (selectedAreaId == "0" || selectedRouteId == "0") {
          toast("Please select area and route!!!", AppColors.error, AppColors.white, 16);
          return;
        } else {
          UserSimplePreferences.setAreaId(selectedAreaId);
          UserSimplePreferences.setAreaName(
            dropDownAreaList.elementAt(int.parse(dpSelectedAreaId)).value.toString(),
          );
          UserSimplePreferences.setRouteId(selectedRouteId);
          UserSimplePreferences.setRouteName(
            dropDownRouteList.elementAt(int.parse(dpSelectedRouteId)).value.toString(),
          );
          setState(() {});
          Navigator.of(context).pop();
        }
      },
      widget: StatefulBuilder(
        builder: (BuildContext context, StateSetter setStateSet) {
          return Padding(
            padding: Responsive.isMobile(context)
                ? EdgeInsets.zero
                : const EdgeInsets.only(left: 20.0, right: 20.0),
            child: Column(
              children: [
                CustomDropDown(
                  selectedID: dpSelectedAreaId,
                  menuList: dropDownAreaList,
                  onChange: (value) {
                    setStateSet(() {
                      dpSelectedAreaId = value!;
                      if (routeList.isNotEmpty) {
                        if (dropDownRouteList.isNotEmpty) dropDownRouteList.clear();
                        dropDownRouteList.add(dpm.Result(id: "0", value: "Select Route"));
                        dpSelectedRouteId = "0";
                        for (var routeItem in routeList) {
                          if (routeItem.areaId ==
                              dropDownAreaList.elementAt(int.parse(dpSelectedAreaId)).id.toString()) {
                            dropDownRouteList.add(dpm.Result(id: routeItem.id, value: routeItem.value));
                          }
                        }
                      }
                    });
                  },
                  labelText: "Select Area",
                  zeroIndexCheck: true,
                ),
                SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
                CustomDropDown(
                  selectedID: dpSelectedRouteId,
                  menuList: dropDownRouteList,
                  onChange: (value) {
                    setStateSet(() {
                      dpSelectedRouteId = value!;
                    });
                  },
                  labelText: "Select Route",
                  zeroIndexCheck: true,
                ),
              ],
            ),
          );
        },
      ),
    ).show();
  }
}

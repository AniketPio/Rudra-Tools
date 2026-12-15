import 'dart:io';

import 'package:adminsalesbaordnew/custom_code/whats_new.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/app_info_and_api/app_information.dart';
import 'package:adminsalesbaordnew/custom_code/custom_bar_chart.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/distributor_panel/customer/orders.dart';
import 'package:adminsalesbaordnew/projects/rudra/distributor_panel/distributor/modification.dart';
import 'package:adminsalesbaordnew/projects/rudra/distributor_panel/distributor/orders.dart';
import 'package:adminsalesbaordnew/projects/rudra/distributor_panel/model/dashboard_model.dart';
import 'package:adminsalesbaordnew/projects/rudra/distributor_panel/apis.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> with SingleTickerProviderStateMixin {
  bool isDataLoading = true;
  DashboardModel? dashboardApiResponse;

  List<BarChartGroupData> visitOverviewItems = [];
  List<String> visitOverviewTitles = [];

  double visitOverviewMaxBarCount = 0;

  bool isDistributorPanelShow = false;

  late AnimationController _controller;
  late Animation<double> _animation;

  fetchData() async {
    setState(() {
      isDataLoading = true;
    });

    var dashboardApi = await CallApiRequest(apiUrl: dashboardApiUrl, body: {"dist_id": UserSimplePreferences.getUserId().toString()}).sendRequest();
    if (dashboardApi != null) {
      dashboardApiResponse = DashboardModel.fromJson(dashboardApi);


      if ((dashboardApiResponse!.isInReview! == false) && ((Platform.isIOS && (dashboardApiResponse!.appVersionIos! != appVersionIOS)) || (Platform.isAndroid && (dashboardApiResponse!.appVersionAndroid! != appVersionANDROID)))) {
        if (!mounted) return;
        customNavigation(
          context,
          UpgradePage(
            appUrl: Platform.isAndroid ? dashboardApiResponse!.gpStoreLink! : dashboardApiResponse!.appleStoreLink!,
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


      if (visitOverviewItems.isNotEmpty) visitOverviewItems.clear();
      if (visitOverviewTitles.isNotEmpty) visitOverviewTitles.clear();

      Result visitOverview = dashboardApiResponse!.result!.elementAt(0);

      if (visitOverviewItems.isNotEmpty) {
        visitOverviewItems.clear();
      }

      if (visitOverviewTitles.isNotEmpty) {
        visitOverviewTitles.clear();
      }

      visitOverviewMaxBarCount = 0;

      for (int i = 0; i < 7; i++) {
        double visitCount = double.parse(visitOverview.orders!.elementAt(i).count.toString());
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
    } else {
      if (mounted) apiCallFailAlert(context, true);
    }

    isDataLoading = false;
    setState(() {});
  }

  @override
  void initState() {
    super.initState();

    Future.delayed(Duration.zero, () async {
      await fetchData();
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    )..addListener(() {
        setState(() {});
      });
  }

  @override
  void dispose() {
    _controller.dispose();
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
        title: const CustomText(
          text: "Dashboard",
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
        actions: [
          IconButton(
            onPressed: () {
              logoutDialog(context);
            },
            icon: const Icon(
              Icons.logout_rounded,
              color: AppColors.white,
            ),
          ),
          SizedBox(
            width: SizeConfig.blockSizeVertical! * 1.5,
          ),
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
          child: isDataLoading ? customLoading(context) : buildUi(context),
        ),
      ),
    );
  }

  Widget buildUi(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: [
            GestureDetector(
              onPanUpdate: (details) {
                if (details.delta.dx > 0) {
                  _controller.forward();
                  isDistributorPanelShow = true;
                }

                if (details.delta.dx < 0) {
                  _controller.reverse();
                  isDistributorPanelShow = false;
                }
              },
              child: SizedBox(
                width: SizeConfig.screenWidth,
                child: Stack(
                  children: [
                    Container(
                      width: SizeConfig.screenWidth,
                      height: SizeConfig.blockSizeVertical! * 6,
                      margin: const EdgeInsets.only(top: 2.0),
                      padding: const EdgeInsets.all(4.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50.0),
                        color: AppColors.white,
                      ),
                      child: Row(
                        mainAxisAlignment: isDistributorPanelShow ? MainAxisAlignment.start : MainAxisAlignment.end,
                        children: [
                          if ((_animation.value == 0) && !isDistributorPanelShow)
                            const Padding(
                              padding: EdgeInsets.only(right: 20.0),
                              child: CustomText(
                                text: "Swipe to right for Customer",
                                size: 16,
                                color: AppColors.rightBarColor,
                              ),
                            ),
                          if ((_animation.value == 1) && isDistributorPanelShow)
                            const Padding(
                              padding: EdgeInsets.only(left: 20.0), // Moves right
                              child: CustomText(
                                text: "Swipe to left for Personal",
                                size: 16,
                                color: AppColors.leftBarColor,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Transform.translate(
                      offset: Offset(
                        isDistributorPanelShow ? (_animation.value * (SizeConfig.screenWidth! / 1 - 80)) : (_animation.value * (SizeConfig.screenWidth! / 1 - 80)),
                        0,
                      ),
                      child: FloatingActionButton(
                        elevation: 0,
                        onPressed: null,
                        backgroundColor: isDistributorPanelShow ? AppColors.primary : AppColors.secondary,
                        shape: const CircleBorder(),
                        child: (_animation.value == 1)
                            ? const Icon(Icons.arrow_back)
                            : (_animation.value == 0)
                                ? const Icon(Icons.arrow_forward)
                                : const Icon(Icons.linear_scale),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: SizeConfig.blockSizeHorizontal! * 10,
            ),
            Align(
              alignment: Alignment.center,
              child: CustomText(
                text: isDistributorPanelShow ? "Customer Panel" : "Personal Panel",
                size: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(
              height: SizeConfig.blockSizeHorizontal! * 8,
            ),
            buildDashboardUi(context),
          ],
        ),
      ),
    );
  }

  Widget buildDashboardUi(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          if (!isDistributorPanelShow) barChartCardUi(context),
          if (!isDistributorPanelShow) distributorInfoUi(context),
          if (isDistributorPanelShow) customerInfoUi(context),
          SizedBox(
            height: SizeConfig.blockSizeVertical! * 20,
          )
        ],
      ),
    );
  }

  Widget distributorInfoUi(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.0),
          border: const Border(
            right: BorderSide(color: AppColors.white),
            left: BorderSide(color: AppColors.white),
            bottom: BorderSide(color: AppColors.white),
          )),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: SizeConfig.blockSizeHorizontal! * 2,
          ),
          Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0), color: AppColors.white),
            margin: const EdgeInsets.all(8.0),
            child: Material(
              color: Colors.transparent,
              child: Material(
                color: Colors.transparent,
                child: ListTile(
                  onTap: () {
                    customNavigation(context, const DistributorOrderModificationPage(), true);
                  },
                  title: const CustomText(
                    text: "Add Order",
                    size: 16,
                  ),
                  leading: const Icon(
                    Icons.add_shopping_cart,
                    size: 20,
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0), color: AppColors.white),
            margin: const EdgeInsets.all(8.0),
            child: Material(
              color: Colors.transparent,
              child: ListTile(
                onTap: () {
                  customNavigation(
                      context,
                      const DistributorOrderPage(
                        forDispatched: "0",
                      ),
                      true);
                },
                title: const CustomText(
                  text: "Orders",
                  size: 16,
                ),
                leading: const Icon(
                  Icons.shopping_cart,
                  size: 20,
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 20,
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0), color: AppColors.white),
            margin: const EdgeInsets.all(8.0),
            child: Material(
              color: Colors.transparent,
              child: ListTile(
                onTap: () {
                  customNavigation(
                      context,
                      const DistributorOrderPage(
                        forDispatched: "1",
                      ),
                      true);
                },
                title: const CustomText(
                  text: "Dispatched Orders",
                  size: 16,
                ),
                leading: const Icon(
                  Icons.local_shipping,
                  size: 20,
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget customerInfoUi(BuildContext context) {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0), border: Border.all(color: AppColors.white)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: SizeConfig.blockSizeHorizontal! * 4,
          ),
          Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0), color: AppColors.white),
            margin: const EdgeInsets.all(8.0),
            child: Material(
              color: Colors.transparent,
              child: ListTile(
                onTap: () {
                  customNavigation(
                      context,
                      const DistributorCustomerOrderPage(
                        forDispatched: '0',
                      ),
                      true);
                },
                title: const CustomText(
                  text: "Orders",
                  size: 16,
                ),
                leading: const Icon(
                  Icons.shopping_cart,
                  size: 20,
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 20,
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0), color: AppColors.white),
            margin: const EdgeInsets.all(8.0),
            child: Material(
              color: Colors.transparent,
              child: ListTile(
                onTap: () {
                  customNavigation(
                      context,
                      const DistributorCustomerOrderPage(
                        forDispatched: '1',
                      ),
                      true);
                },
                title: const CustomText(
                  text: "Dispatched Orders",
                  size: 16,
                ),
                leading: const Icon(
                  Icons.local_shipping,
                  size: 20,
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 20,
                ),
              ),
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
          border: const Border(
            right: BorderSide(color: AppColors.white),
            left: BorderSide(color: AppColors.white),
            top: BorderSide(color: AppColors.white),
          )),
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
                  CustomText(
                    text: "Order Overview",
                    size: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  CustomText(
                    text: "Last 7 Days Orders",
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
                        color: AppColors.secondary,
                        margin: const EdgeInsets.only(right: 10),
                      ),
                      const CustomText(
                        text: "Orders",
                        size: 14,
                      )
                    ],
                  ),
                ],
              ),
            ],
          ),
          SizedBox(
            height: SizeConfig.blockSizeHorizontal! * 6,
          ),
          Container(
              color: AppColors.white,
              height: Responsive.isMobile(context) ? (SizeConfig.screenWidth! / 1.8) : (SizeConfig.screenWidth! / 2.5),
              width: SizeConfig.screenWidth,
              child: Padding(
                padding: const EdgeInsets.only(left: 0.0, right: 0.0, top: 10.0),
                child: CustomBarChart(items: visitOverviewItems, titles: visitOverviewTitles, maxBarCount: visitOverviewMaxBarCount),
              )),
        ],
      ),
    );
  }
}

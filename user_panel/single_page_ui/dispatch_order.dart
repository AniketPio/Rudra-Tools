import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/dispatch_order_model.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/side_bar_view.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class DispatchOrderPage extends StatefulWidget {
  const DispatchOrderPage({super.key});

  @override
  State<DispatchOrderPage> createState() => _DispatchOrderPageState();
}

class _DispatchOrderPageState extends State<DispatchOrderPage> {
  bool isDataLoading = true;
  DispatchOrderModel? orderApiResponse;
  List<Result> ordersList = [];

  Future fetchOrders() async {
    setState(() {
      isDataLoading = true;
    });

    var orderApi = await CallApiRequest(apiUrl: dispatchOrderApiUrl, body: {"user_id": UserSimplePreferences.getUserId().toString()}).sendRequest();

    if (orderApi != null) {
      orderApiResponse = DispatchOrderModel.fromJson(orderApi);
      if (orderApiResponse!.success!) {
        if (ordersList.isNotEmpty) ordersList.clear();
        ordersList = orderApiResponse!.result!;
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
      await fetchOrders();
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
          text: "Dispatched Orders",
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
    );
  }

  Widget buildUi(BuildContext context) {
    if (orderApiResponse!.success!) {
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
        itemCount: ordersList.length,
        itemBuilder: (context, index) {
          Result orderItem = ordersList.elementAt(index);

          String title = orderItem.shopName!.trim();

          if (orderItem.shopName!.length > 60) {
            title = "${orderItem.shopName!.trim().substring(0, 60)}...";
          }

          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.white,
            ),
            padding: const EdgeInsets.all(10),
            margin: (index == (ordersList.length - 1)) ? EdgeInsets.only(bottom: SizeConfig.blockSizeHorizontal! * 22) : const EdgeInsets.only(bottom: 10),
            width: SizeConfig.screenWidth,
            child: Material(
            color: Colors.transparent,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: CustomText(
                text: title,
                size: 16,
                fontWeight: FontWeight.w500,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: "Total : ${orderItem.orderQuantity}",
                    size: 14,
                  ),
                  CustomText(
                    text: "On, ${orderItem.orderDate}",
                    size: 14,
                  ),
                  SizedBox(
                    height: SizeConfig.blockSizeHorizontal! * 2,
                  ),
                  const CustomText(
                    text: "Dispatch Details :",
                    size: 12,
                    color: AppColors.iconGray,
                  ),
                  CustomText(
                    text: "by, ${orderItem.distShopName} (On, ${orderItem.dispatchDate})",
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

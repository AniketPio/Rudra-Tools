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
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/order/orders_model.dart';
import 'package:adminsalesbaordnew/common_model/dropdown_model.dart' as dpm;
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/side_bar_view.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class OrdersViewPage extends StatefulWidget {
  final String customerId;

  const OrdersViewPage({super.key, this.customerId = "0"});

  @override
  State<OrdersViewPage> createState() => _OrdersViewPageState();
}

class _OrdersViewPageState extends State<OrdersViewPage> {
  bool isDataLoading = true;
  OrdersModel? ordersApiResponse;
  List<Result> ordersList = [];
  List<dpm.Result> userList = [];

  String dpSelectedUserId = "0";
  bool isSearchOptionVisible = false;

  Future fetchOrders(String userId, bool isFirstTime) async {
    setState(() {
      isDataLoading = true;
    });

    var orderApi = await CallApiRequest(apiUrl: ordersApiUrl, body: {"user_id": userId, "customer_id": widget.customerId}).sendRequest();

    if (orderApi != null) {
      ordersApiResponse = OrdersModel.fromJson(orderApi);
      if (ordersApiResponse!.success!) {
        if (ordersList.isNotEmpty) ordersList.clear();
        ordersList = ordersApiResponse!.result!;
      }
    } else {
      if (mounted) apiCallFailAlert(context, false);
    }

    if (isFirstTime && (UserSimplePreferences.getUserType().toString() != "4")) {
      var usersApi = await CallApiRequest(apiUrl: soUnderAsmApiUrl, body: {"user_id": UserSimplePreferences.getUserId().toString()}).sendRequest();
      if (usersApi != null) {
        dpm.DropdownModel usersApiResponse = dpm.DropdownModel.fromJson(usersApi);
        if (usersApiResponse.success!) {
          if (userList.isNotEmpty) userList.clear();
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
      await fetchOrders(UserSimplePreferences.getUserId().toString(), true);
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
          text: "Orders",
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
                        fetchOrders(userList.elementAt(int.parse(value!)).id.toString(), false);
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
    if (ordersApiResponse!.success!) {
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
                onTap: () {
                  bottomSheetOrderDetailsUi(context, title, orderItem.orderItems!);
                },
                contentPadding: EdgeInsets.zero,
                title: CustomText(
                  text: title,
                  size: 16,
                  fontWeight: FontWeight.w500,
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: SizeConfig.blockSizeHorizontal! * 2,
                    ),
                    CustomText(
                      text: "Date - ${orderItem.orderDate}",
                      fontWeight: FontWeight.w300,
                      size: 14,
                      color: AppColors.introDarkColor,
                    ),
                    CustomText(
                      text: "Total - ${orderItem.orderTotal}",
                      fontWeight: FontWeight.w300,
                      size: 14,
                      color: AppColors.introDarkColor,
                    ),
                  ],
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded),
              ),
            ),
          );
        });
  }

  bottomSheetOrderDetailsUi(BuildContext context, String title, List<OrderItems> orderItem) {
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
                itemCount: orderItem.length,
                itemBuilder: (context, index) {
                  OrderItems detailItem = orderItem.elementAt(index);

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
                          text: detailItem.prodName,
                          size: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            CustomText(
                              text: "Rate : ${detailItem.rate}",
                              size: 14,
                              fontWeight: FontWeight.w400,
                            ),
                            CustomText(
                              text: "Quantity : ${detailItem.quantity}",
                              size: 14,
                              fontWeight: FontWeight.w400,
                            ),
                            CustomText(
                              text: "Total : ${detailItem.total}",
                              size: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }));
      }),
    ).show();
  }
}

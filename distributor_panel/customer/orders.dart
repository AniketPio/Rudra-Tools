import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/common_model/common_model.dart';
import 'package:adminsalesbaordnew/custom_code/custom_bottom_sheet.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_elevated_button.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/distributor_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/distributor_panel/model/customer_order_model.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class DistributorCustomerOrderPage extends StatefulWidget {
  final String forDispatched;

  const DistributorCustomerOrderPage({super.key, required this.forDispatched});

  @override
  State<DistributorCustomerOrderPage> createState() => _DistributorCustomerOrderPageState();
}

class _DistributorCustomerOrderPageState extends State<DistributorCustomerOrderPage> {
  bool isDataLoading = true;
  CustomerOrderModel? ordersApiResponse;
  List<Result> ordersList = [];

  Future fetchOrders() async {
    setState(() {
      isDataLoading = true;
    });

    var orderApi = await CallApiRequest(apiUrl: customerOrdersApiUrl, body: {
      "dist_id": UserSimplePreferences.getUserId().toString(),
      "is_for_dispatch": widget.forDispatched.toString(),
    }).sendRequest();

    if (orderApi != null) {
      ordersApiResponse = CustomerOrderModel.fromJson(orderApi);
      if (ordersApiResponse!.success!) {
        if (ordersList.isNotEmpty) ordersList.clear();
        ordersList = ordersApiResponse!.result!;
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
        title: CustomText(
          text: widget.forDispatched == "0" ? "Customer Orders" : "Customer Dispatched Orders",
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
    );
  }

  Widget buildUi(BuildContext context) {
    if (ordersApiResponse!.success!) {
      return Padding(
        padding: const EdgeInsets.only(right: 10.0, left: 10.0),
        child: Column(
          children: [
            SizedBox(
              height: SizeConfig.blockSizeHorizontal! * 4,
            ),
            Expanded(child: listViewUi(context)),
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

          String title = orderItem.ordName!.trim();

          if (orderItem.ordName!.length > 60) {
            title = "${orderItem.ordName!.trim().substring(0, 60)}...";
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
                  bottomSheetOrderDetailsUi(context, title, orderItem.ordDetails!);
                },
                contentPadding: EdgeInsets.zero,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!orderItem.ordIsPlaced!)
                      const CustomText(
                        text: "New",
                        size: 10,
                        fontWeight: FontWeight.w300,
                        color: AppColors.link,
                      ),
                    CustomText(
                      text: title,
                      size: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ],
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: SizeConfig.blockSizeHorizontal! * 2,
                    ),
                    CustomText(
                      text: "Date : ${orderItem.ordDate}",
                      fontWeight: FontWeight.w300,
                      size: 14,
                      color: AppColors.introDarkColor,
                    ),
                    CustomText(
                      text: "Total : ${orderItem.ordTotal}",
                      fontWeight: FontWeight.w300,
                      size: 14,
                      color: AppColors.introDarkColor,
                    ),
                    const Divider(
                      thickness: 0.5,
                      color: AppColors.barBg,
                    ),
                    if (widget.forDispatched == "0")
                      CustomElevatedButton(
                          onPressed: () async {
                            showDispatchAlertDialog(context,orderItem);
                          },
                          fixedSizeWidth: 1.1,
                          textTitle: "Dispatch It"),
                    if (widget.forDispatched == "1")
                      CustomText(
                        text: "Dispatched On : ${orderItem.ordDispatchDate}",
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

  Future<void> callDispatchOrder(Result orderItem) async {
    customLoadingAlert(context);
    var dispatchOrderApi = await CallApiRequest(apiUrl: dispatchOrderApiUrl, body: {"order_id": orderItem.ordId}).sendRequest();
    if (mounted) Navigator.of(context).pop();

    if (dispatchOrderApi != null) {
      CommonModel dispatchOrderApiResponse = CommonModel.fromJson(dispatchOrderApi);

      if (dispatchOrderApiResponse.success!) {
        toast(dispatchOrderApiResponse.msg!, AppColors.success, AppColors.white, 16);
        fetchOrders();
      }
    } else {
      if (mounted) apiCallFailAlert(context, false);
    }
  }

  void showDispatchAlertDialog(BuildContext context,Result orderItem) {
    showDialog(
      context: context,
      builder: (BuildContext alertContext) {
        return AlertDialog(
          title: const Text("Dispatch Customer Order"),
          content: const Text("Are you sure you want to Dispatch?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(alertContext);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(alertContext);
                callDispatchOrder(orderItem);
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  bottomSheetOrderDetailsUi(BuildContext context, String title, List<OrdDetails> orderItem) {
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
                  OrdDetails detailItem = orderItem.elementAt(index);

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
                          text: "${detailItem.name} (${detailItem.code})",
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
                              text: "Quantity : ${detailItem.qty}",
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

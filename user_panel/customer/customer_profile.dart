import 'package:adminsalesbaordnew/projects/rudra/user_panel/quotation/view.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_bottom_sheet.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_elevated_button.dart';
import 'package:adminsalesbaordnew/custom_code/custom_expansion_tile.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_image_view.dart';
import 'package:adminsalesbaordnew/custom_code/custom_popup_menu.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/customer/modification.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/customer/customer_profile_model.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/order/modification.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/order/view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/side_bar_view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/visit/modification.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/visit/view.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomerProfilePage extends StatefulWidget {
  final String customerId;
  final String pageTypeId;
  final String attendance;

  const CustomerProfilePage({super.key, required this.customerId, required this.pageTypeId, required this.attendance});

  @override
  State<CustomerProfilePage> createState() => _CustomerProfilePageState();
}

class _CustomerProfilePageState extends State<CustomerProfilePage> {
  bool isDataLoading = true;
  CustomerProfileModel? customerProfileApiResponse;
  List<Result> customerProfileList = [];

  ExpansibleController etcCustomerProfile = ExpansibleController();
  int currentTabIndex = 0;

  String dpSelectedUserId = "0";
  bool isThisVisitJoined = false;

  String dpSelectedRegisterOptionId = "0";
  String dpSelectedPromotionType = "0";
  TextEditingController teRegisterDescription = TextEditingController();

  fetchCustomerProfileData() async {
    setState(() {
      isDataLoading = true;
    });

    var customersApi = await CallApiRequest(
        apiUrl: widget.pageTypeId == "1" ? dealerProfileApiResponse : customerProfileApiUrl,
        body: {
          "customer_id": widget.customerId,
          "user_id": UserSimplePreferences.getUserId().toString()
        }
    ).sendRequest();

    if (customersApi != null) {
      customerProfileApiResponse = CustomerProfileModel.fromJson(customersApi);
      if (customerProfileApiResponse!.success!) {
        if (customerProfileList.isNotEmpty) {
          customerProfileList.clear();
        }
        customerProfileList = customerProfileApiResponse!.result!;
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
      await fetchCustomerProfileData();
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
        title: const CustomText(text: "Profile", fontWeight: FontWeight.w600, color: AppColors.white),
        actions: [
          if (!isDataLoading)
            IconButton(
              onPressed: () async {
                bool isDataUpdated = await customNavigation(
                  context,
                  CustomerModificationPage(
                    pageTitle: customerProfileApiResponse!.result!.elementAt(0).typeName.toString(),
                    pageTypeId: int.parse(customerProfileApiResponse!.result!.elementAt(0).typeId.toString()),
                    customerID: customerProfileApiResponse!.result!.elementAt(0).id.toString(),
                  ),
                  true,
                );

                if (isDataUpdated) {
                  fetchCustomerProfileData();
                }
              },
              icon: const Icon(Icons.edit),
            ),
        ],
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
      bottomNavigationBar: isDataLoading
          ? null
          : SafeArea(
              child: Container(
                height: Responsive.isMobile(context) ? (SizeConfig.blockSizeHorizontal! * 16) : (SizeConfig.blockSizeVertical! * 6),
                padding: EdgeInsets.zero,
                decoration: const BoxDecoration(boxShadow: [BoxShadow(color: AppColors.barBg, blurRadius: 20)]),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    if(widget.attendance == "in")
                    InkWell(
                      hoverColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      focusColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      onTap: () async {
                        bool isDataUpdated = await customNavigation(context, VisitModificationPage(customerId: widget.customerId), true);
                        if (isDataUpdated) {
                          fetchCustomerProfileData();
                        }
                      },
                      child: Container(
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.only(topLeft: Radius.circular(15.0)),
                          color: AppColors.secondary,
                        ),
                        height: Responsive.isMobile(context) ? double.infinity : SizeConfig.blockSizeVertical! * 6,
                        width: SizeConfig.screenWidth! / 2,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(Icons.handshake, color: AppColors.black),
                            CustomText(text: " Mark Visit", size: 16, color: AppColors.black),
                          ],
                        ),
                      ),
                    ),
                    InkWell(
                      hoverColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      focusColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      onTap: () async {
                        bool isDataUpdated = await customNavigation(context, OrderModificationPage(customerId: widget.customerId, pageTypeId: widget.pageTypeId,), true) ?? false;
                        if (isDataUpdated) {
                          fetchCustomerProfileData();
                        }
                      },
                      child: Container(
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.only(topRight: Radius.circular(15.0)),
                          color: AppColors.primary,
                        ),
                        height: Responsive.isMobile(context) ? double.infinity : SizeConfig.blockSizeVertical! * 6,
                        width: widget.attendance == "in" ? SizeConfig.screenWidth! / 2 : SizeConfig.screenWidth!,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(Icons.shopping_cart, color: AppColors.white),
                            CustomText(text: " Add Order", size: 16, color: AppColors.white),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget buildUi(BuildContext context) {
    if (customerProfileApiResponse!.success!) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!Responsive.isMobile(context)) const SideBarViewPage(),
          if (!Responsive.isMobile(context)) const SizedBox(width: 15),
          Expanded(child: customerProfileUi(context)),
        ],
      );
    } else {
      return const Center(
        child: CustomText(text: "No Record Found", size: 16, fontWeight: FontWeight.w300, color: AppColors.iconGray),
      );
    }
  }

  Widget customerProfileUi(BuildContext context) {
    Result customerItem = customerProfileList.elementAt(0);
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(right: 10.0, left: 10.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
            shopInformationNewUi(context, customerItem),
            SizedBox(height: SizeConfig.blockSizeHorizontal! * 6),
            Row(
              mainAxisAlignment: widget.pageTypeId != "1" ? MainAxisAlignment.spaceBetween:MainAxisAlignment.end,
              children: [
                if(widget.pageTypeId != "1")
                  TextButton.icon(
                    onPressed: () =>
                        customNavigation(context, QuotationViewPage(shopId: widget.customerId ), true),
                    label: CustomText(text: "Quotation", size: 16, fontWeight: FontWeight.w300, color: AppColors.primary),
                  ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.all(10.0),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0), color: AppColors.white),
                    child: CustomPopupMenu(mainChild: const Icon(Icons.filter_list), toolTip: "Filter", menuList: [tabOptionUi(context, "Visits", 0), tabOptionUi(context, "Orders", 1)]),
                  ),
                ),
              ],
            ),
            SizedBox(height: SizeConfig.blockSizeHorizontal! * 2),
            if (currentTabIndex == 0 && (customerProfileApiResponse!.result!.elementAt(0).visitData != null)) visitsUi(context, customerItem),
            if (currentTabIndex == 1 && (customerProfileApiResponse!.result!.elementAt(0).orderData != null)) ordersUi(context, customerItem),
          ],
        ),
      ),
    );
  }

  Widget shopInformationNewUi(BuildContext context, Result customerItem) {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: AppColors.white),
      padding: const EdgeInsets.all(10),
      width: SizeConfig.screenWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
              color: Colors.transparent,
              child: Material(
            color: Colors.transparent,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: customerItem.image != ""
                  ? InkWell(
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      focusColor: Colors.transparent,
                      onTap: () {
                        imageView(context, false, null, customerItem.image);
                      },
                      child: CustomImageView(url: customerItem.image, height: SizeConfig.blockSizeVertical! * (Responsive.isMobile(context) ? 6 : 4), width: SizeConfig.blockSizeVertical! * (Responsive.isMobile(context) ? 6 : 4)),
                    )
                  : null,
              title: CustomText(text: customerItem.shop, size: 16, fontWeight: FontWeight.w500, overflow: TextOverflow.visible),
              subtitle: CustomText(text: customerItem.owner, size: 12, color: AppColors.iconGray),
              trailing: IconButton(
                padding: EdgeInsets.zero,
                onPressed: () {
                  infoAlert(context, customerItem);
                },
                icon: const Icon(Icons.info),
              ),
            ),
          ),
          ),
          if (customerItem.contact != null)
            Row(
              children: [
                InkWell(
                  onTap: () {
                    launchUrl(Uri.parse("tel:${customerItem.contact}"));
                  },
                  child: CustomText(text: customerItem.contact, size: 14, fontWeight: FontWeight.w400, color: AppColors.link),
                ),
              ],
            ),
          if (customerItem.address != null) SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
          if (customerItem.address != null)
            InkWell(
              onTap: () {
                launchUrl(Uri.parse("https://www.google.com/maps/dir/?api=1&travelmode=driving&layer=traffic&destination=${customerItem.latitude},${customerItem.longitude}"));
              },
              child: CustomText(text: customerItem.address, size: 14, fontWeight: FontWeight.w400, color: AppColors.link),
            ),
        ],
      ),
    );
  }

  Widget shopInformationUi(BuildContext context, Result customerItem) {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: AppColors.white),
      padding: const EdgeInsets.all(10),
      width: SizeConfig.screenWidth,
      child: Material(
        color: Colors.transparent,
        child: CustomExpansionTile(
          initiallyExpanded: true,
          controller: etcCustomerProfile,
          title: CustomText(text: customerItem.shop, size: 16, fontWeight: FontWeight.w500),
          leading: null,
          subtitle: null,
          children: [
            subDetailsUi(Icons.person_pin_rounded, customerItem.owner!, null),
            subDetailsUi(Icons.work, customerItem.typeName!, null),
            if (customerItem.contact != null)
              Material(
              color: Colors.transparent,
              child: ListTile(
                leading: const Icon(Icons.phone),
                title: Row(
                  children: [
                    InkWell(
                      onTap: () {
                        launchUrl(Uri.parse("tel:${customerItem.contact}"));
                      },
                      child: CustomText(text: customerItem.contact, size: 14, fontWeight: FontWeight.w400, color: AppColors.link),
                    ),
                  ],
                ),
              ),
              ),
            if (customerItem.areaName != null) subDetailsUi(Icons.location_city, customerItem.areaName!, null),
            if (customerItem.address != null)
              subDetailsUi(Icons.location_on_rounded, customerItem.address!, () {
                launchUrl(Uri.parse("https://www.google.com/maps/dir/?api=1&travelmode=driving&layer=traffic&destination=${customerItem.latitude},${customerItem.longitude}"));
              }),
            subDetailsUi(Icons.person_add_alt_1_rounded, "${customerItem.addedByName!}\n${customerItem.addedDate!}", null),
          ],
        ),
      ),
    );
  }

  Widget subDetailsUi(IconData leading, String title, Function()? onTap) {
    return Material(
            color: Colors.transparent,
            child: ListTile(
      onTap: onTap,
      leading: Icon(leading),
      title: CustomText(text: title, size: 14, fontWeight: FontWeight.w400, color: onTap != null ? AppColors.link : AppColors.black),
            ),
            );
  }

  CustomPopupMenuItem tabOptionUi(BuildContext context, String title, int index) {
    return CustomPopupMenuItem(
      context: context,
      title: title,
      isTrailing: false,
      isOtherWidget: true,
      otherWidget: SizedBox(
        width: SizeConfig.screenWidth! / 3,
        child: Material(
            color: Colors.transparent,
            child: ListTile(
          onTap: () {
            setState(() {
              currentTabIndex = index;
              Navigator.of(context).pop();
            });
          },
          title: CustomText(text: title, fontWeight: FontWeight.w600, color: AppColors.black, size: 16),
          trailing: (currentTabIndex == index) ? const Icon(Icons.check, color: AppColors.iconGray) : null,
        ),
      ),
      ),
    );
  }

  Widget visitsUi(BuildContext context, Result customerItem) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, right: 8.0),
      child: Column(
        children: [
          if (customerItem.totalVisits != "0")
            Material(
            color: Colors.transparent,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: CustomText(text: "Total Visits : ${customerItem.totalVisits}", size: 16, fontWeight: FontWeight.w500),
              subtitle: const CustomText(text: "Last 5 records", size: 14, color: AppColors.iconGray, fontWeight: FontWeight.w300),
              trailing: InkWell(
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                highlightColor: Colors.transparent,
                splashColor: Colors.transparent,
                onTap: () {
                  customNavigation(context, VisitViewPage(customerId: customerItem.id!, attendanceStatus: "in"), true);
                },
                child: const CustomText(text: "View All", color: AppColors.link, size: 14),
              ),
            ),
            ),
          visitListUi(context),
        ],
      ),
    );
  }

  Widget visitListUi(BuildContext context) {
    List<VisitData> visitList = customerProfileApiResponse!.result!.elementAt(0).visitData!;
    if (visitList.isNotEmpty) {
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: visitList.length,
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0), color: AppColors.white),
            margin: const EdgeInsets.only(bottom: 10.0),
            child: Material(
            color: Colors.transparent,
            child: ListTile(
              title: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CustomText(text: visitList.elementAt(index).date, size: 14),
                  Flexible(
                    child: CustomText(text: ", by ${visitList.elementAt(index).addedByName}", size: 14, color: AppColors.iconGray, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [if (visitList.elementAt(index).note != null) CustomText(text: "${visitList.elementAt(index).note}", fontWeight: FontWeight.w300, size: 14)],
              ),
            ),
            ),
          );
        },
      );
    } else {
      return const Center(
        child: Padding(
          padding: EdgeInsets.only(top: 10.0),
          child: CustomText(text: "No Record Found", size: 16, fontWeight: FontWeight.w300, color: AppColors.iconGray),
        ),
      );
    }
  }

  Widget ordersUi(BuildContext context, Result customerItem) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, right: 8.0),
      child: Column(
        children: [
          if (customerItem.totalOrders != "0")
            Material(
            color: Colors.transparent,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: CustomText(text: "Total Orders : ${customerItem.totalOrders}", size: 16, fontWeight: FontWeight.w500),
              subtitle: const CustomText(text: "Last 5 records", size: 14, color: AppColors.iconGray, fontWeight: FontWeight.w300),
              trailing: InkWell(
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                highlightColor: Colors.transparent,
                splashColor: Colors.transparent,
                onTap: () {
                  customNavigation(context, OrdersViewPage(customerId: customerItem.id!), true);
                },
                child: const CustomText(text: "View All", color: AppColors.link, size: 14),
              ),
            ),
            ),
          orderListUi(context),
        ],
      ),
    );
  }

  Widget orderListUi(BuildContext context) {
    List<OrderData> orderList = customerProfileApiResponse!.result!.elementAt(0).orderData!;

    if (orderList.isNotEmpty) {
      return ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: orderList.length,
        itemBuilder: (context, index) {
          OrderData orderItem = orderList.elementAt(index);

          return Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: AppColors.white),
            padding: const EdgeInsets.all(10),
            margin: (index == (orderList.length - 1)) ? EdgeInsets.only(bottom: SizeConfig.blockSizeHorizontal! * 22) : const EdgeInsets.only(bottom: 10),
            width: SizeConfig.screenWidth,
            child: Material(
            color: Colors.transparent,
            child: ListTile(
              onTap: () {
                bottomSheetOrderDetailsUi(context, orderItem.date!.trim(), orderItem.details!);
              },
              contentPadding: EdgeInsets.zero,
              title: CustomText(text: orderItem.date!.trim(), size: 16, fontWeight: FontWeight.w500),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: SizeConfig.blockSizeHorizontal! * 2),
                  CustomText(text: "Total - ${orderItem.total}", fontWeight: FontWeight.w300, size: 14, color: AppColors.introDarkColor),
                ],
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded),
            ),
            ),
          );
        },
      );
    } else {
      return const Center(
        child: Padding(
          padding: EdgeInsets.only(top: 10.0),
          child: CustomText(text: "No Record Found", size: 16, fontWeight: FontWeight.w300, color: AppColors.iconGray),
        ),
      );
    }
  }

  infoAlert(BuildContext context, Result customerItem) {
    AlertDialog alert = AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      title: const Center(
        child: CustomText(text: "Details", fontWeight: FontWeight.w600),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: SizeConfig.blockSizeHorizontal! * 2),
          subDetailsUi(Icons.work, "${customerItem.typeName!} ${(customerItem.subTypeId.toString() != "0") ? "(${customerItem.subTypeName!})" : ""}", null),
          if (customerItem.areaName != null) subDetailsUi(Icons.location_city, customerItem.areaName!, null),
          subDetailsUi(Icons.person_add_alt_1_rounded, customerItem.addedByName!, null),
          subDetailsUi(Icons.calendar_month, customerItem.addedDate!, null),
          SizedBox(height: SizeConfig.blockSizeHorizontal! * 2),
          CustomElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            fixedSizeWidth: 1,
            backgroundColor: AppColors.error,
            textTitle: "Close",
          ),
        ],
      ),
    );
    showDialog(
      useSafeArea: true,
      useRootNavigator: false,
      barrierDismissible: true,
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  bottomSheetOrderDetailsUi(BuildContext context, String title, List<Details> orderItem) {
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
      widget: StatefulBuilder(
        builder: (BuildContext context, StateSetter setStateSet) {
          return Padding(
            padding: Responsive.isMobile(context) ? EdgeInsets.zero : const EdgeInsets.only(left: 20.0, right: 20.0),
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: orderItem.length,
              itemBuilder: (context, index) {
                Details detailItem = orderItem.elementAt(index);

                return Container(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: AppColors.barBg),
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 10),
                  width: SizeConfig.screenWidth,
                  child: Material(
            color: Colors.transparent,
            child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: CustomText(text: detailItem.productName, size: 16, fontWeight: FontWeight.w500),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        CustomText(text: "Rate : ${detailItem.rate}", size: 14, fontWeight: FontWeight.w400),
                        CustomText(text: "Quantity : ${detailItem.quantity}", size: 14, fontWeight: FontWeight.w400),
                        CustomText(text: "Total : ${detailItem.total}", size: 14, fontWeight: FontWeight.w400),
                      ],
                    ),
                  ),
                  ),
                );
              },
            ),
          );
        },
      ),
    ).show();
  }
}

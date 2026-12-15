import 'dart:developer';

import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/customer/dealer_fetch_model.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/customer/customer_profile.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/customer/modification.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/side_bar_view.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class DealerPage extends StatefulWidget {
  final String pageTitle;
  final int pageTypeId;
  final String attendance;

  const DealerPage({super.key, required this.pageTitle, required this.pageTypeId, required this.attendance});

  @override
  State<DealerPage> createState() => _DealerPageState();
}

class _DealerPageState extends State<DealerPage> {
  TextEditingController teCustomerFilter = TextEditingController();

  bool isDataLoading = true, isSearchOptionVisible = false;
  DealerFetch? customerApiResponse;
  List<Result> customerResult = [];
  List<Result> filteredCustomerResult = [];

  fetchCustomerData() async {
    setState(() {
      isDataLoading = true;
    });

    var customersApi = await CallApiRequest(
      apiUrl: dealerFetchApiUrl,
      body: {
        "user_id": UserSimplePreferences.getUserId().toString(),
        "area": UserSimplePreferences.getAreaId().toString(),
        "route": UserSimplePreferences.getRouteId().toString(),
        "customer_type": widget.pageTypeId.toString(),
      },
    ).sendRequest();

    if (customersApi != null) {
      customerApiResponse = DealerFetch.fromJson(customersApi);
      if (customerApiResponse!.success!) {
        if (customerResult.isNotEmpty) customerResult.clear();
        if (filteredCustomerResult.isNotEmpty) filteredCustomerResult.clear();

        customerResult = customerApiResponse!.result!;
        filteredCustomerResult = customerResult;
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
    log("attendance: ${widget.attendance}");

    Future.delayed(Duration.zero, () async {
      await fetchCustomerData();
    });

    teCustomerFilter.addListener(() {
      String searchText = teCustomerFilter.text.trim().toLowerCase();
      setState(() {
        filteredCustomerResult = customerResult.where((item) {
          return item.distShopName.toString().toLowerCase().contains(searchText) ||
              item.distContact.toString().toLowerCase().contains(searchText) ||
              item.distName.toString().toLowerCase().contains(searchText);
        }).toList();
      });
    });
  }

  @override
  void dispose() {
    teCustomerFilter.dispose();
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
        title: CustomText(text: widget.pageTitle, fontWeight: FontWeight.w600, color: AppColors.white),
        bottom: isSearchOptionVisible
            ? PreferredSize(
                preferredSize: Size.fromHeight(
                  SizeConfig.blockSizeHorizontal! * (Responsive.isMobile(context) ? 18 : 8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CustomTextField(
                    controller: teCustomerFilter,
                    context: context,
                    errorMsg: "",
                    isLabelVisible: false,
                    labelText: "",
                    hintText: "Search...",
                    inputType: TextInputType.text,
                    actionType: TextInputAction.done,
                  ),
                ),
              )
            : null,
        actions: [
          IconButton(
            onPressed: () {
              fetchCustomerData();
            },
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                isSearchOptionVisible = !isSearchOptionVisible;
              });
            },
            icon: isSearchOptionVisible ? const Icon(Icons.close_rounded) : const Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
      floatingActionButton: isDataLoading
          ? null
          : widget.attendance != "in"
          ? null
          : FloatingActionButton(
              onPressed: () async {
                bool isDataSaved =
                    await customNavigation(
                      context,
                      CustomerModificationPage(
                        pageTypeId: widget.pageTypeId,
                        pageTitle: widget.pageTypeId == 1
                            ? "Add Dealer"
                            : widget.pageTypeId == 2
                            ? "Add Sub-dealer"
                            : widget.pageTypeId == 3
                            ? "Add Customer"
                            : "",
                        customerID: "0",
                      ),
                      true,
                    ) ??
                    false;

                if (isDataSaved) {
                  fetchCustomerData();
                }
              },
              child: const Icon(Icons.add),
            ),
    );
  }

  Widget buildUi(BuildContext context) {
    if (customerApiResponse!.success!) {
      return Padding(
        padding: const EdgeInsets.only(right: 10.0, left: 10.0),
        child: Row(
          children: [
            if (!Responsive.isMobile(context)) const SideBarViewPage(),
            if (!Responsive.isMobile(context)) const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
                  CustomText(
                    text:
                        "${customerApiResponse!.visited} Visited / ${customerApiResponse!.unvisited} Unvisited",
                    size: 14,
                  ),
                  SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
                  Expanded(child: customListView(context)),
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

  Widget customListView(BuildContext context) {
    return ListView.builder(
      itemCount: filteredCustomerResult.length,
      itemBuilder: (context, index) {
        var customerItem = filteredCustomerResult.elementAt(index);

        String title = customerItem.distShopName!.trim();

        if (customerItem.distShopName!.length > 70) {
          title = "${customerItem.distShopName!.trim().substring(0, 70)}...";
        }

        return InkWell(
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          highlightColor: Colors.transparent,
          splashColor: Colors.transparent,
          onTap: () {
            customNavigation(
              context,
              CustomerProfilePage(
                customerId: customerItem.distId!,
                pageTypeId: widget.pageTypeId.toString(),
                attendance: widget.attendance,
              ),
              true,
            );
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: customerItem.isVisited! ? AppColors.success : AppColors.error,
            ),
            margin: const EdgeInsets.only(bottom: 10.0),
            padding: const EdgeInsets.only(left: 6.0),
            child: Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: AppColors.white),
              padding: const EdgeInsets.only(left: 10.0),
              child: Material(
                color: Colors.transparent,
                child: ListTile(
                  onTap: null,
                  contentPadding: EdgeInsets.zero,
                  title: CustomText(text: title, size: 14, fontWeight: FontWeight.w600),
                  subtitle: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: SizeConfig.blockSizeHorizontal! * 2),
                      CustomText(text: customerItem.distContact, size: 12, fontWeight: FontWeight.w400),
                      // if (customerItem.customerSubType.toString() != "")
                      //   CustomText(
                      //     text: "Type : ${customerItem.customerSubType}",
                      //     size: 12,
                      //     fontWeight: FontWeight.w400,
                      //   ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/customer/customer_model.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class SearchCustomerPage extends StatefulWidget {
  const SearchCustomerPage({super.key});

  @override
  State<SearchCustomerPage> createState() => _SearchCustomerPage();
}

class _SearchCustomerPage extends State<SearchCustomerPage> {
  TextEditingController teCustomerFilter = TextEditingController();

  bool isDataLoading = true, isSearchOptionVisible = false;
  CustomerModel? customerApiResponse;
  List<Result> customerResult = [];
  List<Result> filteredCustomerResult = [];

  fetchCustomerData() async {
    setState(() {
      isDataLoading = true;
    });

    var customerApi = await CallApiRequest(apiUrl: customersApiUrl, body: {
      "user_id": UserSimplePreferences.getUserId().toString(),
      "area": UserSimplePreferences.getAreaId().toString(),
      "route": UserSimplePreferences.getRouteId().toString(),
      "customer_type": "2,3",
    }).sendRequest();

    if (customerApi != null) {
      customerApiResponse = CustomerModel.fromJson(customerApi);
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
    Future.delayed(Duration.zero, () async {
      await fetchCustomerData();
    });

    teCustomerFilter.addListener(() {
      String searchText = teCustomerFilter.text.trim().toLowerCase();
      setState(() {
        filteredCustomerResult = customerResult.where((item) {
          return item.customerShopName.toString().toLowerCase().contains(searchText) || item.customerName.toString().toLowerCase().contains(searchText) || item.customerContact.toString().toLowerCase().contains(searchText);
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
        title: const CustomText(
          text: "Select Customer",
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
    );
  }

  Widget buildUi(BuildContext context) {
    if (customerApiResponse!.success!) {
      return Padding(
        padding: const EdgeInsets.only(right: 10.0, left: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(
              height: SizeConfig.blockSizeHorizontal! * 4,
            ),
            CustomTextField(controller: teCustomerFilter, context: context, errorMsg: "", isLabelVisible: false, labelText: "", hintText: "Search...", inputType: TextInputType.text, actionType: TextInputAction.done),
            SizedBox(
              height: SizeConfig.blockSizeHorizontal! * 4,
            ),
            Expanded(child: customListView(context)),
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

          String title = customerItem.customerShopName!.trim();

          if (customerItem.customerShopName!.length > 70) {
            title = "${customerItem.customerShopName!.trim().substring(0, 70)}...";
          }

          return InkWell(
            focusColor: Colors.transparent,
            hoverColor: Colors.transparent,
            highlightColor: Colors.transparent,
            splashColor: Colors.transparent,
            onTap: () {
              Navigator.of(context).pop({"customer_id": customerItem.customerId, "customer_name": customerItem.customerShopName});
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: AppColors.white,
              ),
              padding: const EdgeInsets.only(left: 10.0),
              margin: const EdgeInsets.only(bottom: 10.0),
              child: Material(
            color: Colors.transparent,
            child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: CustomText(
                  text: "$title (${customerItem.customerType})",
                  size: 14,
                  fontWeight: FontWeight.w600,
                ),
                subtitle: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: customerItem.customerContact,
                      size: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ],
                ),
              ),
            ),
            ),
          );
        });
  }
}

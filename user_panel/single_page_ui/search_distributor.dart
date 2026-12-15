import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/distributor_model.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class SearchDistributorPage extends StatefulWidget {
  const SearchDistributorPage({super.key});

  @override
  State<SearchDistributorPage> createState() => _SearchDistributorPage();
}

class _SearchDistributorPage extends State<SearchDistributorPage> {
  TextEditingController teDistributorFilter = TextEditingController();

  bool isDataLoading = true, isSearchOptionVisible = false;
  DistributorModel? distributorApiResponse;
  List<Result> distributorResult = [];
  List<Result> filteredDistributorResult = [];

  fetchDistributorData() async {
    setState(() {
      isDataLoading = true;
    });

    var distributorApi = await CallApiRequest(apiUrl: distributorApiUrl, body: {
      // "user_id": UserSimplePreferences.getUserId().toString(),
      // "user_type": UserSimplePreferences.getUserType().toString(),
      "area": UserSimplePreferences.getAreaId().toString()
    }).sendRequest();

    if (distributorApi != null) {
      distributorApiResponse = DistributorModel.fromJson(distributorApi);
      if (distributorApiResponse!.success!) {
        if (distributorResult.isNotEmpty) distributorResult.clear();
        if (filteredDistributorResult.isNotEmpty) filteredDistributorResult.clear();

        distributorResult = distributorApiResponse!.result!;
        filteredDistributorResult = distributorResult;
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
      await fetchDistributorData();
    });

    teDistributorFilter.addListener(() {
      String searchText = teDistributorFilter.text.trim().toLowerCase();
      setState(() {
        filteredDistributorResult = distributorResult.where((item) {
          return item.value.toString().toLowerCase().contains(searchText);
        }).toList();
      });
    });
  }

  @override
  void dispose() {
    teDistributorFilter.dispose();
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
          text: "Select Distributor",
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
    );
  }

  Widget buildUi(BuildContext context) {
    if (distributorApiResponse!.success!) {
      return Padding(
        padding: const EdgeInsets.only(right: 10.0, left: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(
              height: SizeConfig.blockSizeHorizontal! * 4,
            ),
            CustomTextField(controller: teDistributorFilter, context: context, errorMsg: "", isLabelVisible: false, labelText: "", hintText: "Search...", inputType: TextInputType.text, actionType: TextInputAction.done),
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
        itemCount: filteredDistributorResult.length,
        itemBuilder: (context, index) {
          var distributorItem = filteredDistributorResult.elementAt(index);

          String title = distributorItem.value!.trim();

          if (distributorItem.value!.length > 70) {
            title = "${distributorItem.value!.trim().substring(0, 70)}...";
          }

          return InkWell(
            focusColor: Colors.transparent,
            hoverColor: Colors.transparent,
            highlightColor: Colors.transparent,
            splashColor: Colors.transparent,
            onTap: () {
              Navigator.of(context).pop({"distributor_id": distributorItem.id, "distributor_name": distributorItem.value});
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
                  text: title,
                  size: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ),
          );
        });
  }
}

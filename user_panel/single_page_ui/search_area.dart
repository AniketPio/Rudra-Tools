import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/area_model.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class SearchAreaPage extends StatefulWidget {
  const SearchAreaPage({super.key});

  @override
  State<SearchAreaPage> createState() => _SearchAreaPage();
}

class _SearchAreaPage extends State<SearchAreaPage> {
  TextEditingController teAreaFilter = TextEditingController();

  bool isDataLoading = true, isSearchOptionVisible = false;
  AreaModel? areaApiResponse;
  List<Result> areaResult = [];
  List<Result> filteredAreaResult = [];

  fetchAreaData() async {
    setState(() {
      isDataLoading = true;
    });

    var areaApi = await CallApiRequest(apiUrl: areaApiUrl, requestType: 1, body: {
      "user_id": UserSimplePreferences.getUserId().toString(),
      "user_type": UserSimplePreferences.getUserType().toString(),
    }).sendRequest();

    if (areaApi != null) {
      areaApiResponse = AreaModel.fromJson(areaApi);
      if (areaApiResponse!.success!) {
        if (areaResult.isNotEmpty) areaResult.clear();
        if (filteredAreaResult.isNotEmpty) filteredAreaResult.clear();

        areaResult = areaApiResponse!.result!;
        filteredAreaResult = areaResult;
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
      await fetchAreaData();
    });

    teAreaFilter.addListener(() {
      String searchText = teAreaFilter.text.trim().toLowerCase();
      setState(() {
        filteredAreaResult = areaResult.where((item) {
          return item.value.toString().toLowerCase().contains(searchText);
        }).toList();
      });
    });
  }

  @override
  void dispose() {
    teAreaFilter.dispose();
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
          text: "Select Area",
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
    );
  }

  Widget buildUi(BuildContext context) {
    if (areaApiResponse!.success!) {
      return Padding(
        padding: const EdgeInsets.only(right: 10.0, left: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(
              height: SizeConfig.blockSizeHorizontal! * 4,
            ),
            CustomTextField(controller: teAreaFilter, context: context, errorMsg: "", isLabelVisible: false, labelText: "", hintText: "Search...", inputType: TextInputType.text, actionType: TextInputAction.done),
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
        itemCount: filteredAreaResult.length,
        itemBuilder: (context, index) {
          var areaItem = filteredAreaResult.elementAt(index);

          String title = areaItem.value!.trim();

          if (areaItem.value!.length > 70) {
            title = "${areaItem.value!.trim().substring(0, 70)}...";
          }

          return InkWell(
            focusColor: Colors.transparent,
            hoverColor: Colors.transparent,
            highlightColor: Colors.transparent,
            splashColor: Colors.transparent,
            onTap: () {
              Navigator.of(context).pop({"area_id": areaItem.id, "area_name": areaItem.value, "route_id": areaItem.routeId});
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

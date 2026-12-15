import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/merchandise/merchandise_model.dart';

class SearchMerchandisePage extends StatefulWidget {
  const SearchMerchandisePage({super.key});

  @override
  State<SearchMerchandisePage> createState() => _SearchMerchandisePage();
}

class _SearchMerchandisePage extends State<SearchMerchandisePage> {
  TextEditingController teMerchandiseFilter = TextEditingController();

  bool isDataLoading = true, isSearchOptionVisible = false;
  MerchandiseModel? merchandiseApiResponse;
  List<Result> merchandiseResult = [];
  List<Result> filteredMerchandiseResult = [];

  fetchMerchandiseData() async {
    setState(() {
      isDataLoading = true;
    });

    var merchandiseApi = await CallApiRequest(apiUrl: merchandiseApiUrl, requestType: 1, body: {}).sendRequest();

    if (merchandiseApi != null) {
      merchandiseApiResponse = MerchandiseModel.fromJson(merchandiseApi);
      if (merchandiseApiResponse!.success!) {
        if (merchandiseResult.isNotEmpty) merchandiseResult.clear();
        if (filteredMerchandiseResult.isNotEmpty) filteredMerchandiseResult.clear();

        merchandiseResult = merchandiseApiResponse!.result!;
        filteredMerchandiseResult = merchandiseResult;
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
      await fetchMerchandiseData();
    });

    teMerchandiseFilter.addListener(() {
      String searchText = teMerchandiseFilter.text.trim().toLowerCase();
      setState(() {
        filteredMerchandiseResult = merchandiseResult.where((item) {
          return item.value.toString().toLowerCase().contains(searchText);
        }).toList();
      });
    });
  }

  @override
  void dispose() {
    teMerchandiseFilter.dispose();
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
          text: "Select Merchandise",
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
    );
  }

  Widget buildUi(BuildContext context) {
    if (merchandiseApiResponse!.success!) {
      return Padding(
        padding: const EdgeInsets.only(right: 10.0, left: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(
              height: SizeConfig.blockSizeHorizontal! * 4,
            ),
            CustomTextField(controller: teMerchandiseFilter, context: context, errorMsg: "", isLabelVisible: false, labelText: "", hintText: "Search...", inputType: TextInputType.text, actionType: TextInputAction.done),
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
        itemCount: filteredMerchandiseResult.length,
        itemBuilder: (context, index) {
          var merchandiseItem = filteredMerchandiseResult.elementAt(index);

          String title = merchandiseItem.value!.trim();

          if (merchandiseItem.value!.length > 70) {
            title = "${merchandiseItem.value!.trim().substring(0, 70)}...";
          }

          return InkWell(
            focusColor: Colors.transparent,
            hoverColor: Colors.transparent,
            highlightColor: Colors.transparent,
            splashColor: Colors.transparent,
            onTap: () {
              Navigator.of(context).pop({"merchandise_id": merchandiseItem.id, "merchandise_name": merchandiseItem.value});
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

import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart' show SizeConfig;
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/route_model.dart';
import 'package:material_ui/material_ui.dart';

class SearchRoutePage extends StatefulWidget {
  final String areaId;

  const SearchRoutePage({super.key, required this.areaId});

  @override
  State<SearchRoutePage> createState() => _SearchRoutePageState();
}

class _SearchRoutePageState extends State<SearchRoutePage> {
  TextEditingController teRouteFilter = TextEditingController();

  bool isDataLoading = true, isSearchOptionVisible = false;
  RouteModel? routeApiResponse;
  List<Routes> routeResult = [];
  List<Routes> filteredRouteResult = [];

  fetchAreaData() async {
    setState(() {
      isDataLoading = true;
    });

    var areaApi = await CallApiRequest(apiUrl: routeApiUrl, requestType: 1, body: {"area_id": widget.areaId}).sendRequest();

    if (areaApi != null) {
      routeApiResponse = RouteModel.fromJson(areaApi);
      if (routeApiResponse!.success!) {
        if (routeResult.isNotEmpty) routeResult.clear();
        if (filteredRouteResult.isNotEmpty) filteredRouteResult.clear();

        routeResult = routeApiResponse?.routes ?? [];
        filteredRouteResult = routeResult;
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

    teRouteFilter.addListener(() {
      String searchText = teRouteFilter.text.trim().toLowerCase();
      setState(() {
        filteredRouteResult = routeResult.where((item) {
          return item.name.toString().toLowerCase().contains(searchText);
        }).toList();
      });
    });
  }

  @override
  void dispose() {
    teRouteFilter.dispose();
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
        title: const CustomText(text: "Select Route", fontWeight: FontWeight.w600, color: AppColors.white),
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
    );
  }

  Widget buildUi(BuildContext context) {
    if (routeApiResponse!.success!) {
      return Padding(
        padding: const EdgeInsets.only(right: 10.0, left: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
            CustomTextField(
              controller: teRouteFilter,
              context: context,
              errorMsg: "",
              isLabelVisible: false,
              labelText: "",
              hintText: "Search...",
              inputType: TextInputType.text,
              actionType: TextInputAction.done,
            ),
            SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
            Expanded(child: customListView(context)),
          ],
        ),
      );
    } else {
      return const Center(
        child: CustomText(text: "No Routes Found", size: 16, fontWeight: FontWeight.w300, color: AppColors.iconGray),
      );
    }
  }

  Widget customListView(BuildContext context) {
    return ListView.builder(
      itemCount: filteredRouteResult.length,
      itemBuilder: (context, index) {
        var routeItem = filteredRouteResult.elementAt(index);

        String title = routeItem.name!.trim();

        if (routeItem.name!.length > 70) {
          title = "${routeItem.name!.trim().substring(0, 70)}...";
        }

        return InkWell(
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          highlightColor: Colors.transparent,
          splashColor: Colors.transparent,
          onTap: () {
            Navigator.of(context).pop({"route_id": routeItem.id, "route_name": routeItem.name, "area_id": routeItem.areaId});
          },
          child: Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: AppColors.white),
            padding: const EdgeInsets.only(left: 10.0),
            margin: const EdgeInsets.only(bottom: 10.0),
            child: Material(
              color: Colors.transparent,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: CustomText(text: title, size: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        );
      },
    );
  }
}

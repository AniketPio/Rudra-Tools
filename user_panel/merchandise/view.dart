import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/merchandise/modification.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/merchandise/merchandise_expense_model.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/side_bar_view.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class MerchandiseViewPage extends StatefulWidget {
  const MerchandiseViewPage({super.key});

  @override
  State<MerchandiseViewPage> createState() => _MerchandiseViewPageState();
}

class _MerchandiseViewPageState extends State<MerchandiseViewPage> {
  bool isDataLoading = true;
  MerchandiseExpenseModel? merchApiResponse;
  List<Result> merchList = [];

  Future fetchMerchandises() async {
    setState(() {
      isDataLoading = true;
    });

    var merchApi = await CallApiRequest(apiUrl: merchandiseExpenseApiUrl, body: {"user_id": UserSimplePreferences.getUserId().toString()}).sendRequest();

    if (merchApi != null) {
      merchApiResponse = MerchandiseExpenseModel.fromJson(merchApi);
      if (merchApiResponse!.success!) {
        if (merchList.isNotEmpty) merchList.clear();
        merchList = merchApiResponse!.result!;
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
      await fetchMerchandises();
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget? floatButton;
    if (!isDataLoading) {
      floatButton = FloatingActionButton(
        onPressed: () async {
          bool isDataUpdated = await customNavigation(context, const MerchandiseModificationPage(), true);
          if (isDataUpdated) {
            fetchMerchandises();
          }
        },
        child: const Icon(Icons.add),
      );
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        surfaceTintColor: AppColors.primary,
        foregroundColor: AppColors.white,
        title: const CustomText(
          text: "Merchandise Requests",
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
      floatingActionButton: floatButton,
    );
  }

  Widget buildUi(BuildContext context) {
    if (merchApiResponse!.success!) {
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
        itemCount: merchList.length,
        itemBuilder: (context, index) {
          Result merchItem = merchList.elementAt(index);

          String title = merchItem.shopName!.trim();

          if (merchItem.shopName!.length > 60) {
            title = "${merchItem.shopName!.trim().substring(0, 60)}...";
          }

          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.white,
            ),
            padding: const EdgeInsets.all(10),
            margin: (index == (merchList.length - 1)) ? EdgeInsets.only(bottom: SizeConfig.blockSizeHorizontal! * 22) : const EdgeInsets.only(bottom: 10),
            width: SizeConfig.screenWidth,
            child: Material(
              color: Colors.transparent,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                trailing: IconButton(
                    onPressed: () {
                      imageView(context, false, null, merchItem.image);
                    },
                    icon: const Icon(Icons.image)),
                title: CustomText(
                  text: title,
                  size: 16,
                  fontWeight: FontWeight.w500,
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: "Merchandise : ${merchItem.marchName}",
                      size: 14,
                      color: AppColors.iconGray,
                    ),
                    CustomText(
                      text: "Quantity : ${merchItem.quantity}",
                      size: 14,
                      color: AppColors.iconGray,
                    ),
                    CustomText(
                      text: "Date : ${merchItem.addedDate}",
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

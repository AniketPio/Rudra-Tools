import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/user_profile_model.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/side_bar_view.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  bool isDataLoading = true;
  UserProfileModel? userApiResponse;

  Future fetchUserInfo() async {
    setState(() {
      isDataLoading = true;
    });

    var userApi = await CallApiRequest(apiUrl: userInfoApiUrl, requestType: 1, body: {"user_id": UserSimplePreferences.getUserId().toString()}).sendRequest();

    if (userApi != null) {
      userApiResponse = UserProfileModel.fromJson(userApi);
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
      await fetchUserInfo();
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
          text: "Profile",
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
    );
  }

  Widget buildUi(BuildContext context) {
    if (userApiResponse!.success!) {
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
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: SizeConfig.blockSizeHorizontal! * 4,
                  ),
                  userInfoUi(context),
                  SizedBox(
                    height: SizeConfig.blockSizeHorizontal! * 8,
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: CustomText(text: "My Team :", size: 14, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(
                    height: SizeConfig.blockSizeHorizontal! * 2,
                  ),
                  Expanded(child: teamInfoUi(context)),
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

  Widget userInfoUi(BuildContext context) {
    Result userInfo = userApiResponse!.result!.elementAt(0);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColors.white,
      ),
      width: SizeConfig.screenWidth,
      padding: const EdgeInsets.all(10.0),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            child: Image.asset("assets/person_icon.png"),
          ),
          CustomText(
            text: userInfo.name,
            size: 18,
            fontWeight: FontWeight.w600,
          ),
          CustomText(
            text: "User Type : ${userInfo.type}",
            size: 14,
            fontWeight: FontWeight.w400,
          ),
          CustomText(
            text: "TA : ${userInfo.taAllowance} / Per KM",
            size: 14,
            fontWeight: FontWeight.w400,
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CustomText(
                    text: "Working Areas : ",
                    size: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  CustomText(
                    text: userInfo.areas?.map((subDetail) => subDetail.value).join(', ') ?? '',
                    size: 14,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget teamInfoUi(BuildContext context) {
    List<SubDetails> teamInfo = userApiResponse!.result!.elementAt(0).team!;

    return ListView.builder(
        itemCount: teamInfo.length,
        itemBuilder: (context, index) {
          SubDetails userItem = teamInfo.elementAt(index);

          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.white,
            ),
            width: SizeConfig.screenWidth,
            padding: const EdgeInsets.all(10.0),
            margin: const EdgeInsets.only(bottom: 10.0),
            child: Material(
            color: Colors.transparent,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                radius: 25,
                child: Image.asset("assets/person_icon.png"),
              ),
              title: CustomText(
                text: userItem.value,
                size: 16,
              ),
            ),
            ),
          );
        });
  }
}

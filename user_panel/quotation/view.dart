import 'package:adminsalesbaordnew/projects/agrani/single_page_ui/side_bar_view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/quotation/quotation_model.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/quotation/modification.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';


class QuotationViewPage extends StatefulWidget {
  final String shopId;

  const QuotationViewPage({super.key, required this.shopId});

  @override
  State<QuotationViewPage> createState() => _QuotationViewPageState();
}

class _QuotationViewPageState extends State<QuotationViewPage> {
  bool isDataLoading = true;
  QuotationModel? quotationApiResponse;
  List<Quotations> quotationList = [];

  Future fetchQuotations() async {
    setState(() {
      isDataLoading = true;
    });

    var quotationApi = await CallApiRequest(apiUrl: quotationsApiUrl, body: {"shop_id": widget.shopId}).sendRequest();

    if (quotationApi != null) {
      quotationApiResponse = QuotationModel.fromJson(quotationApi);
      if (quotationApiResponse!.success!) {
        if (quotationList.isNotEmpty) quotationList.clear();
        quotationList = quotationApiResponse!.quotations ?? [];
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
      await fetchQuotations();
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget? floatButton;
    if (!isDataLoading) {
      floatButton = FloatingActionButton(
        onPressed: () async {
          bool isDataUpdated = await customNavigation(context, QuotationModificationPage(shopId: widget.shopId), true) ?? false;
          if (isDataUpdated) {
            fetchQuotations();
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
        title: const CustomText(text: "Quotations", fontWeight: FontWeight.w600, color: AppColors.white),
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
      floatingActionButton: floatButton,
    );
  }

  Widget buildUi(BuildContext context) {
    if (quotationApiResponse!.success! && quotationList.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(right: 10.0, left: 10.0),
        child: Row(
          children: [
            if (!Responsive.isMobile(context)) const SideBarViewPage(),
            if (!Responsive.isMobile(context)) const SizedBox(width: 15),
            Expanded(
              child: Column(
                children: [
                  SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
                  Expanded(child: listViewUi(context)),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      return const Center(
        child: CustomText(text: "No Record Found", size: 16, fontWeight: FontWeight.w300, color: AppColors.iconGray),
      );
    }
  }

  Widget listViewUi(BuildContext context) {
    return ListView.builder(
      itemCount: quotationList.length,
      itemBuilder: (context, index) {
        Quotations quotationItem = quotationList.elementAt(index);

        String title = quotationItem.quotationMasterCustomer.toString().trim();
        if (title.length > 60) {
          title = "${title.substring(0, 60)}...";
        }

        return Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: AppColors.white),
          padding: const EdgeInsets.all(10),
          margin: (index == (quotationList.length - 1)) ? EdgeInsets.only(bottom: SizeConfig.blockSizeHorizontal! * 22) : const EdgeInsets.only(bottom: 10),
          width: SizeConfig.screenWidth,
          child:Material(
                                color: Colors.transparent,
                                child:ListTile(
            contentPadding: EdgeInsets.zero,
            title: CustomText(text: "Customer : $title", size: 16, fontWeight: FontWeight.w500),
            subtitle: CustomText(text: "Created at : ${quotationItem.quotationMasterDate}", size: 14, color: AppColors.iconGray),
            trailing: IconButton(
              tooltip: "View Quotation",
              onPressed: () async {
                final Uri uri = Uri.parse("$quotationDetailUrl${quotationItem.quotationMasterId}");
                bool isLaunched = await launchUrl(uri, mode: LaunchMode.externalApplication);
                if (!isLaunched) {
                  toast("Unable to open quotation", AppColors.error, AppColors.white, 16);
                }
              },
              icon: const Icon(Icons.remove_red_eye_rounded),
            ),
          ),
          ),
        );
      },
    );
  }
}
import 'package:material_ui/material_ui.dart';
import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/product_model.dart';

class SearchProductPage extends StatefulWidget {
  const SearchProductPage({super.key});

  @override
  State<SearchProductPage> createState() => _SearchProductPage();
}

class _SearchProductPage extends State<SearchProductPage> {
  TextEditingController teProductFilter = TextEditingController();

  bool isDataLoading = true,
      isSearchOptionVisible = false;
  ProductModel? productApiResponse;
  List<Result> productResult = [];
  List<ProdDiscount> productDiscountResult = [];
  List<Result> filteredProductResult = [];

  fetchProductData() async {
    setState(() {
      isDataLoading = true;
    });

    var productApi = await CallApiRequest(apiUrl: productsApiUrl, requestType: 1, body: {}).sendRequest();

    if (productApi != null) {
      productApiResponse = ProductModel.fromJson(productApi);
      if (productApiResponse!.success!) {
        if (productResult.isNotEmpty) productResult.clear();
        if (filteredProductResult.isNotEmpty) filteredProductResult.clear();
        productResult = productApiResponse!.result!;
        filteredProductResult = productResult;
        productDiscountResult = productApiResponse!.prodDiscount ?? [];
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
      await fetchProductData();
    });

    teProductFilter.addListener(() {
      String searchText = teProductFilter.text.trim().toLowerCase();
      setState(() {
        filteredProductResult = productResult.where((item) {
          return item.productName.toString().toLowerCase().contains(searchText) ||
              item.productCode.toString().toLowerCase().contains(searchText);
        }).toList();
      });
    });
  }

  @override
  void dispose() {
    teProductFilter.dispose();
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
          text: "Select Product",
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
    );
  }

  Widget buildUi(BuildContext context) {
    if (productApiResponse!.success!) {
      return Padding(
        padding: const EdgeInsets.only(right: 10.0, left: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(
              height: SizeConfig.blockSizeHorizontal! * 4,
            ),
            CustomTextField(controller: teProductFilter,
                context: context,
                errorMsg: "",
                isLabelVisible: false,
                labelText: "",
                hintText: "Search...",
                inputType: TextInputType.text,
                actionType: TextInputAction.done),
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
        itemCount: filteredProductResult.length,
        itemBuilder: (context, index) {
          var productItem = filteredProductResult.elementAt(index);

          return InkWell(
            focusColor: Colors.transparent,
            hoverColor: Colors.transparent,
            highlightColor: Colors.transparent,
            splashColor: Colors.transparent,
            onTap: () {
              Navigator.of(context).pop(
                  {
                    "product_id": productItem.productId,
                    "product_name": productItem.productName,
                    "ss_rate": productItem.rateOne,
                    "sd_rate": productItem.rateTwo,
                    "aro_rate": productItem.rateThree,
                    "product_discount": productDiscountResult,
                  });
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
                    text: productItem.productName!.trim(),
                    size: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  subtitle: CustomText(
                    text: productItem.productCode!.trim(),
                    size: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
          );
        });
  }
}


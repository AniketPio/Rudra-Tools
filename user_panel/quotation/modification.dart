import 'dart:convert';
import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/common_model/common_model.dart';
import 'package:adminsalesbaordnew/custom_code/custom_bottom_sheet.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_elevated_button.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/quotation/quotation_product_model.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/quotation/search_quotation_product.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';
import 'package:material_ui/material_ui.dart';

class QuotationModificationPage extends StatefulWidget {
  final String shopId;

  const QuotationModificationPage({super.key, required this.shopId});

  @override
  State<QuotationModificationPage> createState() => _QuotationModificationPageState();
}

class _QuotationModificationPageState extends State<QuotationModificationPage> {
  TextEditingController teProduct = TextEditingController();
  TextEditingController teQuantity = TextEditingController();
  TextEditingController teDiscount = TextEditingController();

  final quotationModificationFormKey = GlobalKey<FormState>();

  bool isDataLoading = true;
  QuotationProductModel? productApiResponse;
  List<QuotationProduct> productList = [];
  List<QuotationItem> quotationList = [];

  String selectedProductId = "", selectedProductName = "";

  Future fetchProducts() async {
    setState(() {
      isDataLoading = true;
    });

    var productApi = await CallApiRequest(apiUrl: quotationProductsApiUrl, requestType: 1, body: {"shop_id": widget.shopId}).sendRequest();

    if (productApi != null) {
      productApiResponse = QuotationProductModel.fromJson(productApi);
      if (productApiResponse!.success!) {
        if (productList.isNotEmpty) productList.clear();
        productList = productApiResponse!.result ?? [];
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
      await fetchProducts();
    });
  }

  @override
  void dispose() {
    teProduct.dispose();
    teQuantity.dispose();
    teDiscount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // same as the Kotlin back button: cannot leave while items are added but not submitted
      canPop: quotationList.isEmpty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          toast("Please submit the quotation", AppColors.error, AppColors.white, 16);
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          surfaceTintColor: AppColors.primary,
          foregroundColor: AppColors.white,
          title: const CustomText(text: "Add Quotation", fontWeight: FontWeight.w600, color: AppColors.white),
        ),
        body: isDataLoading ? customLoading(context) : buildUi(context),
      ),
    );
  }

  Widget buildUi(BuildContext context) {
    double buttonWidth = Responsive.isMobile(context) ? 2.5 : 5;

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Center(
        child: SingleChildScrollView(
          child: SizedBox(
            width: Responsive.isMobile(context) ? (SizeConfig.screenWidth) : (SizeConfig.screenWidth! / 1.5),
            child: Form(
              key: quotationModificationFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  CustomTextField(
                    controller: teProduct,
                    context: context,
                    onValidation: normalTextValidation,
                    errorMsg: "Please select product",
                    labelText: "Product",
                    hintText: "Select Product",
                    isReadOnly: true,
                    isDatePicker: false,
                    onTap: (BuildContext context, String value) async {
                      if (productList.isEmpty) {
                        toast("No Product found", AppColors.error, AppColors.white, 16);
                        return;
                      }
                      Map outputData = await customNavigation(context, SearchQuotationProductPage(products: productList), true) ?? {};
                      if (outputData.isNotEmpty) {
                        teProduct.text = "${outputData['product_name']} (${outputData['product_code']})";
                        selectedProductId = outputData['product_id'];
                        selectedProductName = outputData['product_name'];
                        setState(() {});
                      }
                    },
                    inputType: TextInputType.text,
                    actionType: TextInputAction.next,
                  ),
                  SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
                  CustomTextField(
                    controller: teQuantity,
                    context: context,
                    onValidation: normalTextValidation,
                    errorMsg: "Please enter quantity",
                    labelText: "Quantity",
                    hintText: "Enter Quantity",
                    onChanged: (String? value) {
                      final RegExp regex = RegExp(r'^(0|[1-9]\d*)$');
                      if (!regex.hasMatch(value!)) {
                        setState(() {
                          teQuantity.text = "";
                        });
                      }
                    },
                    inputType: TextInputType.number,
                    actionType: TextInputAction.next,
                  ),
                  SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
                  CustomTextField(
                    controller: teDiscount,
                    context: context,
                    errorMsg: "",
                    labelText: "Discount",
                    hintText: "Enter Discount",
                    onChanged: (String? value) {
                      final RegExp regex = RegExp(r'^(0|[1-9]\d*)$');
                      if (!regex.hasMatch(value!)) {
                        setState(() {
                          teDiscount.text = "";
                        });
                      }
                    },
                    inputType: TextInputType.number,
                    actionType: TextInputAction.done,
                  ),
                  SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
                  CustomElevatedButton(
                    onPressed: () {
                      addProductToList();
                    },
                    fixedSizeWidth: Responsive.isMobile(context) ? 1 : 1,
                    backgroundColor: AppColors.secondary,
                    textTitle: "Add Product",
                  ),
                  SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomElevatedButton(
                        onPressed: () {
                          bottomSheetItemsUi(context);
                        },
                        fixedSizeWidth: buttonWidth,
                        backgroundColor: AppColors.iconGray,
                        textTitle: "View Items (${quotationList.length})",
                        textSize: 14,
                      ),
                      CustomElevatedButton(
                        onPressed: () {
                          submitQuotation(context);
                        },
                        fixedSizeWidth: buttonWidth,
                        backgroundColor: AppColors.primary,
                        textTitle: "Submit",
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  addProductToList() {
    if (selectedProductId.isEmpty) {
      toast("Select Product", AppColors.error, AppColors.white, 16);
      return;
    }

    String qty = teQuantity.text.trim();
    if (qty.isEmpty) {
      toast("Enter Quantity", AppColors.error, AppColors.white, 16);
      return;
    }

    String discount = teDiscount.text.trim().isEmpty ? "0" : teDiscount.text.trim();

    quotationList.add(QuotationItem(productName: selectedProductName, productId: selectedProductId, qty: qty, discount: discount));

    teProduct.text = "";
    teQuantity.text = "";
    teDiscount.text = "";
    selectedProductId = "";
    selectedProductName = "";

    toast("Product added", AppColors.success, AppColors.white, 16);
    setState(() {});
  }

  submitQuotation(BuildContext context) async {
    if (quotationList.isEmpty) {
      toast("No Product found", AppColors.error, AppColors.white, 16);
      return;
    }

    customLoadingAlert(context);

    var addQuotationApi = await CallApiRequest(apiUrl: addQuotationApiUrl, body: {
      "user_id": UserSimplePreferences.getUserId().toString(),
      "shop_id": widget.shopId,
      "item_list": jsonEncode(quotationList),
    }).sendRequest();

    if (context.mounted) Navigator.of(context).pop();

    if (addQuotationApi != null) {
      CommonModel addQuotationApiResponse = CommonModel.fromJson(addQuotationApi);
      if (addQuotationApiResponse.success!) {
        toast(addQuotationApiResponse.msg!, AppColors.success, AppColors.white, 16);
        // clear the list first so PopScope lets the page close
        quotationList.clear();
        setState(() {});
        if (context.mounted) Navigator.of(context).pop(true);
      }
    } else {
      if (context.mounted) apiCallFailAlert(context, true);
    }
  }

  bottomSheetItemsUi(BuildContext context) {
    if (quotationList.isEmpty) {
      toast("No Product found", AppColors.error, AppColors.white, 16);
      return;
    }

    final itemsSheetFormKey = GlobalKey<FormState>();

    CustomBottomSheet(
      context: context,
      formKey: itemsSheetFormKey,
      id: 0,
      title: "Added Items",
      isActionButtons: true,
      actionChildren: [const SizedBox()],
      titleSubmitButton: '',
      onClosePressed: () {
        Navigator.of(context).pop();
      },
      scrollPhysics: const AlwaysScrollableScrollPhysics(),
      onSubmitPressed: null,
      widget: StatefulBuilder(builder: (BuildContext context, StateSetter setStateSet) {
        return Padding(
          padding: Responsive.isMobile(context) ? EdgeInsets.zero : const EdgeInsets.only(left: 20.0, right: 20.0),
          child: ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: quotationList.length,
            itemBuilder: (context, index) {
              QuotationItem item = quotationList.elementAt(index);

              return Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: AppColors.barBg),
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(bottom: 10),
                width: SizeConfig.screenWidth,
                child:Material(
                  color: Colors.transparent,
                  child:ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: CustomText(text: item.productName, size: 16, fontWeight: FontWeight.w500),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(text: "Quantity : ${item.qty}", size: 14, fontWeight: FontWeight.w400),
                      CustomText(text: "Discount : ${item.discount}", size: 14, fontWeight: FontWeight.w400),
                    ],
                  ),
                  trailing: IconButton(
                    tooltip: "Remove",
                    onPressed: () {
                      quotationList.removeAt(index);
                      setStateSet(() {});
                      setState(() {});
                      if (quotationList.isEmpty) Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.delete, color: AppColors.error),
                  ),
                ),
              ),
              );
            },
          ),
        );
      }),
    ).show();
  }
}
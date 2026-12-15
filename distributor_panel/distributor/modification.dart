import 'dart:convert';
import 'dart:developer';
import 'package:intl/intl.dart';

import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/common_model/common_model.dart';
import 'package:adminsalesbaordnew/custom_code/custom_bottom_sheet.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';
import 'package:adminsalesbaordnew/projects/rudra/single_page_ui/search_product.dart';
import 'package:adminsalesbaordnew/projects/rudra/distributor_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/distributor_panel/model/cart_items_model.dart';

class DistributorOrderModificationPage extends StatefulWidget {
  const DistributorOrderModificationPage({super.key});

  @override
  State<DistributorOrderModificationPage> createState() => _DistributorOrderModificationPageState();
}

class _DistributorOrderModificationPageState extends State<DistributorOrderModificationPage> {
  TextEditingController teProductName = TextEditingController();
  TextEditingController teProductRate = TextEditingController();
  TextEditingController teProductQuantity = TextEditingController();
  String dpSelectedProductId = "0";

  bool isDataLoading = true;
  bool isQuantityUpdated = false;

  CartItemsModel? cartApiResponse;
  List<Result> itemsList = [];
  String? dateTime;

  fetchCartItemsData() async {
    setState(() {
      isDataLoading = true;
    });

    var cartItemApi = await CallApiRequest(apiUrl: dealerCartItemsApiUrl, requestType: 1, showErrorMsg: false, body: {
      "dist_id": UserSimplePreferences.getUserId().toString(),
    }).sendRequest();

    if (cartItemApi != null) {
      cartApiResponse = CartItemsModel.fromJson(cartItemApi);
      dateTime = cartApiResponse!.dateTime!;
      if (cartApiResponse!.success!) {
        if (itemsList.isNotEmpty) itemsList.clear();
        itemsList = cartApiResponse!.result!;
      } else {
        if (mounted) bottomSheetAddProductUi(context);
      }
    } else {
      if (mounted) apiCallFailAlert(context, false);
    }


    log("date time : ${cartApiResponse!.dateTime!}");
    log("date time : $dateTime");
    isDataLoading = false;
    setState(() {});
  }

  @override
  void initState() {
    isDataLoading = true;
    super.initState();
    Future.delayed(Duration.zero, () async {
      await fetchCartItemsData();
    });
  }

  @override
  void dispose() {
    teProductName.dispose();
    teProductRate.dispose();
    teProductQuantity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget? floatButton;

    if (!isDataLoading) {
      floatButton = Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "add_product",
            onPressed: () {
              bottomSheetAddProductUi(context);
            },
            child: const Icon(Icons.add, color: AppColors.white),
          ),
          const SizedBox(
            width: 10,
          ),
          FloatingActionButton.extended(
              heroTag: "place_order",
              onPressed: () async {
                if (itemsList.isEmpty) {
                  toast("Please add items in cart", AppColors.error, AppColors.white, 16);
                  return;
                }
                customLoadingAlert(context);

                Position? gpsPosition;
                String? address;

                Map gpsData = await takeGPSData(context, true);
                if (gpsData["position"] != null) {
                  gpsPosition = gpsData["position"];
                  address = gpsData["address"];
                } else {
                  toast("Location not found, Please try again!!!", AppColors.error, AppColors.white, 16);
                  if (context.mounted) Navigator.of(context).pop();
                  return;
                }

                var placeOrderApi = await CallApiRequest(apiUrl: placeOrderApiUrl, body: {
                  "lat": gpsPosition!.latitude.toString(),
                  "lng": gpsPosition.longitude.toString(),
                  "address": address.toString(),
                  "dist_id": UserSimplePreferences.getUserId().toString(),
                  "cart_items": json.encode(itemsList).toString(),
                  "date_time": dateTime,
                }).sendRequest();

                if (context.mounted) Navigator.of(context).pop();

                if (placeOrderApi != null) {
                  CommonModel placeOrderApiResponse = CommonModel.fromJson(placeOrderApi);
                  if (placeOrderApiResponse.success!) {
                    toast(placeOrderApiResponse.msg!, AppColors.success, AppColors.white, 16);
                    if (context.mounted) Navigator.of(context).pop(true);
                  }
                } else {
                  if (context.mounted) apiCallFailAlert(context, false);
                }
              },
              icon: const Icon(Icons.shopping_cart, color: AppColors.white),
              label: const CustomText(
                text: "Place Order",
                size: 16,
                color: AppColors.white,
              )),
        ],
      );
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        surfaceTintColor: AppColors.primary,
        foregroundColor: AppColors.white,
        title: const CustomText(
          text: "Add Order",
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
        // actions: [
        // IconButton(
        //     tooltip: "Clear Cart",
        //     onPressed: () async {
        //       if (itemsList.isEmpty) {
        //         toast("Please add items in cart", AppColors.error, AppColors.white, 16);
        //         return;
        //       }
        //
        //       customLoadingAlert(context);
        //       var clearCartApi = await CallApiRequest(apiUrl: clearCartItemsApiUrl, body: {
        //         "user_id": UserSimplePreferences.getUserId().toString(),
        //         "customer_id": widget.customerId.toString(),
        //       }).sendRequest();
        //       if (context.mounted) Navigator.of(context).pop();
        //
        //       if (clearCartApi != null) {
        //         CommonModel clearCartApiResponse = CommonModel.fromJson(clearCartApi);
        //         if (clearCartApiResponse.success!) {
        //           toast(clearCartApiResponse.msg!, AppColors.success, AppColors.white, 16);
        //           if (context.mounted) Navigator.of(context).pop();
        //         }
        //       } else {
        //         if (context.mounted) apiCallFailAlert(context, true);
        //       }
        //     },
        //     icon: const Icon(Icons.delete))
        // ],
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
      floatingActionButton: floatButton,
    );
  }

  Widget buildUi(BuildContext context) {
    if (itemsList.isNotEmpty) {
      return Padding(
          padding: const EdgeInsets.all(10.0),
          child: ListView.builder(
              itemCount: itemsList.length,
              itemBuilder: (context, index) {
                Result item = itemsList.elementAt(index);

                return Container(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0), color: AppColors.white),
                  width: SizeConfig.screenWidth,
                  padding: const EdgeInsets.all(10.0),
                  margin: EdgeInsets.only(bottom: ((itemsList.length - 1) == index) ? (SizeConfig.blockSizeHorizontal! * 22) : 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      CustomText(
                        text: item.name,
                        size: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      CustomText(
                        text: "Rate : ${item.rate}",
                        size: 14,
                        fontWeight: FontWeight.w400,
                      ),
                      CustomText(
                        text: "Quantity : ${item.qty}",
                        size: 14,
                        fontWeight: FontWeight.w400,
                      ),
                      CustomText(
                        text: "Total : ${item.total}",
                        size: 14,
                        fontWeight: FontWeight.w400,
                      ),
                      const Divider(
                        thickness: 0.5,
                        color: AppColors.iconGray,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            splashColor: Colors.transparent,
                            hoverColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            focusColor: Colors.transparent,
                            onTap: () {
                              setState(() {
                                itemsList.removeAt(index);
                              });
                              toast("Item removed from cart", AppColors.error, AppColors.white, 16);
                            },
                            child: Container(
                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0), color: AppColors.error),
                                padding: const EdgeInsets.all(10.0),
                                child: const Icon(
                                  Icons.delete,
                                  size: 16,
                                  color: AppColors.white,
                                )),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (item.qty.toString() != "1")
                                InkWell(
                                  splashColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  onTap: () {
                                    setState(() {
                                      if (int.parse(item.qty!) > 1) {
                                        item.qty = (int.parse(item.qty!) - 1).toString();
                                        item.total = (double.parse(item.qty!) * double.parse(item.rate!)).toStringAsFixed(2).toString();
                                        isQuantityUpdated = true;
                                      }
                                    });
                                  },
                                  child: Container(
                                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0), color: AppColors.error),
                                      padding: const EdgeInsets.all(10.0),
                                      child: const Icon(
                                        Icons.remove,
                                        size: 16,
                                        color: AppColors.white,
                                      )),
                                ),
                              const SizedBox(
                                width: 10,
                              ),
                              Container(
                                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0), color: AppColors.introLightColor),
                                  padding: const EdgeInsets.all(10.0),
                                  child: CustomText(
                                    text: item.qty,
                                    size: 16,
                                  )),
                              const SizedBox(
                                width: 10,
                              ),
                              InkWell(
                                splashColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                onTap: () {
                                  setState(() {
                                    item.qty = (int.parse(item.qty!) + 1).toString();
                                    item.total = (double.parse(item.qty!) * double.parse(item.rate!)).toStringAsFixed(2).toString();
                                    isQuantityUpdated = true;
                                  });
                                },
                                child: Container(
                                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0), color: AppColors.success),
                                    padding: const EdgeInsets.all(10.0),
                                    child: const Icon(
                                      Icons.add,
                                      size: 16,
                                      color: AppColors.white,
                                    )),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }));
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

  bottomSheetAddProductUi(BuildContext context) {
    final addProductModificationFormKey = GlobalKey<FormState>();

    teProductName.text = "";
    teProductRate.text = "";
    teProductQuantity.text = "";
    dpSelectedProductId = "0";

    CustomBottomSheet(
      context: context,
      formKey: addProductModificationFormKey,
      id: 0,
      title: "Add Product",
      titleSubmitButton: 'Submit',
      onClosePressed: () {
        teProductName.text = "";
        teProductRate.text = "";
        teProductQuantity.text = "";
        dpSelectedProductId = "0";
        Navigator.of(context).pop();
      },
      onSubmitPressed: () {
        if (addProductModificationFormKey.currentState!.validate()) {
          String name = teProductName.text.trim();
          String rateStr = teProductRate.text.trim();
          String qtyStr = teProductQuantity.text.trim();
          double rate = double.tryParse(rateStr) ?? 0.0;
          double qty = double.tryParse(qtyStr) ?? 0.0;
          String totalStr = (rate * qty).toStringAsFixed(2);

          int existingIndex = itemsList.indexWhere((element) => element.id == dpSelectedProductId);
          if (existingIndex != -1) {
            int currentQty = int.tryParse(itemsList[existingIndex].qty ?? "0") ?? 0;
            int addedQty = int.tryParse(qtyStr) ?? 0;
            int newQty = currentQty + addedQty;
            itemsList[existingIndex].qty = newQty.toString();
            itemsList[existingIndex].total = (newQty * rate).toStringAsFixed(2);
          } else {
            itemsList.add(Result(
              id: dpSelectedProductId,
              name: name,
              rate: rateStr,
              qty: qtyStr,
              total: totalStr,
            ));
          }

          teProductName.text = "";
          teProductRate.text = "";
          teProductQuantity.text = "";
          dpSelectedProductId = "0";

          Navigator.of(context).pop();
          setState(() {});
          toast("Product added to cart", AppColors.success, AppColors.white, 16);
        }
      },
      widget: StatefulBuilder(builder: (BuildContext context, StateSetter setStateSet) {
        return Padding(
          padding: Responsive.isMobile(context) ? EdgeInsets.zero : const EdgeInsets.only(left: 20.0, right: 20.0),
          child: Column(
            children: [
              CustomTextField(
                  controller: teProductName,
                  context: context,
                  onValidation: normalTextValidation,
                  errorMsg: "Please select product",
                  labelText: "Product",
                  hintText: "Select Product",
                  isReadOnly: true,
                  isDatePicker: false,
                  onTap: (BuildContext context, String value) async {
                    Map outputData = await customNavigation(context, const SearchProductPage(), true) ?? {};
                    if (outputData.isNotEmpty) {
                      teProductName.text = outputData['product_name'];
                      dpSelectedProductId = outputData['product_id'];
                      teProductRate.text = outputData['ss_rate'];
                      setStateSet(() {});
                      setState(() {});
                    }
                  },
                  inputType: TextInputType.text,
                  actionType: TextInputAction.next),
              if (dpSelectedProductId != "0")
                Column(
                  children: [
                    SizedBox(
                      height: SizeConfig.blockSizeHorizontal! * 4,
                    ),
                    CustomTextField(
                        isReadOnly: true,
                        controller: teProductRate,
                        context: context,
                        errorMsg: "Please enter rate",
                        labelText: "Rate",
                        onValidation: normalTextValidation,
                        hintText: "Enter Rate",
                        onChanged: (String? value) {
                          final RegExp regex = RegExp(r'^(0|[1-9]\d*)$');
                          if (!regex.hasMatch(value!)) {
                            setState(() {
                              teProductRate.text = "";
                            });
                          }
                        },
                        inputType: TextInputType.number,
                        actionType: TextInputAction.next),
                    SizedBox(
                      height: SizeConfig.blockSizeHorizontal! * 4,
                    ),
                    CustomTextField(
                        controller: teProductQuantity,
                        context: context,
                        errorMsg: "Please enter quantity",
                        labelText: "Quantity",
                        onValidation: normalTextValidation,
                        hintText: "Enter Quantity",
                        onChanged: (String? value) {
                          final RegExp regex = RegExp(r'^(0|[1-9]\d*)$');
                          if (!regex.hasMatch(value!)) {
                            setState(() {
                              teProductQuantity.text = "";
                            });
                          }
                        },
                        inputType: TextInputType.number,
                        actionType: TextInputAction.next),
                  ],
                ),
            ],
          ),
        );
      }),
    ).show();
  }
}

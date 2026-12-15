import 'package:adminsalesbaordnew/custom_code/custom_dropdown.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/product_model.dart' as dpm;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:geolocator/geolocator.dart';
import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/common_model/common_model.dart';
import 'package:adminsalesbaordnew/custom_code/custom_bottom_sheet.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/order/cart_item_model.dart';
import 'package:adminsalesbaordnew/projects/rudra/single_page_ui/search_product.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/side_bar_view.dart';
import 'package:adminsalesbaordnew/user_simple_preferences.dart';

class OrderModificationPage extends StatefulWidget {
  final String customerId;
  final String pageTypeId;

  const OrderModificationPage({super.key, required this.customerId, required this.pageTypeId});

  @override
  State<OrderModificationPage> createState() => _OrderModificationPageState();
}

class _OrderModificationPageState extends State<OrderModificationPage> {
  TextEditingController teProductName = TextEditingController();
  TextEditingController teProductRate = TextEditingController();
  TextEditingController teProductQuantity = TextEditingController();
  TextEditingController teNote = TextEditingController();
  String dpSelectedProductId = "0";
  String dpSelectedProductDiscountId = "0";
  String dpSchemetId = "0";
  bool isDataLoading = true;
  bool isQuantityUpdated = false;

  CartItemsModel? cartApiResponse;
  dpm.ProductModel? productApiResponse;
  List<Result> itemsList = [];
  List<dpm.ProdDiscount> discountList = [];
  List<dpm.Scheme> schemeList = [];

  fetchCartItemsData() async {
    setState(() {
      isDataLoading = true;
    });

    var cartItemApi = await CallApiRequest(apiUrl: cartItemsApiUrl, body: {
      "user_id": UserSimplePreferences.getUserId().toString(),
      "cust_id": widget.customerId.toString(),
    }).sendRequest();

    if (cartItemApi != null) {
      cartApiResponse = CartItemsModel.fromJson(cartItemApi);
      if (cartApiResponse!.success!) {
        if (itemsList.isNotEmpty) itemsList.clear();
        itemsList = cartApiResponse!.result!;
      } else {
        if (mounted) bottomSheetAddProductUi(context);
      }
    } else {
      if (mounted) apiCallFailAlert(context, false);
    }

    isDataLoading = false;
    setState(() {});
  }

  fetchProductData() async {
    setState(() {
      isDataLoading = true;
    });

    var productApi = await CallApiRequest(apiUrl: productsApiUrl, requestType: 1, body: {}).sendRequest();

    if (productApi != null) {
      productApiResponse = dpm.ProductModel.fromJson(productApi);
      if (productApiResponse!.success!) {
        schemeList = productApiResponse!.scheme ?? [] ;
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
      await fetchCartItemsData();
      await fetchProductData();
    });
  }

  @override
  void dispose() {
    teProductName.dispose();
    teProductRate.dispose();
    teProductQuantity.dispose();
    teNote.dispose();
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
              // onPressed: () async {
              //   if (itemsList.isEmpty) {
              //     toast("Please add items in cart", AppColors.error, AppColors.white, 16);
              //     return;
              //   }
              //   customLoadingAlert(context);
              //
              //   Position? gpsPosition;
              //   String? address;
              //
              //   Map gpsData = await takeGPSData(context, true);
              //   if (gpsData["position"] != null) {
              //     gpsPosition = gpsData["position"];
              //     address = gpsData["address"];
              //   } else {
              //     toast("Location not found, Please try again!!!", AppColors.error, AppColors.white, 16);
              //     if (context.mounted) Navigator.of(context).pop();
              //     return;
              //   }
              //
              //   var placeOrderApi = await CallApiRequest(apiUrl: placeOrderApiUrl, body: {
              //     "lat": gpsPosition!.latitude.toString(),
              //     "lng": gpsPosition.longitude.toString(),
              //     "address": address.toString(),
              //     "user_id": UserSimplePreferences.getUserId().toString(),
              //     "cust_id": widget.customerId.toString(),
              //     "item_list": jsonEncode(itemsList).toString(),
              //   }).sendRequest();
              //
              //   if (context.mounted) Navigator.of(context).pop();
              //
              //   if (placeOrderApi != null) {
              //     CommonModel placeOrderApiResponse = CommonModel.fromJson(placeOrderApi);
              //     if (placeOrderApiResponse.success!) {
              //       toast(placeOrderApiResponse.msg!, AppColors.success, AppColors.white, 16);
              //       if (context.mounted) Navigator.of(context).pop(true);
              //     }
              //   } else {
              //     if (context.mounted) apiCallFailAlert(context, false);
              //   }
              // },
              onPressed: () async {
                bottomSheetFormUi(context);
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
        actions: [
          IconButton(
              tooltip: "Clear Cart",
              onPressed: () async {
                if (itemsList.isEmpty) {
                  toast("Please add items in cart", AppColors.error, AppColors.white, 16);
                  return;
                }

                customLoadingAlert(context);
                var clearCartApi = await CallApiRequest(apiUrl: clearCartItemsApiUrl, body: {
                  "user_id": UserSimplePreferences.getUserId().toString(),
                  "customer_id": widget.customerId.toString(),
                }).sendRequest();
                if (context.mounted) Navigator.of(context).pop();

                if (clearCartApi != null) {
                  CommonModel clearCartApiResponse = CommonModel.fromJson(clearCartApi);
                  if (clearCartApiResponse.success!) {
                    toast(clearCartApiResponse.msg!, AppColors.success, AppColors.white, 16);
                    if (context.mounted) Navigator.of(context).pop();
                  }
                } else {
                  if (context.mounted) apiCallFailAlert(context, true);
                }
              },
              icon: const Icon(Icons.delete))
        ],
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
      floatingActionButton: floatButton,
    );
  }

  Widget buildUi(BuildContext context) {
    if (cartApiResponse!.success!) {
      return Padding(
          padding: const EdgeInsets.all(10.0),
          child: Row(
            children: [
              if (!Responsive.isMobile(context)) const SideBarViewPage(),
              if (!Responsive.isMobile(context))
                const SizedBox(
                  width: 15,
                ),
              Expanded(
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
                              text: item.productName,
                              size: 16,
                              fontWeight: FontWeight.w500,
                            ),
                            CustomText(
                              text: "Rate : ${item.productRate}",
                              size: 14,
                              fontWeight: FontWeight.w400,
                            ),
                            CustomText(
                              text: "Total : ${item.orderWeight}",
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
                                  onTap: () async {
                                    customLoadingAlert(context);
                                    var deleteItemApi =
                                        await CallApiRequest(apiUrl: deleteCartItemsApiUrl, body: {"order_id": item.orderDet, "cust_id": widget.customerId.toString(), "user_id": UserSimplePreferences.getUserId().toString()}).sendRequest();
                                    if (context.mounted) Navigator.of(context).pop();

                                    if (deleteItemApi != null) {
                                      CommonModel deleteItemApiResponse = CommonModel.fromJson(deleteItemApi);
                                      if (deleteItemApiResponse.success!) {
                                        toast(deleteItemApiResponse.msg!, AppColors.success, AppColors.white, 16);
                                        fetchCartItemsData();
                                      }
                                    } else {
                                      if (context.mounted) apiCallFailAlert(context, false);
                                    }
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
                                    if (item.orderQty.toString() != "1")
                                      InkWell(
                                        splashColor: Colors.transparent,
                                        hoverColor: Colors.transparent,
                                        highlightColor: Colors.transparent,
                                        focusColor: Colors.transparent,
                                        onTap: () {
                                          setState(() {
                                            if (int.parse(item.orderQty!) > 1) {
                                              item.orderQty = (int.parse(item.orderQty!) - 1).toString();
                                              item.orderWeight = (double.parse(item.orderQty!) * double.parse(item.productRate!)).toStringAsFixed(2).toString();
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
                                          text: item.orderQty,
                                          size: 16,
                                        )),
                                    const SizedBox(
                                      width: 10,
                                    ),
                                    // InkWell(
                                    //   splashColor: Colors.transparent,
                                    //   hoverColor: Colors.transparent,
                                    //   highlightColor: Colors.transparent,
                                    //   focusColor: Colors.transparent,
                                    //   onTap: () {
                                    //     setState(() {
                                    //       item.orderQty = (int.parse(item.orderQty!) + 1).toString();
                                    //       item.orderWeight = (double.parse(item.orderQty!) * double.parse(item.productRate!)).toStringAsFixed(2).toString();
                                    //       isQuantityUpdated = true;
                                    //     });
                                    //   },
                                    //   child: Container(
                                    //       decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0), color: AppColors.success),
                                    //       padding: const EdgeInsets.all(10.0),
                                    //       child: const Icon(
                                    //         Icons.add,
                                    //         size: 16,
                                    //         color: AppColors.white,
                                    //       )),
                                    // ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
              ),
            ],
          ));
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
      onSubmitPressed: () async {
        if (addProductModificationFormKey.currentState!.validate()) {
          customLoadingAlert(context);

          var addItemApi = await CallApiRequest(apiUrl: addToCartApiUrl, body: {
            "added_by": UserSimplePreferences.getUserId().toString(),
            "quantity": teProductQuantity.text.trim().toString(),
            "prod_id": dpSelectedProductId.toString(),
            "cust_id": widget.customerId.toString(),
            "product_discount_per": discountList.elementAt(int.tryParse(dpSelectedProductDiscountId) ?? 0).discountProdDiscount,
          }).sendRequest();

          if (context.mounted) Navigator.of(context).pop();

          if (addItemApi != null) {
            CommonModel addItemApiResponse = CommonModel.fromJson(addItemApi);
            if (addItemApiResponse.success!) {
              toast(addItemApiResponse.msg!, AppColors.success, AppColors.white, 16);
              if (context.mounted) Navigator.of(context).pop();
              fetchCartItemsData();
            }
          } else {
            if (context.mounted) apiCallFailAlert(context, true);
          }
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
                      discountList = List<dpm.ProdDiscount>.from(outputData['product_discount'] ?? []);
                      dpSelectedProductDiscountId = "0";

                      setStateSet(() {});
                      setState(() {});
                    }
                  },
                  inputType: TextInputType.text,
                  actionType: TextInputAction.next),
              SizedBox(
                height: SizeConfig.blockSizeHorizontal! * 4,
              ),
              discountList.isNotEmpty?
                CustomDropDown(
                    menuList: discountList,
                    selectedID: dpSelectedProductDiscountId,
                    onChange: (value) {
                      setState(() {
                        dpSelectedProductDiscountId = value!;
                      });
                    },
                    labelText: "Discount",
                    zeroIndexCheck: false
                )
                  :Text("No Discount For This Product" , style: TextStyle(color: Colors.black),),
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
  bottomSheetFormUi(BuildContext context) {
    final addProductModificationFormKey = GlobalKey<FormState>();

    teNote.text = "";


    CustomBottomSheet(
      context: context,
      formKey: addProductModificationFormKey,
      id: 0,
      title: "Add Order",
      titleSubmitButton: 'Submit',
      onClosePressed: () {
        teNote.text = "";

        Navigator.of(context).pop();
      },
      onSubmitPressed: () async {
        if (itemsList.isEmpty) {
          toast("Please add items in cart", AppColors.error, AppColors.white, 16);
          return;
        }

        var subTotal = 0;
        for (var item in itemsList) {
          subTotal= subTotal + int.parse(item.productRate ?? "0");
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
          "user_id": UserSimplePreferences.getUserId().toString(),
          "cust_id": widget.customerId.toString(),
          "scheme_id": schemeList.elementAt(int.tryParse(dpSchemetId) ??0).schemeId,
          "scheme_discount": schemeList.elementAt(int.tryParse(dpSchemetId) ??0).schemeDiscount,
          "subtotal": subTotal.toString(),
          "dist_id": (widget.pageTypeId == "1").toString(),
          "note": teNote.text.trim().toString(),
        }).sendRequest();

        if (context.mounted) Navigator.of(context).pop();


        if (placeOrderApi != null) {
          CommonModel placeOrderApiResponse = CommonModel.fromJson(placeOrderApi);
          if (placeOrderApiResponse.success!) {
            toast(placeOrderApiResponse.msg!, AppColors.success, AppColors.white, 16);
            Navigator.of(context).pop(true);
            Navigator.of(context).pop(true);
          }
        } else {
          if (context.mounted) apiCallFailAlert(context, false);
        }
      },
      widget: StatefulBuilder(
        builder: (BuildContext context, StateSetter setStateSet) {
          return Padding(
            padding: Responsive.isMobile(context)
                ? EdgeInsets.zero
                : const EdgeInsets.only(left: 20.0, right: 20.0),
            child: Column(
              children: [
                CustomTextField(
                  controller: teNote,
                  context: context,
                  onValidation: normalTextValidation,
                  errorMsg: "Please Enter Note",
                  labelText: "Enter Note",
                  hintText: "Enter Note",
                  isReadOnly: false,
                  inputType: TextInputType.text,
                  actionType: TextInputAction.next,
                ),
                SizedBox(
                  height: SizeConfig.blockSizeHorizontal! * 4,
                ),
                schemeList.isNotEmpty ?
                  CustomDropDown(
                      menuList: schemeList,
                      selectedID: dpSchemetId,
                      onChange: (value) {
                        setState(() {
                          dpSchemetId = value!;
                        });
                      },
                      labelText : "Scheme",
                      zeroIndexCheck: false
                  ) : Text("No Scheme Found"),
              ],
            ),
          );
        },
      ),
    ).show();
  }
}

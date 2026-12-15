import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/quotation/quotation_product_model.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:material_ui/material_ui.dart';


class SearchQuotationProductPage extends StatefulWidget {
  final List<QuotationProduct> products;

  const SearchQuotationProductPage({super.key, required this.products});

  @override
  State<SearchQuotationProductPage> createState() => _SearchQuotationProductPageState();
}

class _SearchQuotationProductPageState extends State<SearchQuotationProductPage> {
  TextEditingController teProductFilter = TextEditingController();
  List<QuotationProduct> filteredProductResult = [];

  @override
  void initState() {
    super.initState();
    filteredProductResult = widget.products;

    teProductFilter.addListener(() {
      String searchText = teProductFilter.text.trim().toLowerCase();
      setState(() {
        filteredProductResult = widget.products.where((item) {
          return item.productName.toString().toLowerCase().contains(searchText) || item.productCode.toString().toLowerCase().contains(searchText);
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
        title: const CustomText(text: "Select Product", fontWeight: FontWeight.w600, color: AppColors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.only(right: 10.0, left: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
            CustomTextField(controller: teProductFilter, context: context, errorMsg: "", isLabelVisible: false, labelText: "", hintText: "Search...", inputType: TextInputType.text, actionType: TextInputAction.done),
            SizedBox(height: SizeConfig.blockSizeHorizontal! * 4),
            Expanded(child: customListView(context)),
          ],
        ),
      ),
    );
  }

  Widget customListView(BuildContext context) {
    if (filteredProductResult.isEmpty) {
      return const Center(
        child: CustomText(text: "No Record Found", size: 16, fontWeight: FontWeight.w300, color: AppColors.iconGray),
      );
    }

    return ListView.builder(
      itemCount: filteredProductResult.length,
      itemBuilder: (context, index) {
        QuotationProduct productItem = filteredProductResult.elementAt(index);

        return InkWell(
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          highlightColor: Colors.transparent,
          splashColor: Colors.transparent,
          onTap: () {
            Navigator.of(context).pop({"product_id": productItem.productId, "product_name": productItem.productName, "product_code": productItem.productCode});
          },
          child: Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: AppColors.white),
            padding: const EdgeInsets.only(left: 10.0),
            margin: const EdgeInsets.only(bottom: 10.0),
            child:Material(
                                color: Colors.transparent,
                                child:ListTile(
              contentPadding: EdgeInsets.zero,
              title: CustomText(text: productItem.productName!.trim(), size: 14, fontWeight: FontWeight.w600),
              subtitle: CustomText(text: "Code : ${productItem.productCode}", size: 12, color: AppColors.iconGray),
            ),
          ),
          ),
        );
      },
    );
  }
}

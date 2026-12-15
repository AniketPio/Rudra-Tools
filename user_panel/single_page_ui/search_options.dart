import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/brochures.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/attendance/view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/expense/view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/merchandise/view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/order/view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/dispatch_order.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/holiday_view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/leave_view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/profile_view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/target_view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/tours/view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/visit/view.dart';

class SearchOptionsPage extends StatefulWidget {
  final String attendanceStatus;

  const SearchOptionsPage({super.key, required this.attendanceStatus});

  @override
  State<SearchOptionsPage> createState() => _SearchOptionsPageState();
}

class _SearchOptionsPageState extends State<SearchOptionsPage> {
  TextEditingController teSearchForOptions = TextEditingController();
  List filteredSearchOptionsList = [];

  List combinedSearchOptionsList = [];

  @override
  void initState() {
    super.initState();

    combinedSearchOptionsList = [
      {
        "title": "Orders",
        "logo": Icons.shopping_cart,
        "navigation": const OrdersViewPage(),
      },
      {
        "title": "Dispatched",
        "logo": Icons.local_shipping,
        "navigation": const DispatchOrderPage(),
      },
      {
        "title": "Visits",
        "logo": Icons.handshake,
        "navigation": VisitViewPage(
          attendanceStatus: widget.attendanceStatus,
        ),
      },
      {
        "title": "Tours",
        "logo": Icons.airplanemode_active,
        "navigation": const TourViewPage(),
      },
      {
        "title": "Attendance",
        "logo": Icons.calendar_month_rounded,
        "navigation": const AttendanceViewPage(),
      },
      {
        "title": "Targets",
        "logo": Icons.developer_board_rounded,
        "navigation": const TargetViewPage(),
      },
      {
        "title": "Brochures",
        "logo": Icons.list,
        "navigation": const BrochureViewPage(),
      },
      {
        "title": "Merchandise",
        "logo": Icons.post_add_rounded,
        "navigation": const MerchandiseViewPage(),
      },
      {
        "title": "Expenses",
        "logo": Icons.wallet,
        "navigation": const ExpenseViewPage(),
      },
      {
        "title": "Leaves",
        "logo": Icons.calendar_month,
        "navigation": const LeaveViewPage(),
      },
      {
        "title": "Holidays",
        "logo": Icons.calendar_today,
        "navigation": const HolidayViewPage(),
      },
      {
        "title": "My Profile",
        "logo": Icons.contact_page_rounded,
        "navigation": const UserProfilePage(),
      },
    ];

    filteredSearchOptionsList = combinedSearchOptionsList;
    teSearchForOptions.addListener(() {
      String searchText = teSearchForOptions.text.trim().toLowerCase();
      setState(() {
        filteredSearchOptionsList = combinedSearchOptionsList.where((item) {
          return item['title'].toString().toLowerCase().contains(searchText);
        }).toList();
      });
    });
  }

  @override
  void dispose() {
    teSearchForOptions.dispose();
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
            text: "Search for Options",
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: CustomTextField(controller: teSearchForOptions, context: context, errorMsg: "", isLabelVisible: false, labelText: "", hintText: "Search...", inputType: TextInputType.text, actionType: TextInputAction.done),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                itemCount: filteredSearchOptionsList.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 120,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 1,
                ),
                itemBuilder: (context, index) {
                  return optionCircularCardUi(
                    context,
                    filteredSearchOptionsList[index]['logo'],
                    filteredSearchOptionsList[index]['title'],
                    filteredSearchOptionsList[index]['navigation'],
                  );
                },
              ),
            ),
          ],
        ));
  }

  generateOptionsList(BuildContext context) {
    List<Widget> data = [];

    if (filteredSearchOptionsList.isNotEmpty) {
      for (int i = 0; i < filteredSearchOptionsList.length; i++) {
        data.add(optionCircularCardUi(context, filteredSearchOptionsList[i]['logo'], filteredSearchOptionsList[i]['title'].toString(), filteredSearchOptionsList[i]['navigation']));
      }
      if (data.isNotEmpty) {
        return data;
      } else {
        data.add(optionCircularCardUi(context, Icons.close, '', const SizedBox()));
        return data;
      }
    } else {
      data.add(optionCircularCardUi(context, Icons.close, '', const SizedBox()));
      return data;
    }
  }
}

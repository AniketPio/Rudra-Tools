import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/attendance/view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/dashboard.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/expense/view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/merchandise/view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/order/view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/holiday_view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/target_view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/tours/view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/visit/view.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/leave_view.dart';

class SideBarViewPage extends StatelessWidget {
  const SideBarViewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: SizeConfig.screenWidth! / 3,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColors.white,
      ),
      margin: EdgeInsets.only(top: SizeConfig.blockSizeHorizontal! * 2),
      padding: const EdgeInsets.all(10),
      child: ListView(
        children: [
          listCentralUi(context, "Dashboard", Icons.home, const DashboardPage(), false),
          listCentralUi(context, "Orders", Icons.shopping_cart, const OrdersViewPage(), true),
          listCentralUi(
              context,
              "Visits",
              Icons.handshake,
              const VisitViewPage(
                attendanceStatus: 'out',
              ),
              true),
          listCentralUi(context, "Tours", Icons.airplanemode_on, const TourViewPage(), true),
          listCentralUi(context, "Attendance", Icons.calendar_month_rounded, const AttendanceViewPage(), true),
          listCentralUi(context, "Targets", Icons.developer_board_rounded, const TargetViewPage(), true),
          listCentralUi(context, "Merchandise", Icons.post_add_rounded, const MerchandiseViewPage(), true),
          listCentralUi(context, "Expenses", Icons.wallet, const ExpenseViewPage(), true),
          listCentralUi(context, "Leaves", Icons.calendar_month, const LeaveViewPage(), true),
          listCentralUi(context, "Holidays", Icons.calendar_today, const HolidayViewPage(), true),
        ],
      ),
    );
  }

  Widget listCentralUi(BuildContext context, String title, IconData icon, Widget navigation, bool isBackAble) {
    return Material(
            color: Colors.transparent,
            child: ListTile(
      onTap: () {
        customNavigation(context, navigation, isBackAble);
      },
      title: CustomText(
        text: title,
        size: 16,
        fontWeight: FontWeight.w500,
      ),
      leading: Icon(icon),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 16,
      ),
      ),
    );
  }
}

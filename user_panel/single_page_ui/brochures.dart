import 'dart:developer';
import 'dart:io';

import 'package:adminsalesbaordnew/projects/rudra/user_panel/apis.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:adminsalesbaordnew/app_info_and_api/api_work.dart';
import 'package:adminsalesbaordnew/custom_code/custom_color_code.dart';
import 'package:adminsalesbaordnew/custom_code/custom_functions.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text.dart';
import 'package:adminsalesbaordnew/custom_code/custom_text_form_field.dart';
import 'package:adminsalesbaordnew/custom_code/responsive.dart';
import 'package:adminsalesbaordnew/custom_code/sizeConfig.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/model/brochures_model.dart';
import 'package:adminsalesbaordnew/projects/rudra/user_panel/single_page_ui/side_bar_view.dart';

String resolveBrochureUrl(String? file) {
  String path = (file ?? "").trim();
  if (path.isEmpty) return "";
  if (path.startsWith("http://") || path.startsWith("https://")) return path;
  return "$brochureBaseUrl${path.startsWith("/") ? "" : "/"}$path";
}

class BrochureViewPage extends StatefulWidget {
  const BrochureViewPage({super.key});

  @override
  State<BrochureViewPage> createState() => _BrochureViewPageState();
}

class _BrochureViewPageState extends State<BrochureViewPage> {
  TextEditingController teBrochureFilter = TextEditingController();

  bool isDataLoading = true, isSearchOptionVisible = false;
  BrochureModel? brochureApiResponse;
  List<Brochure> brochureList = [];
  List<Brochure> filteredBrochureList = [];

  Future fetchBrochures() async {
    setState(() {
      isDataLoading = true;
    });

    var brochureApi = await CallApiRequest(apiUrl: brochuresApiUrl, requestType: 1, body: {}).sendRequest();

    if (brochureApi != null) {
      brochureApiResponse = BrochureModel.fromJson(brochureApi);
      if (brochureApiResponse!.success!) {
        if (brochureList.isNotEmpty) brochureList.clear();
        brochureList = brochureApiResponse!.brochures ?? [];
        filteredBrochureList = brochureList;
        applyFilter();
      }
    } else {
      if (mounted) apiCallFailAlert(context, false);
    }

    isDataLoading = false;
    setState(() {});
  }

  void applyFilter() {
    String searchText = teBrochureFilter.text.trim().toLowerCase();
    filteredBrochureList = brochureList.where((item) {
      return item.note.toString().toLowerCase().contains(searchText);
    }).toList();
  }

  @override
  void initState() {
    isDataLoading = true;
    super.initState();
    Future.delayed(Duration.zero, () async {
      await fetchBrochures();
    });

    teBrochureFilter.addListener(() {
      setState(() {
        applyFilter();
      });
    });
  }

  @override
  void dispose() {
    teBrochureFilter.dispose();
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
        title: const CustomText(text: "Brochures", fontWeight: FontWeight.w600, color: AppColors.white),
        bottom: isSearchOptionVisible
            ? PreferredSize(
          preferredSize: Size.fromHeight(SizeConfig.blockSizeHorizontal! * (Responsive.isMobile(context) ? 18 : 8)),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: CustomTextField(controller: teBrochureFilter, context: context, errorMsg: "", isLabelVisible: false, labelText: "", hintText: "Search...", inputType: TextInputType.text, actionType: TextInputAction.done),
          ),
        )
            : null,
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                isSearchOptionVisible = !isSearchOptionVisible;
                if (!isSearchOptionVisible) teBrochureFilter.clear();
              });
            },
            icon: isSearchOptionVisible ? const Icon(Icons.close_rounded) : const Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: isDataLoading ? customLoading(context) : buildUi(context),
    );
  }

  Widget buildUi(BuildContext context) {
    if (brochureApiResponse != null && brochureApiResponse!.success!) {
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
    if (filteredBrochureList.isEmpty) {
      return const Center(
        child: CustomText(text: "No Record Found", size: 16, fontWeight: FontWeight.w300, color: AppColors.iconGray),
      );
    }

    return ListView.builder(
      itemCount: filteredBrochureList.length,
      itemBuilder: (context, index) {
        Brochure brochureItem = filteredBrochureList.elementAt(index);

        return Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: AppColors.white),
          padding: const EdgeInsets.all(10),
          margin: (index == (filteredBrochureList.length - 1)) ? EdgeInsets.only(bottom: SizeConfig.blockSizeHorizontal! * 22) : const EdgeInsets.only(bottom: 10),
          width: SizeConfig.screenWidth,
          child: Material(
            color: Colors.transparent,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: () {
                openBrochure(brochureItem.file);
              },
              title: CustomText(text: brochureItem.note, size: 16, fontWeight: FontWeight.w500),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: "Share",
                    onPressed: () {
                      shareBrochure(brochureItem.file!);
                    },
                    icon: const Icon(Icons.share),
                  ),
                  IconButton(
                    tooltip: "View",
                    onPressed: () {
                      openBrochure(brochureItem.file);
                    },
                    icon: const Icon(Icons.remove_red_eye_rounded),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Kotlin: images open in the app, pdf opens in an external viewer, anything else -> "No file found"
  Future openBrochure(String? file) async {

    log(file.toString());
    String fileUrl = resolveBrochureUrl(file);
    String lowerUrl = fileUrl.toLowerCase();

    if (lowerUrl.contains(".jpg") || lowerUrl.contains(".jpeg") || lowerUrl.contains(".png")) {
      imageView(context, false, null, fileUrl);
    } else if (lowerUrl.contains(".pdf")) {
      bool isLaunched = false;
      try {
        isLaunched = await launchUrl(Uri.parse(fileUrl), mode: LaunchMode.externalApplication);
      } catch (e) {
        isLaunched = false;
      }
      if (!isLaunched) {
        toast("No app found to open this file", AppColors.error, AppColors.white, 16);
      }
    } else {
      toast("No file found", AppColors.error, AppColors.white, 16);
    }
  }

  // Kotlin: downloadAndShareFile -> download to a temp file, then open the share sheet

  Future<void> shareBrochure(String fileUrl) async {
    log(fileUrl);

    String url = resolveBrochureUrl(fileUrl);

    if (url.isEmpty) {
      toast("No file found", AppColors.error, AppColors.white, 16);
      return;
    }

    customLoadingAlert(context);

    File? downloadedFile;

    try {
      Uri uri = Uri.parse(url);

      http.Response response = await http.get(uri);

      if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
        Directory tempDir = await getTemporaryDirectory();

        String fileName = uri.pathSegments.isNotEmpty
            ? uri.pathSegments.last
            : "brochure_${DateTime.now().millisecondsSinceEpoch}";

        downloadedFile = File('${tempDir.path}/$fileName');

        await downloadedFile.writeAsBytes(response.bodyBytes);
      }
    } catch (e) {
      log("Brochure download error: $e");
    }

    if (mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }

    if (downloadedFile == null) {
      toast("Download failed", AppColors.error, AppColors.white, 16);
      return;
    }


    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile(downloadedFile.path),
          ],
          subject: "Share Brochure",
        ),
      );
    } catch (e) {
      log("Brochure sharing error: $e");
      toast("Unable to share file", AppColors.error, AppColors.white, 16);
    } finally {
      // Delete temporary file after sharing
      if (await downloadedFile.exists()) {
        await downloadedFile.delete();
        log("Temporary brochure file deleted");
      }
    }
  }

}
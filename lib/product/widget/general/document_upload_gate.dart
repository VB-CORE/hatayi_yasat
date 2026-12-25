import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lifeclient/core/theme/app_context_colors.dart';
import 'package:lifeclient/product/init/language/locale_keys.g.dart';
import 'package:lifeclient/product/package/file_picker/file_picker_manager.dart';
import 'package:lifeclient/product/utility/constants/app_icons.dart';
import 'package:lifeclient/product/widget/app_bar/page_app_bar.dart';
import 'package:lifeclient/product/widget/general/empty_state_view.dart';

/// Shows [child], a form that needs a document upload, only where documents can
/// be uploaded; otherwise tells the user to continue in the mobile app.
final class DocumentUploadGate extends StatelessWidget {
  const DocumentUploadGate({
    required this.titleKey,
    required this.child,
    super.key,
  });

  final String titleKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (FilePickerManager.isUploadSupported) return child;
    return Scaffold(
      appBar: PageAppBar(pageTitle: titleKey),
      body: Center(
        child: EmptyStateView(
          icon: AppIcons.info,
          title: LocaleKeys.fileUpload_mobileOnlyTitle.tr(),
          description: LocaleKeys.fileUpload_mobileOnlyDescription.tr(),
          iconBackgroundColor: context.appColors.ink25,
          iconColor: context.appColors.ink400,
        ),
      ),
    );
  }
}

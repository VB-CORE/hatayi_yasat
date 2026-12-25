import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:kartal/kartal.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/core/theme/app_colors.dart';
import 'package:lifeclient/core/theme/app_radius.dart';
import 'package:lifeclient/core/theme/app_spacing.dart';
import 'package:lifeclient/core/theme/app_text.dart';
import 'package:lifeclient/features/community/rate/view/rate_comment_list_view.dart';
import 'package:lifeclient/features/merchant_panel/view/widget/merchant_showcase_card.dart';
import 'package:lifeclient/features/place_detail/mixin/place_detail_view_mixin.dart';
import 'package:lifeclient/features/place_detail/view_model/place_detail_view_model.dart';
import 'package:lifeclient/features/place_detail/view_model/place_showcase_view_model.dart';
import 'package:lifeclient/product/init/language/locale_keys.g.dart';
import 'package:lifeclient/product/package/maps/map_overlay_io.dart'
    if (dart.library.js_interop) 'package:lifeclient/product/package/maps/map_overlay_web.dart';
import 'package:lifeclient/product/package/maps/maps_support.dart';
import 'package:lifeclient/product/package/maps/maps_support_io.dart'
    if (dart.library.js_interop) 'package:lifeclient/product/package/maps/maps_support_web.dart';
import 'package:lifeclient/product/utility/constants/app_icon_sizes.dart';
import 'package:lifeclient/product/utility/constants/index.dart';
import 'package:lifeclient/product/utility/extension/store_etension.dart';
import 'package:lifeclient/product/utility/extension/web_size_extension.dart';
import 'package:lifeclient/product/utility/mixin/app_provider_mixin.dart';
import 'package:lifeclient/product/widget/bounceable/bounceable.dart';
import 'package:lifeclient/product/widget/general/general_not_found_widget.dart';
import 'package:lifeclient/product/widget/general/index.dart';
import 'package:lifeclient/product/widget/general/map_unavailable_view.dart';
import 'package:lifeclient/product/widget/image/custom_image_with_view_dialog.dart';
import 'package:lifeclient/product/widget/mosaic_page/view/mosaic_collapsing_page.dart';
import 'package:lifeclient/product/widget/pill/status_pill.dart';
import 'package:lifeclient/product/widget/rating/place_rating_label.dart';

part 'widget/place_address_card.dart';
part 'widget/place_detail_tab_bar.dart';
part 'widget/place_detail_tab_content.dart';
part 'widget/place_summary_card.dart';
part 'widget/tabs/place_detail_about.dart';
part 'widget/tabs/place_detail_comments.dart';
part 'widget/tabs/place_detail_showcase.dart';

enum _PlaceDetailTab {
  about(LocaleKeys.placeDetailView_tabAbout),
  comments(LocaleKeys.placeDetailView_tabComments);

  const _PlaceDetailTab(this.labelKey);

  final String labelKey;

  static List<_PlaceDetailTab> visibleFor(StoreModel store) => [
    about,
    if (store.isCommentEnabled) comments,
  ];
}

final class PlaceDetailView extends ConsumerStatefulWidget {
  const PlaceDetailView({required this.store, required this.id, super.key});

  final StoreModel store;
  final String id;

  @override
  ConsumerState<PlaceDetailView> createState() => _PlaceDetailViewState();
}

final class _PlaceDetailViewState extends ConsumerState<PlaceDetailView>
    with PlaceDetailViewMixin {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(placeDetailViewModelProvider(args));
    final store = state.storeModel;

    if (state.isError || state.isFetching) {
      return Scaffold(
        appBar: AppBar(),
        body: state.isError
            ? GeneralNotFoundWidget(
                title: LocaleKeys.notification_placeNotFoundErrorMessage.tr(),
                onRefresh: () => unawaited(
                  ref.read(placeDetailViewModelProvider(args).notifier).retry(),
                ),
              )
            : const PlaceShimmerList(),
      );
    }

    final tabs = _PlaceDetailTab.visibleFor(store);

    return DefaultTabController(
      length: tabs.length,
      child: MosaicCollapsingPage(
        showLoeading: true,

        header: PlaceSummaryCard(
          store: store,
          onCall: onCall,
          onComment: onComment,
        ),
        pinnedHeader: tabs.length > AppConstants.kOne
            ? _PlaceDetailTabBar(tabs: tabs)
            : null,

        slivers: [
          SliverPadding(
            padding: const PagePadding.generalAllLow(),
            sliver: SliverToBoxAdapter(
              child: _PlaceDetailTabContent(
                store: store,
                tabs: tabs,
                onCall: onCall,
                onCopyAddress: onCopyAddress,
                onOpenMaps: onOpenMaps,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

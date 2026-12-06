import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../marketplace/controllers/marketplace_controller.dart';
import '../../marketplace/views/marketplace_panel.dart';
import '../controllers/stores_controller.dart';
import 'stores_list_panel.dart';

/// تبويب الاكتشاف: متاجر أو منتجات عبر السوق كاملاً.
class StoresView extends StatefulWidget {
  const StoresView({super.key});

  @override
  State<StoresView> createState() => _StoresViewState();
}

class _StoresViewState extends State<StoresView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late int _searchTabIndex;

  StoresController get _stores => Get.find<StoresController>();
  MarketplaceController get _marketplace => Get.find<MarketplaceController>();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _searchTabIndex = _tabs.index;
    _tabs.addListener(_onDiscoverTabChanged);
  }

  void _onDiscoverTabChanged() {
    if (_tabs.indexIsChanging) {
      FocusManager.instance.primaryFocus?.unfocus();
      return;
    }
    final index = _tabs.index;
    if (index != _searchTabIndex && mounted) {
      setState(() => _searchTabIndex = index);
    }
  }

  @override
  void dispose() {
    _tabs.removeListener(_onDiscoverTabChanged);
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('اكتشف'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(
              icon: Icon(Icons.shopping_bag_outlined, size: 22),
              text: 'منتجات',
            ),
            Tab(
              icon: Icon(Icons.storefront_outlined, size: 22),
              text: 'متاجر',
            ),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DiscoverSearchStrip(
            tabIndex: _searchTabIndex,
            stores: _stores,
            marketplace: _marketplace,
          ),
          const Divider(height: 1),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: const [
                MarketplacePanel(),
                StoresListPanel(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// حقلا البحث (واحد لكل تبويب) — [TabBar] يبقى ثابتاً في الـ AppBar.
class _DiscoverSearchStrip extends StatelessWidget {
  const _DiscoverSearchStrip({
    required this.tabIndex,
    required this.stores,
    required this.marketplace,
  });

  final int tabIndex;
  final StoresController stores;
  final MarketplaceController marketplace;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: IndexedStack(
          index: tabIndex,
          sizing: StackFit.loose,
          alignment: Alignment.topCenter,
          children: [
            _DiscoverSearchBlock(
              subtitle: 'منتجات من كل المتاجر',
              hint: 'ابحث عن منتج (مثلاً: بيتزا، كولا)',
              controller: marketplace.searchController,
              onChanged: marketplace.onQueryChanged,
              onClear: marketplace.clearQuery,
            ),
            _DiscoverSearchBlock(
              subtitle: 'تصفّح المتاجر',
              hint: 'ابحث عن متجر',
              controller: stores.searchController,
              onChanged: stores.onQueryChanged,
              onClear: stores.clearQuery,
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscoverSearchBlock extends StatelessWidget {
  const _DiscoverSearchBlock({
    required this.subtitle,
    required this.hint,
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final String subtitle;
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.cyanInk,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          scrollPadding: const EdgeInsets.only(bottom: 120),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: const Icon(Icons.search),
            isDense: true,
            filled: true,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 12,
            ),
            suffixIcon: ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                if (controller.text.isEmpty) {
                  return const SizedBox.shrink();
                }
                return IconButton(
                  tooltip: 'مسح البحث',
                  icon: const Icon(Icons.close),
                  onPressed: onClear,
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
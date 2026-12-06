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

  StoresController get _stores => Get.find<StoresController>();
  MarketplaceController get _marketplace => Get.find<MarketplaceController>();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _tabs.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (_tabs.indexIsChanging) return;
    setState(() {});
  }

  @override
  void dispose() {
    _tabs.removeListener(_onTabChanged);
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isStoresTab = _tabs.index == 1;
    final searchController =
        isStoresTab ? _stores.searchController : _marketplace.searchController;
    final onChanged =
        isStoresTab ? _stores.onQueryChanged : _marketplace.onQueryChanged;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text('اكتشف'),
            Text(
              isStoresTab ? 'متاجر قريبة منك' : 'منتجات من كل المتاجر',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.cyanInk,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(120),
          child: Column(
            children: [
              TabBar(
                controller: _tabs,
                tabs: const [
                  Tab(
                    height: 44,
                    icon: Icon(Icons.shopping_bag_outlined, size: 20),
                    text: 'منتجات',
                  ),
                  Tab(
                    height: 44,
                    icon: Icon(Icons.storefront_outlined, size: 20),
                    text: 'متاجر',
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: TextField(
                  key: ValueKey(isStoresTab ? 'store-search' : 'product-search'),
                  controller: searchController,
                  onChanged: onChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: isStoresTab
                        ? 'ابحث عن متجر'
                        : 'ابحث عن منتج (مثلاً: بيتزا، كولا)',
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    filled: true,
                    suffixIcon: isStoresTab
                        ? _SearchClearButton(
                            query: _stores.query,
                            onClear: _stores.clearQuery,
                          )
                        : _SearchClearButton(
                            query: _marketplace.query,
                            onClear: _marketplace.clearQuery,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: const [
          MarketplacePanel(),
          StoresListPanel(),
        ],
      ),
    );
  }
}

class _SearchClearButton extends StatelessWidget {
  const _SearchClearButton({
    required this.query,
    required this.onClear,
  });

  final RxString query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => query.value.isEmpty
          ? const SizedBox.shrink()
          : IconButton(
              tooltip: 'مسح البحث',
              icon: const Icon(Icons.close),
              onPressed: onClear,
            ),
    );
  }
}
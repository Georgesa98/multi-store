import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/api/error_messages.dart';
import '../../reviews/models/public_review.dart';
import '../repositories/store_repository.dart';

class StoreReviewsController extends GetxController {
  StoreReviewsController(this._repository, this.storeSlug, this.storeName);

  final StoreRepository _repository;
  final String storeSlug;
  final String storeName;

  static const pageSize = 10;

  final reviews = <PublicReview>[].obs;
  final isFirstLoad = true.obs;
  final isLoadingMore = false.obs;
  final hasMore = false.obs;
  final error = RxnString();

  final scrollController = ScrollController();
  int _page = 1;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    load();
  }

  Future<void> load({bool refresh = false}) async {
    error.value = null;
    if (refresh || reviews.isEmpty) isFirstLoad.value = true;
    isLoadingMore.value = false;

    try {
      final page = await _repository.reviews(
        storeSlug,
        page: 1,
        pageSize: pageSize,
        ordering: '-created_at',
      );
      reviews.assignAll(page.results);
      _page = 1;
      hasMore.value = page.hasMore;
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      isFirstLoad.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isFirstLoad.value || isLoadingMore.value || !hasMore.value) return;

    final nextPage = _page + 1;
    isLoadingMore.value = true;
    try {
      final page = await _repository.reviews(
        storeSlug,
        page: nextPage,
        pageSize: pageSize,
        ordering: '-created_at',
      );
      reviews.addAll(page.results);
      _page = nextPage;
      hasMore.value = page.hasMore;
    } catch (_) {
    } finally {
      isLoadingMore.value = false;
    }
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    if (scrollController.position.extentAfter > 320) return;
    loadMore();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}
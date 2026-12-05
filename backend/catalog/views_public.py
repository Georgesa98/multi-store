"""Public catalogue browsing for the customer app."""

from datetime import timedelta
from decimal import Decimal, InvalidOperation

from django.db.models import Count, Exists, IntegerField, OuterRef, Prefetch, Q, Subquery, Sum
from django.db.models.functions import Coalesce
from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework import generics
from rest_framework.exceptions import ValidationError
from rest_framework.permissions import AllowAny

from analytics.models import DailyProductStat
from analytics.services import report_date
from catalog.models import Category, Product, ProductImage, ProductVariant
from catalog.serializers import (
    CategorySerializer,
    MarketplaceCategorySerializer,
    MarketplaceProductSerializer,
    ProductPublicDetailSerializer,
    ProductPublicSerializer,
)
from core.cache import PublicCacheMixin
from core.enums import ProductStatus, StoreStatus
from stores.models import Store


def _public_products(store=None):
    queryset = Product.objects.filter(
        status=ProductStatus.ACTIVE,
        is_available=True,
    )
    if store is None:
        queryset = queryset.filter(store__status=StoreStatus.ACTIVE)
    else:
        queryset = queryset.filter(store=store)
    return (
        queryset.select_related("store", "category")
        .prefetch_related(
            Prefetch("variants", queryset=ProductVariant.objects.filter(is_active=True)),
            Prefetch("images", queryset=ProductImage.objects.order_by("sort_order")),
        )
        .order_by("name")
    )


def _visible_store_or_404(slug):
    return generics.get_object_or_404(Store, slug=slug, status=StoreStatus.ACTIVE)


def _truthy(value) -> bool:
    return value in ("true", "1", "True")


def _decimal_param(params, name):
    raw = params.get(name)
    if raw in (None, ""):
        return None
    try:
        return Decimal(raw)
    except (InvalidOperation, TypeError, ValueError):
        raise ValidationError({name: ["Must be a number."]}) from None


@extend_schema(tags=["Browse"])
class PublicCategoryListView(PublicCacheMixin, generics.ListAPIView):
    permission_classes = [AllowAny]
    serializer_class = CategorySerializer
    pagination_class = None

    def get_queryset(self):
        if getattr(self, "swagger_fake_view", False):
            return Category.objects.none()
        store = _visible_store_or_404(self.kwargs["slug"])
        return Category.objects.filter(
            Q(store=store) | Q(store__isnull=True), is_active=True
        ).order_by("sort_order", "name")


@extend_schema(tags=["Browse"])
class PublicProductListView(PublicCacheMixin, generics.ListAPIView):
    permission_classes = [AllowAny]
    serializer_class = ProductPublicSerializer

    @extend_schema(
        parameters=[
            OpenApiParameter("category", str, description="Category slug"),
            OpenApiParameter("q", str),
            OpenApiParameter("min_price", float),
            OpenApiParameter("max_price", float),
            OpenApiParameter("in_stock", bool),
        ]
    )
    def get(self, request, *args, **kwargs):
        return super().get(request, *args, **kwargs)

    def get_queryset(self):
        if getattr(self, "swagger_fake_view", False):
            return Product.objects.none()
        store = _visible_store_or_404(self.kwargs["slug"])
        qs = _public_products(store)
        params = self.request.query_params

        if category := params.get("category"):
            qs = qs.filter(category__slug=category)
        if q := params.get("q"):
            qs = qs.filter(Q(name__icontains=q) | Q(description__icontains=q))
        if (min_price := _decimal_param(params, "min_price")) is not None:
            qs = qs.filter(variants__is_active=True, variants__price__gte=min_price)
        if (max_price := _decimal_param(params, "max_price")) is not None:
            qs = qs.filter(variants__is_active=True, variants__price__lte=max_price)
        if _truthy(params.get("in_stock")):
            qs = qs.filter(variants__is_active=True, variants__stock_qty__gt=0)

        return qs.distinct()


@extend_schema(tags=["Browse"])
class MarketplaceProductListView(PublicCacheMixin, generics.ListAPIView):
    permission_classes = [AllowAny]
    serializer_class = MarketplaceProductSerializer
    ordering_fields = (
        "name",
        "price",
        "sold_count",
        "avg_rating",
        "created_at",
        "sold_7d",
    )

    @extend_schema(
        parameters=[
            OpenApiParameter("q", str, description="Search product name and description"),
            OpenApiParameter("store", str, description="Store slug"),
            OpenApiParameter("category", str, description="Category name, case-insensitive"),
            OpenApiParameter(
                "min_price", float, description="At least one active variant at or above this price"
            ),
            OpenApiParameter(
                "max_price", float, description="At least one active variant at or below this price"
            ),
            OpenApiParameter("in_stock", bool, description="At least one active variant in stock"),
            OpenApiParameter(
                "ordering",
                str,
                enum=[
                    "name",
                    "-name",
                    "price",
                    "-price",
                    "sold_count",
                    "-sold_count",
                    "avg_rating",
                    "-avg_rating",
                    "created_at",
                    "-created_at",
                    "sold_7d",
                    "-sold_7d",
                ],
                description=(
                    "`-sold_count` is popular, `-sold_7d` is trending over the last seven days."
                ),
            ),
        ]
    )
    def get(self, request, *args, **kwargs):
        return super().get(request, *args, **kwargs)

    def get_queryset(self):
        if getattr(self, "swagger_fake_view", False):
            return Product.objects.none()

        # A product with no active variant has no price and no card.
        qs = _public_products().filter(
            Exists(ProductVariant.objects.filter(product=OuterRef("pk"), is_active=True))
        )
        params = self.request.query_params

        if q := params.get("q"):
            qs = qs.filter(Q(name__icontains=q) | Q(description__icontains=q))
        if store := params.get("store"):
            qs = qs.filter(store__slug=store)
        if category := params.get("category"):
            qs = qs.filter(category__name__iexact=category)
        if (min_price := _decimal_param(params, "min_price")) is not None:
            qs = qs.filter(
                Exists(
                    ProductVariant.objects.filter(
                        product=OuterRef("pk"), is_active=True, price__gte=min_price
                    )
                )
            )
        if (max_price := _decimal_param(params, "max_price")) is not None:
            qs = qs.filter(
                Exists(
                    ProductVariant.objects.filter(
                        product=OuterRef("pk"), is_active=True, price__lte=max_price
                    )
                )
            )
        if _truthy(params.get("in_stock")):
            qs = qs.filter(
                Exists(
                    ProductVariant.objects.filter(
                        product=OuterRef("pk"), is_active=True, stock_qty__gt=0
                    )
                )
            )

        # Rollups only cover completed days, so `sold_7d` is the last seven of them.
        start = report_date() - timedelta(days=6)
        recent = (
            DailyProductStat.objects.filter(
                product=OuterRef("pk"),
                date__gte=start,
                date__lt=report_date(),
            )
            .values("product")
            .annotate(total=Sum("qty_sold"))
            .values("total")[:1]
        )
        return qs.annotate(
            price=Subquery(
                ProductVariant.objects.filter(product=OuterRef("pk"), is_active=True)
                .order_by("price")
                .values("price")[:1]
            ),
            sold_7d=Coalesce(Subquery(recent, output_field=IntegerField()), 0),
        ).order_by("-sold_count", "name")


@extend_schema(tags=["Browse"])
class MarketplaceCategoryListView(PublicCacheMixin, generics.ListAPIView):
    permission_classes = [AllowAny]
    serializer_class = MarketplaceCategorySerializer
    pagination_class = None

    def get_queryset(self):
        if getattr(self, "swagger_fake_view", False):
            return Category.objects.none()
        return (
            Category.objects.filter(
                is_active=True,
                products__status=ProductStatus.ACTIVE,
                products__is_available=True,
                products__variants__is_active=True,
                products__store__status=StoreStatus.ACTIVE,
            )
            .values("name")
            .annotate(
                product_count=Count("products", distinct=True),
                store_count=Count("products__store", distinct=True),
            )
            .order_by("name")
        )


@extend_schema(tags=["Browse"])
class PublicProductDetailView(PublicCacheMixin, generics.RetrieveAPIView):
    permission_classes = [AllowAny]
    serializer_class = ProductPublicDetailSerializer
    lookup_field = "slug"

    def get_queryset(self):
        store = _visible_store_or_404(self.kwargs["store_slug"])
        return _public_products(store)

    def get_object(self):
        queryset = self.get_queryset()
        return generics.get_object_or_404(queryset, slug=self.kwargs["slug"])

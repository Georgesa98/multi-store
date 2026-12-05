"""Public store and catalogue browsing, plus delivery quoting."""

from datetime import timedelta
from decimal import Decimal

import pytest
from django.urls import reverse
from django.utils import timezone

from analytics.models import DailyProductStat
from analytics.services import report_date
from catalog import services as catalog_services
from catalog.models import Product, ProductVariant
from core.enums import ProductStatus, StoreStatus
from tests.factories import zone_for_store

pytestmark = pytest.mark.django_db


def _active_product(store, name="Margherita", price="12000.00", stock=5):
    product, variant = catalog_services.create_product(
        store=store,
        name=name,
        price=price,
        stock_qty=stock,
        status=ProductStatus.ACTIVE,
    )
    return product, variant


class TestStoreBrowsing:
    def test_only_active_stores_are_listed(self, api_client, store):
        from core.enums import StoreStatus as Status
        from stores.models import Store

        Store.objects.create(
            owner=store.owner,
            slug="pending-store",
            name="Pending Store",
            status=Status.PENDING,
        )

        response = api_client.get(reverse("public:store-list"))

        assert response.status_code == 200
        assert response.data["count"] == 1
        assert response.data["results"][0]["slug"] == store.slug

    def test_search_by_name(self, api_client, store, other_store):
        response = api_client.get(reverse("public:store-list"), {"q": "burger"})

        assert response.data["count"] == 1
        assert response.data["results"][0]["slug"] == other_store.slug

    def test_radius_filter(self, api_client, store):
        store.lat, store.lng = "33.510000", "36.290000"
        store.save(update_fields=["lat", "lng"])

        near = api_client.get(
            reverse("public:store-list"),
            {"lat": "33.511000", "lng": "36.291000", "radius": "2"},
        )
        far = api_client.get(
            reverse("public:store-list"),
            {"lat": "34.730000", "lng": "36.710000", "radius": "2"},
        )

        assert near.data["count"] == 1
        assert far.data["count"] == 0

    def test_detail_includes_hours_and_partners(self, api_client, store, company):
        store.opening_hours.create(weekday=0, open_time="09:00", close_time="22:00")
        zone_for_store(store, company, radius_km="5.00")

        response = api_client.get(reverse("public:store-detail", kwargs={"slug": store.slug}))

        assert response.status_code == 200
        assert len(response.data["opening_hours"]) == 1
        assert response.data["delivery_companies"][0]["name"] == company.name

    def test_suspended_store_is_404(self, api_client, store):
        store.status = StoreStatus.SUSPENDED
        store.save(update_fields=["status"])

        response = api_client.get(reverse("public:store-detail", kwargs={"slug": store.slug}))
        assert response.status_code == 404


class TestCatalogue:
    def test_only_active_available_products_are_listed(self, api_client, store):
        _active_product(store)
        catalog_services.create_product(store=store, name="Draft Pizza")
        catalog_services.create_product(
            store=store, name="Hidden Pizza", status=ProductStatus.ACTIVE, is_available=False
        )

        response = api_client.get(reverse("public:store-product-list", kwargs={"slug": store.slug}))

        assert response.data["count"] == 1
        assert response.data["results"][0]["name"] == "Margherita"

    def test_search_and_category_filters(self, api_client, store):
        category = store.categories.create(name="Pizza", slug="pizza")
        first, _ = _active_product(store, name="Margherita")
        first.category = category
        first.save(update_fields=["category"])
        _active_product(store, name="Cola")

        searched = api_client.get(
            reverse("public:store-product-list", kwargs={"slug": store.slug}),
            {"q": "cola"},
        )
        categorized = api_client.get(
            reverse("public:store-product-list", kwargs={"slug": store.slug}),
            {"category": "pizza"},
        )

        assert searched.data["count"] == 1
        assert categorized.data["count"] == 1
        assert categorized.data["results"][0]["name"] == "Margherita"

    def test_price_and_stock_filters(self, api_client, store):
        _active_product(store, name="Cheap", price="1000.00", stock=3)
        _active_product(store, name="Pricey", price="90000.00", stock=0)

        cheap = api_client.get(
            reverse("public:store-product-list", kwargs={"slug": store.slug}),
            {"max_price": "5000"},
        )
        in_stock = api_client.get(
            reverse("public:store-product-list", kwargs={"slug": store.slug}),
            {"in_stock": "true"},
        )

        assert cheap.data["count"] == 1
        assert in_stock.data["count"] == 1
        assert in_stock.data["results"][0]["name"] == "Cheap"

    def test_product_detail(self, api_client, store):
        product, _ = _active_product(store)

        response = api_client.get(
            reverse(
                "public:store-product-detail",
                kwargs={"store_slug": store.slug, "slug": product.slug},
            )
        )

        assert response.status_code == 200
        assert response.data["price"] == "12000.00"
        assert response.data["in_stock"] is True
        assert len(response.data["variants"]) == 1

    def test_categories_endpoint(self, api_client, store):
        store.categories.create(name="Pizza", slug="pizza")

        response = api_client.get(
            reverse("public:store-category-list", kwargs={"slug": store.slug})
        )

        assert response.status_code == 200
        assert len(response.data) == 1


class TestMarketplaceProducts:
    def test_only_active_products_of_active_stores(self, api_client, store, other_store):
        _active_product(store, name="Margherita")
        catalog_services.create_product(store=store, name="Draft Pizza")
        catalog_services.create_product(
            store=store, name="Hidden Pizza", status=ProductStatus.ACTIVE, is_available=False
        )
        _active_product(other_store, name="Burger")
        other_store.status = StoreStatus.SUSPENDED
        other_store.save(update_fields=["status"])

        response = api_client.get(reverse("public:product-list"))

        assert response.status_code == 200
        assert [row["name"] for row in response.data["results"]] == ["Margherita"]

    def test_search_crosses_stores(self, api_client, store, other_store):
        _active_product(store, name="Margherita")
        _active_product(other_store, name="Chicken Shawarma")

        response = api_client.get(reverse("public:product-list"), {"q": "shawarma"})

        assert [row["name"] for row in response.data["results"]] == ["Chicken Shawarma"]

    def test_store_filter(self, api_client, store, other_store):
        _active_product(store, name="Margherita")
        _active_product(other_store, name="Burger")

        response = api_client.get(reverse("public:product-list"), {"store": other_store.slug})

        assert [row["name"] for row in response.data["results"]] == ["Burger"]

    def test_category_filter_is_a_name(self, api_client, store, other_store):
        for shop, name in ((store, "Cola"), (other_store, "Ayran")):
            category = shop.categories.create(name="Drinks", slug="drinks")
            product, _ = _active_product(shop, name=name)
            product.category = category
            product.save(update_fields=["category"])

        response = api_client.get(reverse("public:product-list"), {"category": "drinks"})

        assert [row["name"] for row in response.data["results"]] == ["Ayran", "Cola"]

    def test_price_and_stock_filters(self, api_client, store):
        _active_product(store, name="Cheap", price="1000.00", stock=3)
        _active_product(store, name="Pricey", price="90000.00", stock=0)

        cheap = api_client.get(reverse("public:product-list"), {"max_price": "5000"})
        in_stock = api_client.get(reverse("public:product-list"), {"in_stock": "true"})

        assert [row["name"] for row in cheap.data["results"]] == ["Cheap"]
        assert [row["name"] for row in in_stock.data["results"]] == ["Cheap"]

    def test_ordering_by_price(self, api_client, store):
        _active_product(store, name="Pricey", price="90000.00")
        _active_product(store, name="Cheap", price="1000.00")

        response = api_client.get(reverse("public:product-list"), {"ordering": "price"})

        assert [row["name"] for row in response.data["results"]] == ["Cheap", "Pricey"]

    def test_ordering_by_sold_count(self, api_client, store):
        slow, _ = _active_product(store, name="Slow")
        fast, _ = _active_product(store, name="Fast")
        Product.objects.filter(pk=slow.pk).update(sold_count=2)
        Product.objects.filter(pk=fast.pk).update(sold_count=9)

        response = api_client.get(reverse("public:product-list"), {"ordering": "-sold_count"})

        assert [row["name"] for row in response.data["results"]] == ["Fast", "Slow"]

    def test_ordering_by_rating(self, api_client, store):
        low, _ = _active_product(store, name="Low")
        high, _ = _active_product(store, name="High")
        Product.objects.filter(pk=low.pk).update(avg_rating=Decimal("3.00"))
        Product.objects.filter(pk=high.pk).update(avg_rating=Decimal("4.80"))

        response = api_client.get(reverse("public:product-list"), {"ordering": "-avg_rating"})

        assert [row["name"] for row in response.data["results"]] == ["High", "Low"]

    def test_ordering_by_newest(self, api_client, store):
        old, _ = _active_product(store, name="Old")
        new, _ = _active_product(store, name="New")
        Product.objects.filter(pk=old.pk).update(created_at=timezone.now() - timedelta(days=10))
        Product.objects.filter(pk=new.pk).update(created_at=timezone.now() - timedelta(days=1))

        response = api_client.get(reverse("public:product-list"), {"ordering": "-created_at"})

        assert [row["name"] for row in response.data["results"]] == ["New", "Old"]

    def test_ordering_by_seven_day_sales(self, api_client, store):
        slow, _ = _active_product(store, name="Slow")
        fast, _ = _active_product(store, name="Fast")
        _active_product(store, name="Unsold")
        for product, quantity in ((slow, 2), (fast, 9)):
            DailyProductStat.objects.create(
                store=store,
                product=product,
                date=report_date() - timedelta(days=1),
                qty_sold=quantity,
                revenue=Decimal(quantity) * Decimal("1000.00"),
            )

        response = api_client.get(reverse("public:product-list"), {"ordering": "-sold_7d"})

        assert [row["name"] for row in response.data["results"]] == [
            "Fast",
            "Slow",
            "Unsold",
        ]

    def test_a_bad_price_is_a_400(self, api_client):
        response = api_client.get(reverse("public:product-list"), {"min_price": "abc"})

        assert response.status_code == 400
        assert "min_price" in response.data

    def test_a_row_carries_its_store(self, api_client, store):
        _active_product(store, name="Margherita")

        row = api_client.get(reverse("public:product-list")).data["results"][0]

        assert row["store"]["slug"] == store.slug
        assert row["store"]["name"] == store.name

    def test_count_does_not_multiply_by_variants(self, api_client, store):
        product, _ = _active_product(store, name="Margherita")
        catalog_services.add_variant(product=product, price="14000.00", label="Large", stock_qty=2)

        response = api_client.get(reverse("public:product-list"))

        assert response.data["count"] == 1


class TestMarketplaceCategories:
    def test_same_name_across_stores_is_one_row(self, api_client, store, other_store):
        for shop, name in ((store, "Cola"), (other_store, "Ayran")):
            category = shop.categories.create(name="Drinks", slug="drinks")
            product, _ = _active_product(shop, name=name)
            product.category = category
            product.save(update_fields=["category"])

        response = api_client.get(reverse("public:category-list"))

        assert response.status_code == 200
        assert response.data == [{"name": "Drinks", "product_count": 2, "store_count": 2}]

    def test_inactive_products_and_stores_are_not_counted(self, api_client, store, other_store):
        category = store.categories.create(name="Drinks", slug="drinks")
        cola, _ = _active_product(store, name="Cola")
        cola.category = category
        cola.save(update_fields=["category"])
        catalog_services.create_product(store=store, category=category, name="Draft Cola")

        hidden, hidden_variant = _active_product(store, name="Hidden Cola")
        hidden.category = category
        hidden.save(update_fields=["category"])
        ProductVariant.objects.filter(pk=hidden_variant.pk).update(is_active=False)

        other_category = other_store.categories.create(name="Drinks", slug="drinks")
        ayran, _ = _active_product(other_store, name="Ayran")
        ayran.category = other_category
        ayran.save(update_fields=["category"])
        other_store.status = StoreStatus.SUSPENDED
        other_store.save(update_fields=["status"])

        response = api_client.get(reverse("public:category-list"))

        assert response.data == [{"name": "Drinks", "product_count": 1, "store_count": 1}]

    def test_categories_without_products_are_hidden(self, api_client, store):
        store.categories.create(name="Empty", slug="empty")

        response = api_client.get(reverse("public:category-list"))

        assert response.data == []


class TestDeliveryQuote:
    def _zone(self, store, company):
        return zone_for_store(
            store,
            company,
            radius_km="5.00",
            fee="5000.00",
            min_order_total="25000.00",
            eta_minutes=30,
        )

    def test_inside_zone_returns_fee(self, api_client, store, company):
        self._zone(store, company)

        response = api_client.post(
            reverse("public:store-delivery-quote", kwargs={"slug": store.slug}),
            {"lat": "33.512000", "lng": "36.292000"},
            format="json",
        )

        assert response.status_code == 200, response.data
        assert response.data["fee"] == "5000.00"
        assert response.data["min_order_total"] == "25000.00"
        assert response.data["eta_minutes"] == 30

    def test_outside_every_zone_is_422(self, api_client, store, company):
        self._zone(store, company)

        response = api_client.post(
            reverse("public:store-delivery-quote", kwargs={"slug": store.slug}),
            {"lat": "34.730000", "lng": "36.710000"},
            format="json",
        )

        assert response.status_code == 422

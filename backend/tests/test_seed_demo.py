"""The demo seed has to be safe to rerun and must keep the order invariants."""

from datetime import timedelta
from io import StringIO

import pytest
from django.core.management import call_command
from django.db.models import Count, Sum

from analytics.models import DailyProductStat, LedgerEntry
from analytics.services import report_date
from catalog.models import Product, ProductVariant
from core.enums import OrderStatus, PaymentStatus
from orders.models import Order
from reviews.models import Review

pytestmark = pytest.mark.django_db
FAST_HASHERS = ["django.contrib.auth.hashers.MD5PasswordHasher"]


@pytest.fixture(autouse=True)
def _fast_passwords(settings):
    settings.PASSWORD_HASHERS = FAST_HASHERS


def _seed():
    call_command(
        "seed_demo",
        "--customers",
        "6",
        "--orders",
        "8",
        "--days",
        "4",
        "--seed",
        "7",
        "--no-images",
        stdout=StringIO(),
        stderr=StringIO(),
    )


def test_seed_demo_is_idempotent():
    _seed()
    first = (
        Order.objects.count(),
        ProductVariant.objects.count(),
        Review.objects.count(),
    )
    _seed()
    assert (
        Order.objects.count(),
        ProductVariant.objects.count(),
        Review.objects.count(),
    ) == first


@pytest.mark.django_db(transaction=True)  # `flush` cannot run inside the test's atomic block
def test_reset_wipes_what_the_previous_run_left(tmp_path, settings):
    settings.MEDIA_ROOT = tmp_path
    _seed()
    assert Order.objects.count() == 8

    call_command(
        "seed_demo",
        "--reset",
        "--customers",
        "6",
        "--orders",
        "0",  # catalogue only: any order left over came from the wiped run
        "--days",
        "4",
        "--seed",
        "7",
        "--no-images",
        stdout=StringIO(),
        stderr=StringIO(),
    )

    assert Order.objects.count() == 0
    assert ProductVariant.objects.count() > 0


def test_seed_demo_feeds_the_discovery_orderings():
    _seed()

    start = report_date() - timedelta(days=6)
    assert DailyProductStat.objects.filter(date__gte=start).exists()
    assert Product.objects.values("created_at").distinct().count() > 1


def test_seed_demo_keeps_the_order_invariants():
    _seed()

    assert Order.objects.count() == 8
    for order in Order.objects.prefetch_related("items"):
        assert order.total == (
            order.subtotal + order.delivery_fee + order.tax_total - order.discount_total
        )
        assert sum(item.line_total for item in order.items.all()) == order.subtotal
        if order.status == OrderStatus.DELIVERED:
            assert order.payment_status == PaymentStatus.COLLECTED
            assert LedgerEntry.objects.filter(order=order, kind="sale").exists()

    assert not ProductVariant.objects.filter(stock_qty__lt=0).exists()
    assert not (
        Review.objects.values("order_item").annotate(count=Count("id")).filter(count__gt=1).exists()
    )
    for order in Order.objects.filter(status=OrderStatus.CANCELLED):
        restored = order.inventory_movements.aggregate(total=Sum("delta"))["total"]
        assert restored == 0, "a cancelled order must hand its stock back"

"""Idempotent demo data for local development and the hosted demo.

`seed_demo` builds a believable Damascus marketplace: four stores with their
menus, three delivery companies with zones and riders, and a history of orders
that walked the real services — cart, checkout, state machine, courier flow —
so stock movements, snapshots, ledger rows and daily rollups stay consistent.

Safe to run repeatedly: rows are keyed by deterministic slugs, emails and
idempotency keys, and `--seed` pins every random choice.

    python manage.py seed_demo
    python manage.py seed_demo --orders 40 --days 14 --seed 7
    python manage.py seed_demo --reset      # wipe the demo host and start over
"""

from datetime import timedelta
from decimal import Decimal
from io import BytesIO
from pathlib import Path
from random import Random
from shutil import rmtree

try:
    from factory.random import reseed_random as reseed_factory
    from faker import Faker
except ImportError as exc:  # pragma: no cover - dev tooling
    raise SystemExit(
        "seed_demo needs its demo tooling: pip install -r requirements-dev.txt"
    ) from exc

from django.conf import settings
from django.contrib.auth import get_user_model
from django.core.files.base import ContentFile
from django.core.management import call_command
from django.core.management.base import BaseCommand
from django.db import transaction
from django.db.models import Sum
from django.test import override_settings
from django.utils import timezone
from PIL import Image, ImageDraw, ImageFont

from accounts.models import CourierProfile, CustomerProfile
from analytics import services as analytics_services
from analytics.models import LedgerEntry, Payout
from cart import services as cart_services
from catalog.models import InventoryMovement, Product, ProductImage, ProductVariant
from core.enums import (
    CouponType,
    DeliveryStatus,
    OrderStatus,
    PayoutStatus,
    ProductStatus,
    Role,
    StoreStatus,
)
from core.exceptions import BusinessRuleViolation
from core.factories import (
    AddressFactory,
    CategoryFactory,
    CompanyFactory,
    CourierFactory,
    ProductFactory,
    StoreFactory,
    UserFactory,
    ZoneFactory,
)
from core.seed_data import (
    CANCELLED_REASONS,
    COMPANIES,
    COURIERS,
    CUSTOMERS,
    DEMO_PASSWORD,
    DISTRICTS,
    ORDER_NOTES,
    REVIEW_COMMENTS,
    STORE_REPLIES,
    STORES,
    STREETS,
)
from delivery import services as delivery_services
from delivery.models import (
    CourierLocation,
    Delivery,
    DeliveryEvent,
    DeliveryLocationPing,
)
from notifications.models import Notification
from orders import services as order_services
from orders.models import (
    CheckoutGroup,
    Coupon,
    CouponRedemption,
    Order,
    OrderItem,
    OrderStatusEvent,
)
from reviews import services as review_services
from reviews.models import Review
from stores.models import Store

User = get_user_model()

IN_FLIGHT = (
    OrderStatus.CONFIRMED,
    OrderStatus.PREPARING,
    OrderStatus.READY,
    OrderStatus.ASSIGNED,
    OrderStatus.OUT_FOR_DELIVERY,
)
TERMINAL = (OrderStatus.DELIVERED, OrderStatus.CANCELLED, OrderStatus.REFUNDED)
CASHLESS_MINIMUM = Decimal("20000.00")
PALETTE = ("#8c3b2e", "#2f5d50", "#3a4a6b", "#7a5230", "#5b3a63", "#8a6d1f")


class Command(BaseCommand):
    help = "Seed believable demo data (idempotent)."

    def add_arguments(self, parser):
        parser.add_argument(
            "--password",
            default=DEMO_PASSWORD,
            help="Password given to every seeded account.",
        )
        parser.add_argument(
            "--customers",
            type=int,
            default=len(CUSTOMERS),
            help="Generated customers on top of the two fixed demo accounts.",
        )
        parser.add_argument(
            "--orders",
            type=int,
            default=120,
            help="Order history rows to generate (0 keeps just the catalogue).",
        )
        parser.add_argument(
            "--days",
            type=int,
            default=60,
            help="How many days of history the orders are spread over.",
        )
        parser.add_argument(
            "--seed",
            type=int,
            default=42,
            help="Pins the random choices so a rerun produces the same data.",
        )
        parser.add_argument(
            "--no-images",
            action="store_true",
            help="Skip the generated store and product images.",
        )
        parser.add_argument(
            "--reset",
            action="store_true",
            help="Empty the database and its uploaded media first, then seed clean.",
        )

    def handle(self, *args, **options):
        if options["reset"]:
            self._reset()
        with transaction.atomic():
            self._seed(options)

    def _seed(self, options):
        self.password = options["password"]
        self.days = max(1, options["days"])
        self.seed = options["seed"]
        self.rng = Random(self.seed)
        self.faker = Faker()
        self.faker.seed_instance(self.seed)
        reseed_factory(self.seed)
        self.with_images = not options["no_images"]
        self.couriers = {}
        self.started_at = timezone.now()

        self._seed_platform()
        self._seed_stores()
        self._seed_companies()
        self._seed_customers(options["customers"])
        self._seed_coupons()
        if options["orders"]:
            self.fresh_orders = self._seed_orders(options["orders"])
        else:
            self.fresh_orders = []
        self._seed_reviews(self.fresh_orders)
        self._refresh_sold_counts()
        self._seed_courier_locations()
        self._roll_up()
        self._summary()

    # -- reset --------------------------------------------------------------

    def _reset(self):
        """Empty the database, then the folders these images land in.

        `flush` is Django's own truncate: it keeps the migration table, so the
        next start still migrates, and the seed rebuilds every login. The media
        folders are emptied because the rows that name those files are gone —
        a demo host reset weekly would otherwise collect orphans forever.
        """
        call_command("flush", interactive=False, verbosity=0)
        for folder in ("stores", "catalog/products"):
            rmtree(Path(settings.MEDIA_ROOT) / folder, ignore_errors=True)
        self.stdout.write(self.style.WARNING("--reset emptied the database and its demo media."))

    # -- accounts, stores, catalogue ----------------------------------------

    def _seed_platform(self):
        self.admin = UserFactory(
            email="admin@example.com",
            full_name="Platform Admin",
            role=Role.SUPER_ADMIN,
            password=self.password,
            is_staff=True,
            is_superuser=True,
        )
        for email, full_name in (
            ("customer@example.com", "Customer One"),
            ("customer2@example.com", "Customer Two"),
        ):
            self._customer(email, full_name)

    def _seed_stores(self):
        self.stores = []
        for spec in STORES:
            owner_email, owner_name = spec["owner"]
            owner = UserFactory(
                email=owner_email,
                full_name=owner_name,
                role=Role.STORE_ADMIN,
                password=self.password,
            )
            store = StoreFactory(
                slug=spec["slug"],
                code=spec["code"],
                name=spec["name"],
                owner=owner,
                description=spec["description"],
                phone=spec["phone"],
                address_text=spec["address_text"],
                lat=Decimal(spec["lat"]),
                lng=Decimal(spec["lng"]),
                status=StoreStatus.ACTIVE,
            )
            self.stores.append(store)
            if self.with_images:
                self._attach_store_images(store)

            for sort_order, category_spec in enumerate(spec["categories"]):
                category = CategoryFactory(
                    store=store,
                    name=category_spec["name"],
                    sort_order=sort_order,
                )
                for item in category_spec["products"]:
                    product = ProductFactory(
                        store=store,
                        category=category,
                        name=item["name"],
                        description=item["description"],
                        price=Decimal(item["price"]),
                        stock=item["stock"],
                    )
                    # A fresh catalogue would make "new arrivals" meaningless:
                    # every card would share one timestamp. Backdate only what
                    # this run created, so a re-run leaves old dates alone.
                    if product.created_at >= self.started_at:
                        Product.objects.filter(pk=product.pk).update(
                            created_at=timezone.now()
                            - timedelta(
                                days=self.rng.randint(0, self.days),
                                hours=self.rng.randint(0, 23),
                            )
                        )
                    if self.with_images:
                        self._attach_product_image(product)

    # A hired rider gets an invite mail; the address is fictional, so keep it in
    # the process instead of the console (or an SMTP server) of a demo host.
    @override_settings(EMAIL_BACKEND="django.core.mail.backends.locmem.EmailBackend")
    def _seed_companies(self):
        self.companies = {}
        for spec in COMPANIES:
            owner_email, owner_name = spec["owner"]
            owner = UserFactory(
                email=owner_email,
                full_name=owner_name,
                role=Role.DELIVERY_ADMIN,
                password=self.password,
            )
            company = CompanyFactory(
                slug=spec["slug"],
                name=spec["name"],
                owner=owner,
                description=spec["description"],
                phone=spec["phone"],
                address_text=spec["address_text"],
                lat=Decimal(spec["lat"]),
                lng=Decimal(spec["lng"]),
            )
            self.companies[company.slug] = company
            for zone in spec["zones"]:
                ZoneFactory(
                    company=company,
                    name=zone["name"],
                    center_lat=company.lat,
                    center_lng=company.lng,
                    radius_km=Decimal(zone["radius_km"]),
                    fee=Decimal(zone["fee"]),
                    min_order_total=Decimal(zone["min_order_total"]),
                    eta_minutes=zone["eta_minutes"],
                )

        for spec in STORES:
            store = Store.objects.get(slug=spec["slug"])
            for priority, company_slug in enumerate(spec["partners"]):
                delivery_services.activate_partner(
                    store=store,
                    company=self.companies[company_slug],
                    priority=priority,
                )

        for spec in COURIERS:
            profile = CourierFactory(
                company=self.companies[spec["company"]],
                email=spec["email"],
                full_name=spec["full_name"],
                phone=spec["phone"],
                vehicle=spec["vehicle"],
                plate=spec["plate"],
            )
            profile.user.set_password(self.password)
            profile.user.save(update_fields=["password"])
            self.couriers.setdefault(profile.company_id, []).append(profile.user)

    def _seed_customers(self, count):
        for index in range(max(0, count)):
            if index < len(CUSTOMERS):
                email, full_name = CUSTOMERS[index]
            else:
                email = f"customer{index + 3}@example.com"
                full_name = CUSTOMERS[index % len(CUSTOMERS)][1]
            self._customer(email, full_name)

    def _customer(self, email, full_name):
        user = UserFactory(
            email=email,
            full_name=full_name,
            role=Role.CUSTOMER,
            password=self.password,
            phone=self.faker.numerify("+9639########"),
        )
        profile, _ = CustomerProfile.objects.get_or_create(user=user)
        if user.addresses.exists():
            return user

        address = self._address(user, "Home", default=True)
        if self.rng.random() < 0.25:
            self._address(user, "Work", default=False)
        profile.default_address = address
        profile.save(update_fields=["default_address", "updated_at"])
        return user

    def _address(self, customer, label, *, default):
        district = self.rng.choice(DISTRICTS)
        return AddressFactory(
            customer=customer,
            label=label,
            line1=(
                f"{self.rng.choice(STREETS)} {self.faker.random_int(1, 120)}, {district['name']}"
            ),
            city="Damascus",
            lat=self._jitter(district["lat"]),
            lng=self._jitter(district["lng"]),
            is_default=default,
        )

    def _jitter(self, coordinate):
        """A few hundred metres off the district centre so routes differ."""
        return Decimal(str(round(float(coordinate) + self.rng.uniform(-0.008, 0.008), 6)))

    def _seed_coupons(self):
        store_coupons = (
            ("pizza-place", "PIZZA10", CouponType.PERCENT, "10.00", "15000.00", "5000.00"),
            ("sweets-and-coffee", "SWEET15", CouponType.PERCENT, "15.00", "20000.00", "7000.00"),
        )
        for slug, code, kind, value, minimum, cap in store_coupons:
            Coupon.objects.get_or_create(
                store_id=Store.objects.get(slug=slug).id,
                code=code,
                defaults={
                    "discount_type": kind,
                    "value": Decimal(value),
                    "min_order_total": Decimal(minimum),
                    "max_discount": Decimal(cap),
                },
            )
        Coupon.objects.get_or_create(
            store=None,
            code="WELCOME5",
            defaults={
                "discount_type": CouponType.FIXED,
                "value": Decimal("5000.00"),
                "min_order_total": Decimal("10000.00"),
            },
        )

    # -- orders -------------------------------------------------------------

    def _seed_orders(self, count):
        customers = list(
            User.objects.filter(role=Role.CUSTOMER, addresses__isnull=False).distinct()
        )
        stores = list(Store.objects.filter(status=StoreStatus.ACTIVE).select_related("owner"))
        created = []
        if not customers or not stores:
            return created

        for index, placed_at in enumerate(self._order_times(count)):
            customer = self.rng.choice(customers)
            store = self.rng.choice(stores)
            order = self._place_order(
                customer=customer,
                address=customer.addresses.first(),
                store=store,
                key=f"demo:{self.seed}:{index:04d}",
            )
            if order is None:
                continue
            self._advance(order, self._target_status(placed_at), placed_at)
            created.append(order)
        return created

    def _order_times(self, count):
        """Chronological timestamps: history in business hours, a live queue now."""
        now = timezone.now()
        report_tz = analytics_services.report_tz()
        live = min(count, max(4, count // 6))
        times = []
        for _ in range(count - live):
            # Bias history towards the last days so the seven-day trending
            # window has data; the oldest orders still span the full range.
            days_ago = max(2, int(self.days * (self.rng.random() ** 2)))
            local = (now - timedelta(days=days_ago)).astimezone(report_tz)
            times.append(
                local.replace(
                    hour=self.rng.randint(10, 22),
                    minute=self.rng.randint(0, 59),
                    second=0,
                    microsecond=0,
                )
            )
        for _ in range(live):
            times.append(now - timedelta(minutes=self.rng.randint(1, 36 * 60)))
        return sorted(times)

    def _target_status(self, placed_at):
        age = timezone.now() - placed_at
        if age > timedelta(days=2):
            return self.rng.choices(
                [OrderStatus.DELIVERED, OrderStatus.CANCELLED, OrderStatus.REFUNDED],
                weights=[75, 20, 5],
            )[0]
        if age < timedelta(minutes=25) and self.rng.random() < 0.15:
            return OrderStatus.PENDING
        return self.rng.choices(
            [
                OrderStatus.DELIVERED,
                OrderStatus.CANCELLED,
                OrderStatus.REFUNDED,
                *IN_FLIGHT,
            ],
            weights=[40, 10, 3, 6, 8, 10, 11, 12],
        )[0]

    def _place_order(self, *, customer, address, store, key):
        if CheckoutGroup.objects.filter(idempotency_key=key).exists():
            return None

        cart = cart_services.get_or_create_cart(customer=customer, store=store)
        variants = list(
            ProductVariant.objects.filter(
                product__store=store,
                product__status=ProductStatus.ACTIVE,
                product__is_available=True,
                is_active=True,
                stock_qty__gte=2,
            )
        )
        if not variants:
            return None

        picks = self.rng.sample(variants, k=min(len(variants), self.rng.randint(2, 4)))
        for variant in picks:
            cart_services.add_item(cart=cart, variant=variant, quantity=self.rng.randint(1, 2))

        # Every zone has a minimum order; fill the basket instead of failing checkout.
        spare = [variant for variant in variants if variant not in picks]
        while cart_services.cart_subtotal(cart) < CASHLESS_MINIMUM and spare:
            cart_services.add_item(cart=cart, variant=spare.pop(), quantity=1)
        if cart_services.cart_subtotal(cart) < CASHLESS_MINIMUM:
            cart.delete()
            return None

        if self.rng.random() < 0.18:
            code = "PIZZA10" if store.slug == "pizza-place" else "WELCOME5"
            try:
                cart_services.apply_coupon(cart=cart, code=code)
            except BusinessRuleViolation:
                pass

        group = order_services.checkout(
            customer=customer,
            address=address,
            store_ids=[store.id],
            notes=self.rng.choice(ORDER_NOTES),
            idempotency_key=key,
        )
        return group.orders.get(store=store)

    def _advance(self, order, target, placed_at):
        store_admin = order.store.owner
        if target == OrderStatus.PENDING:
            return self._restamp(order, placed_at)

        if target == OrderStatus.CANCELLED:
            steps = [OrderStatus.CONFIRMED, OrderStatus.PREPARING, OrderStatus.READY]
            stage = self.rng.randrange(len(steps) + 1)
            for status in steps[:stage]:
                order_services.transition(order=order, to_status=status, actor=store_admin)
            actor = order.customer if stage < 2 else store_admin
            order_services.cancel(
                order=order, actor=actor, reason=self.rng.choice(CANCELLED_REASONS)
            )
            return self._restamp(order, placed_at)

        for step in (OrderStatus.CONFIRMED, OrderStatus.PREPARING, OrderStatus.READY):
            order_services.transition(order=order, to_status=step, actor=store_admin)
            if step == target:
                return self._restamp(order, placed_at)

        delivery = Delivery.objects.get(order=order)
        couriers = self.couriers.get(delivery.company_id) or []
        if not couriers:
            return self._restamp(order, placed_at)
        courier = self.rng.choice(couriers)

        delivery_services.accept_offer(delivery, courier=courier)
        if target == OrderStatus.ASSIGNED:
            return self._restamp(order, placed_at)

        delivery_services.pickup(delivery, courier=courier)
        if target == OrderStatus.OUT_FOR_DELIVERY:
            return self._restamp(order, placed_at)

        delivery_services.deliver(delivery, courier=courier, note="Handed to the customer.")
        if target == OrderStatus.REFUNDED:
            order_services.transition(
                order=order,
                to_status=OrderStatus.REFUNDED,
                actor=self.admin,
                note="Customer reported a missing item.",
            )
        return self._restamp(order, placed_at)

    def _restamp(self, order, placed_at):
        """Backdate the whole chain, because `auto_now_add` cannot be set.

        Daily rollups, payouts and delivery-performance read these timestamps,
        so a history seeded in one minute would otherwise report one busy day.
        """
        order.refresh_from_db()
        if order.status in (OrderStatus.DELIVERED, OrderStatus.REFUNDED):
            finish = placed_at + timedelta(minutes=self.rng.randint(35, 80))
        elif order.status == OrderStatus.CANCELLED:
            finish = placed_at + timedelta(minutes=self.rng.randint(5, 90))
        else:
            finish = timezone.now()

        Order.objects.filter(pk=order.pk).update(
            created_at=placed_at,
            updated_at=finish,
            delivered_at=finish if order.delivered_at else None,
            cancelled_at=finish if order.cancelled_at else None,
        )
        CheckoutGroup.objects.filter(pk=order.group_id).update(
            created_at=placed_at, updated_at=finish
        )
        OrderItem.objects.filter(order=order).update(created_at=placed_at)
        InventoryMovement.objects.filter(order=order).update(created_at=placed_at)
        CouponRedemption.objects.filter(order=order).update(created_at=placed_at)
        LedgerEntry.objects.filter(order=order).update(created_at=finish)
        Notification.objects.filter(data__order_id=str(order.pk)).update(created_at=finish)

        self._restamp_events(OrderStatusEvent.objects.filter(order=order), placed_at, finish)
        self._restamp_events(
            DeliveryEvent.objects.filter(delivery__order=order),
            placed_at + timedelta(minutes=5),
            finish,
        )

        delivery = Delivery.objects.filter(order=order).first()
        if delivery is None:
            return
        span = max(finish - placed_at, timedelta(minutes=1))
        stamps = {"created_at": placed_at + timedelta(minutes=1)}
        for field, ratio in (
            ("requested_at", 0.2),
            ("offered_at", 0.2),
            ("accepted_at", 0.4),
            ("picked_up_at", 0.6),
            ("delivered_at", 1.0),
            ("cash_collected_at", 1.0),
        ):
            if getattr(delivery, field) is not None:
                stamps[field] = placed_at + span * ratio
        Delivery.objects.filter(pk=delivery.pk).update(**stamps)

    def _restamp_events(self, queryset, start, finish):
        events = list(queryset.order_by("created_at"))
        if not events:
            return
        step = max(finish - start, timedelta(minutes=1)) / len(events)
        for index, event in enumerate(events):
            type(event).objects.filter(pk=event.pk).update(created_at=start + step * index)

    # -- reviews and live map ----------------------------------------------

    def _seed_reviews(self, orders):
        for order in orders:
            order.refresh_from_db()
            # `post_review` only accepts a delivered order; a refunded one is out.
            if order.status != OrderStatus.DELIVERED:
                continue
            for item in order.items.all():
                if Review.objects.filter(order_item=item).exists():
                    continue
                if self.rng.random() > 0.55:
                    continue
                review = review_services.post_review(
                    order_item=item,
                    customer=order.customer,
                    rating=self.rng.choices([5, 4, 3], weights=[60, 30, 10])[0],
                    comment=self.rng.choice(REVIEW_COMMENTS),
                )
                if self.rng.random() < 0.4:
                    review_services.reply(review=review, reply=self.rng.choice(STORE_REPLIES))
                Review.objects.filter(pk=review.pk).update(
                    created_at=(order.delivered_at or timezone.now()) + timedelta(hours=3)
                )

    def _refresh_sold_counts(self):
        for product in Product.objects.all():
            sold = OrderItem.objects.filter(
                product=product,
                order__status__in=(OrderStatus.DELIVERED, OrderStatus.REFUNDED),
            ).aggregate(total=Sum("quantity"))["total"]
            Product.objects.filter(pk=product.pk).update(sold_count=sold or 0)

    def _seed_courier_locations(self):
        for profile in CourierProfile.objects.select_related("user"):
            district = self.rng.choice(DISTRICTS)
            CourierLocation.objects.update_or_create(
                courier=profile.user,
                defaults={
                    "lat": self._jitter(district["lat"]),
                    "lng": self._jitter(district["lng"]),
                    "accuracy_m": Decimal("8.00"),
                    "is_online": True,
                },
            )

        active = Delivery.objects.filter(
            status__in=(DeliveryStatus.ACCEPTED, DeliveryStatus.PICKED_UP)
        )
        for delivery in active:
            if delivery.location_pings.exists():
                continue
            district = self.rng.choice(DISTRICTS)
            for _ in range(3):
                DeliveryLocationPing.objects.create(
                    delivery=delivery,
                    lat=self._jitter(district["lat"]),
                    lng=self._jitter(district["lng"]),
                )

        CourierProfile.objects.update(is_available=True)
        busy = active.values_list("courier_id", flat=True)
        CourierProfile.objects.filter(user_id__in=busy).update(is_available=False)

    # -- analytics ----------------------------------------------------------

    def _roll_up(self):
        today = analytics_services.report_date()
        first_day = today - timedelta(days=self.days)
        if first_day < today:
            analytics_services.rollup_range(first_day, today - timedelta(days=1))

        week = analytics_services.week_start(first_day)
        while week + timedelta(days=7) <= today:
            analytics_services.materialise_payouts(week)
            week += timedelta(days=7)

        # Old weeks are paid, last week is settled, the newest one waits.
        for payout in Payout.objects.order_by("period_start"):
            weeks_old = (today - payout.period_start).days // 7
            if weeks_old >= 3 and payout.status == PayoutStatus.PENDING:
                payout = analytics_services.settle_payout(payout)
            if weeks_old >= 4 and payout.status == PayoutStatus.SETTLED:
                analytics_services.mark_payout_paid(payout)

    # -- generated images ---------------------------------------------------

    def _attach_store_images(self, store):
        color = PALETTE[store.id.int % len(PALETTE)]
        if not store.logo:
            store.logo.save(
                f"{store.slug}-logo.png", self._image(store.name, (256, 256), color), save=True
            )
        if not store.cover:
            store.cover.save(
                f"{store.slug}-cover.png", self._image(store.name, (960, 480), color), save=True
            )

    def _attach_product_image(self, product):
        if product.images.exists():
            return
        color = PALETTE[product.id.int % len(PALETTE)]
        photo = ProductImage(product=product, alt=product.name)
        photo.image.save(
            f"{product.slug}.png", self._image(product.name, (640, 420), color), save=True
        )

    def _image(self, title, size, color):
        # shortcut: flat placeholder rectangles, not photography; replace with
        # real storefront imagery when the demo has to sell something.
        image = Image.new("RGB", size, color)
        draw = ImageDraw.Draw(image)
        font = ImageFont.load_default(size=max(16, size[1] // 8))
        draw.text((size[0] // 12, size[1] * 3 // 5), title[:28], fill="white", font=font)
        buffer = BytesIO()
        image.save(buffer, "PNG")
        return ContentFile(buffer.getvalue())

    # -- output -------------------------------------------------------------

    def _summary(self):
        self.stdout.write(
            self.style.SUCCESS(
                f"{Store.objects.count()} stores, {len(self.companies)} companies, "
                f"{CourierProfile.objects.count()} couriers, {User.objects.count()} users, "
                f"{Product.objects.count()} products, {Order.objects.count()} orders, "
                f"{Review.objects.count()} reviews."
            )
        )
        self.stdout.write(
            "Logins: admin@example.com (platform), owner@pizza.example (store), "
            "customer@example.com (customer), courier@pizza.example (courier)"
        )
        self.stdout.write(f"Demo password: {self.password}")

"""factory_boy factories for the demo data.

Same rule as `tests/factories.py`: entities are built directly, but anything
with a business rule behind it is created through the service the API calls, so
a seeded product carries its initial `InventoryMovement` and a courier carries
its company. The command supplies the curated values; the factory only decides
how the row is made.
"""

from decimal import Decimal

import factory
from django.contrib.auth import get_user_model
from django.utils.text import slugify

from accounts.models import Address, CourierProfile
from catalog import services as catalog_services
from catalog.models import Category, Product
from core.enums import (
    CompanyStatus,
    MemberRole,
    ProductStatus,
    Role,
    StoreStatus,
    Vehicle,
)
from core.seed_data import DEMO_PASSWORD
from delivery import services as delivery_services
from delivery.models import CompanyMembership, DeliveryCompany, DeliveryZone
from stores.models import OpeningHours, Store, StoreMembership

User = get_user_model()


class UserFactory(factory.django.DjangoModelFactory):
    """`create_user` so the password is hashed, and the same email is reused.

    `django_get_or_create` is not enough here: the manager is what hashes the
    password, and a rerun with a different `--password` must fix an account
    that already exists instead of silently keeping the old one.
    """

    class Meta:
        model = User

    email = factory.Sequence(lambda n: f"user{n}@demo.example")
    full_name = "Demo User"
    phone = ""
    role = Role.CUSTOMER

    @classmethod
    def _create(cls, model_class, *args, **kwargs):
        password = kwargs.pop("password", DEMO_PASSWORD)
        existing = model_class.objects.filter(email__iexact=kwargs["email"]).first()
        if existing is not None:
            if not existing.check_password(password):
                existing.set_password(password)
                existing.save(update_fields=["password"])
            return existing
        return model_class.objects.create_user(*args, password=password, **kwargs)


class AddressFactory(factory.django.DjangoModelFactory):
    class Meta:
        model = Address

    customer = factory.SubFactory(UserFactory)
    label = "Home"
    line1 = "Street 1"
    city = "Damascus"
    lat = Decimal("33.510600")
    lng = Decimal("36.293100")


class StoreFactory(factory.django.DjangoModelFactory):
    class Meta:
        model = Store
        django_get_or_create = ("slug",)
        skip_postgeneration_save = True

    owner = factory.SubFactory(UserFactory, role=Role.STORE_ADMIN)
    slug = factory.Sequence(lambda n: f"store-{n}")
    code = factory.Sequence(lambda n: f"ST{n:03d}")
    name = factory.Sequence(lambda n: f"Demo Store {n}")
    description = ""
    phone = ""
    address_text = "Damascus"
    status = StoreStatus.ACTIVE
    currency = "SYP"
    lat = Decimal("33.510600")
    lng = Decimal("36.293100")

    @factory.post_generation
    def setup(self, create, extracted, **kwargs):
        if not create:
            return
        StoreMembership.objects.get_or_create(
            store=self, user=self.owner, defaults={"role": MemberRole.OWNER}
        )
        if not self.opening_hours.exists():
            OpeningHours.objects.bulk_create(
                [
                    OpeningHours(
                        store=self,
                        weekday=weekday,
                        open_time="09:00",
                        close_time="23:00",
                    )
                    for weekday in range(7)
                ]
            )


class CategoryFactory(factory.django.DjangoModelFactory):
    class Meta:
        model = Category
        django_get_or_create = ("store", "slug")

    store = None
    name = factory.Sequence(lambda n: f"Category {n}")
    slug = factory.LazyAttribute(lambda obj: slugify(obj.name)[:120])
    sort_order = 0


class ProductFactory(factory.Factory):
    """A product with its `Default` variant and the restock movement."""

    class Meta:
        model = Product

    store = None
    category = None
    name = "Product"
    description = ""
    price = Decimal("10000.00")
    stock = 60

    @classmethod
    def _create(
        cls,
        model_class,
        store,
        category=None,
        name="Product",
        description="",
        price=Decimal("10000.00"),
        stock=60,
    ):
        existing = Product.objects.filter(store=store, name=name).first()
        if existing is not None:
            return existing
        product, _ = catalog_services.create_product(
            store=store,
            name=name,
            category=category,
            description=description,
            status=ProductStatus.ACTIVE,
            price=price,
            stock_qty=stock,
        )
        return product


class CompanyFactory(factory.django.DjangoModelFactory):
    class Meta:
        model = DeliveryCompany
        django_get_or_create = ("slug",)
        skip_postgeneration_save = True

    owner = factory.SubFactory(UserFactory, role=Role.DELIVERY_ADMIN)
    slug = factory.Sequence(lambda n: f"company-{n}")
    name = factory.Sequence(lambda n: f"Delivery Co {n}")
    description = ""
    phone = ""
    address_text = "Damascus"
    status = CompanyStatus.ACTIVE
    lat = Decimal("33.510600")
    lng = Decimal("36.293100")

    @factory.post_generation
    def setup(self, create, extracted, **kwargs):
        if not create:
            return
        CompanyMembership.objects.get_or_create(
            company=self, user=self.owner, defaults={"role": MemberRole.OWNER}
        )


class ZoneFactory(factory.django.DjangoModelFactory):
    class Meta:
        model = DeliveryZone
        django_get_or_create = ("company", "name")

    company = None
    name = "Downtown"
    center_lat = Decimal("33.510600")
    center_lng = Decimal("36.293100")
    radius_km = Decimal("12.00")
    fee = Decimal("5000.00")
    min_order_total = Decimal("15000.00")
    eta_minutes = 30


class CourierFactory(factory.Factory):
    """Riders are company employees; `create_courier` owns that rule."""

    class Meta:
        model = CourierProfile

    company = None
    email = factory.Sequence(lambda n: f"courier{n}@demo.example")
    full_name = "Courier"
    phone = ""
    vehicle = Vehicle.MOTORCYCLE
    plate = ""

    @classmethod
    def _create(
        cls,
        model_class,
        company,
        email,
        full_name,
        phone="",
        vehicle=Vehicle.MOTORCYCLE,
        plate="",
    ):
        existing = CourierProfile.objects.filter(user__email__iexact=email).first()
        if existing is not None:
            return existing
        return delivery_services.create_courier(
            company=company,
            email=email,
            full_name=full_name,
            phone=phone,
            vehicle=vehicle,
            plate=plate,
        )

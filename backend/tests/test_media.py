"""Public uploads are served by the API; delivery proofs stay private."""

import pytest

pytestmark = pytest.mark.django_db

PNG = b"\x89PNG\r\n\x1a\n"


@pytest.fixture
def media_root(settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path
    return tmp_path


def _write(root, name, data=PNG):
    path = root / name
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    return data


def test_a_public_product_image_opens(client, media_root):
    data = _write(media_root, "catalog/products/margherita.png")

    response = client.get("/media/catalog/products/margherita.png")

    assert response.status_code == 200
    assert response["Content-Type"] == "image/png"
    assert b"".join(response.streaming_content) == data


def test_store_and_company_images_open(client, media_root):
    for name in ("stores/logos/pizza.png", "stores/covers/pizza.png", "companies/logos/fast.png"):
        _write(media_root, name)

        response = client.get(f"/media/{name}")

        assert response.status_code == 200
        response.close()


def test_a_delivery_proof_is_not_served(client, media_root):
    _write(media_root, "delivery/proofs/proof.png")

    response = client.get("/media/delivery/proofs/proof.png")

    assert response.status_code == 404


def test_traversal_cannot_reach_a_proof(client, media_root):
    _write(media_root, "delivery/proofs/proof.png")

    response = client.get("/media/catalog/products/../../delivery/proofs/proof.png")

    assert response.status_code == 404


def test_an_unlisted_prefix_is_not_served(client, media_root):
    _write(media_root, "catalog/other/secret.png")

    response = client.get("/media/catalog/other/secret.png")

    assert response.status_code == 404


def test_a_missing_file_is_a_404(client, media_root):
    response = client.get("/media/catalog/products/missing.png")

    assert response.status_code == 404


def test_writes_are_not_allowed(client, media_root):
    _write(media_root, "catalog/products/margherita.png")

    response = client.post("/media/catalog/products/margherita.png")

    assert response.status_code == 405

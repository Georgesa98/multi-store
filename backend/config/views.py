"""Small views that are not part of the API surface.

`healthz` exists for the container runtime (Docker HEALTHCHECK / Coolify),
`api_docs` renders the reference page from the schema the process would serve,
so the page cannot describe an API this build does not have, and `public_media`
publishes the uploads the contract links to.
"""

import posixpath

from django.conf import settings
from django.db import connections
from django.http import Http404, JsonResponse
from django.template.response import TemplateResponse
from django.views.decorators.http import require_safe
from django.views.static import serve
from drf_spectacular.generators import SchemaGenerator

# The upload prefixes the public contract links to. Delivery proof photos share
# the media volume but are deliberately absent: suspension/evidence material is
# not a storefront image.
PUBLIC_MEDIA_PREFIXES = (
    "catalog/products/",
    "stores/logos/",
    "stores/covers/",
    "companies/logos/",
    "companies/covers/",
)


@require_safe
def public_media(request, path):
    """Serve the public uploads; anything else on the media volume is 404.

    The path is normalised before the allowlist check, so
    `catalog/products/../../delivery/proofs/x` cannot walk out of it. Assumes
    filesystem media under `MEDIA_ROOT`; move to object storage when images
    stop being demo-sized.
    """
    path = posixpath.normpath(path).lstrip("/")
    if not path.startswith(PUBLIC_MEDIA_PREFIXES):
        raise Http404
    # shortcut: daphne streams each file per request; a CDN or object storage
    # is the upgrade path when image traffic matters.
    response = serve(request, path, document_root=settings.MEDIA_ROOT)
    response["Cache-Control"] = "public, max-age=86400"
    response["X-Content-Type-Options"] = "nosniff"
    return response


def healthz(request):
    """Liveness plus a database round trip. Never cached, never authenticated."""
    try:
        with connections["default"].cursor() as cursor:
            cursor.execute("SELECT 1")
    except Exception:  # noqa: BLE001 - any failure means "not ready"
        return JsonResponse({"status": "unavailable"}, status=503)
    return JsonResponse({"status": "ok"})


def api_docs(request):
    """The Scalar reference page, with the contract embedded.

    The schema is generated here instead of fetched by the browser for two
    reasons: the page is behind the docs credential, and a fetch from a gated
    page depends on the browser replaying that credential, which is not
    something to bet the docs page on.
    """
    schema = SchemaGenerator().get_schema(request=None, public=True)
    response = TemplateResponse(request, "api/docs.html", {"schema": schema})
    response["Cache-Control"] = "no-store"
    return response

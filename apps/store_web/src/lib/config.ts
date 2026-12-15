function trimTrailingSlash(url: string) {
  return url.replace(/\/+$/, '');
}

/** API origin including `/api/v1`. */
export const apiBaseUrl = trimTrailingSlash(
  import.meta.env.VITE_API_BASE_URL ?? 'http://127.0.0.1:8000/api/v1',
);

export function apiUrl(path: string) {
  const suffix = path.startsWith('/') ? path : `/${path}`;
  return `${apiBaseUrl}${suffix}`;
}

/** Absolute URL for media returned as a path or relative URI from the API. */
export function mediaUrl(image: string | null | undefined): string {
  if (!image) return '';
  if (/^https?:\/\//i.test(image)) return image;
  const siteOrigin = apiBaseUrl.replace(/\/api\/v1\/?$/i, '');
  const path = image.startsWith('/') ? image : `/${image}`;
  return `${siteOrigin}${path}`;
}
/** Mirrors `User.role` / `AuthResponse.role` in `backend/schema.yml`. */
export type AppRole =
  | 'super_admin'
  | 'store_admin'
  | 'store_staff'
  | 'delivery_admin'
  | 'delivery_staff'
  | 'courier'
  | 'customer';

export type UserRole = AppRole;

export interface User {
  id: string;
  email: string;
  full_name: string;
  phone: string;
  role: UserRole;
}

export interface AuthResponse {
  access: string;
  refresh: string;
  role: AppRole;
  user: User;
}

export interface TokenRefreshResponse {
  access: string;
  refresh: string;
}

export interface ApiErrorBody {
  code?: string;
  detail?: string;
  message?: string;
  request_id?: string;
  [key: string]: unknown;
}

export class ApiError extends Error {
  readonly status: number;
  readonly body: ApiErrorBody | null;

  constructor(status: number, message: string, body: ApiErrorBody | null = null) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
    this.body = body;
  }
}
import { createBrowserRouter, Navigate } from 'react-router-dom';

import {
  GuestOnly,
  RequireAuth,
  RequireRole,
} from '@/auth/RequireRole';
import { DashboardLayout } from '@/layouts/DashboardLayout';
import { PlatformLayout } from '@/layouts/PlatformLayout';
import { CategoriesPage } from '@/pages/dashboard/CategoriesPage';
import { CouponsPage } from '@/pages/dashboard/CouponsPage';
import { DashboardHomePage } from '@/pages/dashboard/DashboardHomePage';
import { DeliveriesPage } from '@/pages/dashboard/DeliveriesPage';
import { InsightsPage } from '@/pages/dashboard/InsightsPage';
import { LedgerPage } from '@/pages/dashboard/LedgerPage';
import { OrderDetailPage } from '@/pages/dashboard/OrderDetailPage';
import { OrdersPage } from '@/pages/dashboard/OrdersPage';
import { PartnersPage } from '@/pages/dashboard/PartnersPage';
import { ProductDetailPage } from '@/pages/dashboard/ProductDetailPage';
import { ProductNewPage } from '@/pages/dashboard/ProductNewPage';
import { ProductsPage } from '@/pages/dashboard/ProductsPage';
import { ReviewsPage } from '@/pages/dashboard/ReviewsPage';
import { StoreSettingsPage } from '@/pages/dashboard/StoreSettingsPage';
import { ForbiddenPage } from '@/pages/ForbiddenPage';
import { LoginPage } from '@/pages/LoginPage';
import { CompaniesPage } from '@/pages/platform/CompaniesPage';
import { PlatformHomePage } from '@/pages/platform/PlatformHomePage';
import { PlatformInsightsPage } from '@/pages/platform/PlatformInsightsPage';
import { PlatformLedgerPage } from '@/pages/platform/PlatformLedgerPage';
import { PlatformOrdersPage } from '@/pages/platform/PlatformOrdersPage';
import { PayoutsPage } from '@/pages/platform/PayoutsPage';
import { StoreNewPage } from '@/pages/platform/StoreNewPage';
import { StoresPage } from '@/pages/platform/StoresPage';
import { UsersPage } from '@/pages/platform/UsersPage';

export const router = createBrowserRouter([
  {
    path: '/',
    element: <Navigate to="/login" replace />,
  },
  {
    element: <GuestOnly />,
    children: [{ path: '/login', element: <LoginPage /> }],
  },
  { path: '/forbidden', element: <ForbiddenPage /> },
  {
    element: <RequireAuth />,
    children: [
      {
        element: <RequireRole kind="store" />,
        children: [
          {
            element: <DashboardLayout />,
            children: [
              { path: '/dashboard', element: <DashboardHomePage /> },
              { path: '/dashboard/orders', element: <OrdersPage /> },
              { path: '/dashboard/orders/:id', element: <OrderDetailPage /> },
              { path: '/dashboard/products', element: <ProductsPage /> },
              { path: '/dashboard/products/new', element: <ProductNewPage /> },
              { path: '/dashboard/products/:id', element: <ProductDetailPage /> },
              { path: '/dashboard/categories', element: <CategoriesPage /> },
              { path: '/dashboard/coupons', element: <CouponsPage /> },
              { path: '/dashboard/reviews', element: <ReviewsPage /> },
              { path: '/dashboard/deliveries', element: <DeliveriesPage /> },
              { path: '/dashboard/partners', element: <PartnersPage /> },
              { path: '/dashboard/insights', element: <InsightsPage /> },
              { path: '/dashboard/ledger', element: <LedgerPage /> },
              { path: '/dashboard/settings', element: <StoreSettingsPage /> },
            ],
          },
        ],
      },
      {
        element: <RequireRole kind="platform" />,
        children: [
          {
            element: <PlatformLayout />,
            children: [
              { path: '/platform', element: <PlatformHomePage /> },
              { path: '/platform/stores', element: <StoresPage /> },
              { path: '/platform/stores/new', element: <StoreNewPage /> },
              { path: '/platform/companies', element: <CompaniesPage /> },
              { path: '/platform/users', element: <UsersPage /> },
              { path: '/platform/orders', element: <PlatformOrdersPage /> },
              { path: '/platform/insights', element: <PlatformInsightsPage /> },
              { path: '/platform/ledger', element: <PlatformLedgerPage /> },
              { path: '/platform/payouts', element: <PayoutsPage /> },
            ],
          },
        ],
      },
    ],
  },
  { path: '*', element: <Navigate to="/login" replace /> },
], {
  basename: import.meta.env.BASE_URL,
});
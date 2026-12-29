import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom'
import { AdminLayout } from '../components/layout/AdminLayout'
import { AuthProvider } from '../features/auth/AuthProvider'
import { useAuth } from '../features/auth/useAuth'
import { LoginPage } from '../features/auth/LoginPage'
import { RequireAdmin } from '../features/auth/RequireAdmin'
import { DriversPage } from '../features/drivers/pages/DriversPage'
import { FaresPage } from '../features/fares/pages/FaresPage'
import { OverviewPage } from '../features/dashboard/pages/OverviewPage'
import { PaymentsPage } from '../features/payments/pages/PaymentsPage'
import { ReportsPage } from '../features/reports/pages/ReportsPage'
import { SettingsPage } from '../features/settings/pages/SettingsPage'
import { TripsPage } from '../features/trips/pages/TripsPage'
import { UsersPage } from '../features/users/pages/UsersPage'
import { VehiclesPage } from '../features/vehicles/pages/VehiclesPage'

function LoginRoute() {
  const { session } = useAuth()
  return session?.user.role === 'admin' ? <Navigate to="/" replace /> : <LoginPage />
}

export function AppRouter() {
  return (
    <AuthProvider>
      <BrowserRouter>
        <Routes>
          <Route path="/login" element={<LoginRoute />} />
          <Route element={<RequireAdmin />}>
            <Route element={<AdminLayout />}>
              <Route index element={<OverviewPage />} />
              <Route path="users" element={<UsersPage />} />
              <Route path="drivers" element={<DriversPage />} />
              <Route path="vehicles" element={<VehiclesPage />} />
              <Route path="trips" element={<TripsPage />} />
              <Route path="fares" element={<FaresPage />} />
              <Route path="payments" element={<PaymentsPage />} />
              <Route path="reports" element={<ReportsPage />} />
              <Route path="settings" element={<SettingsPage />} />
            </Route>
          </Route>
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </BrowserRouter>
    </AuthProvider>
  )
}

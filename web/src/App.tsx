import { Navigate, Outlet, Route, Routes } from 'react-router-dom';
import { useAuth } from './auth/AuthContext';
import { useI18n } from './i18n';
import { LoginPage, RegisterPage } from './pages/AuthPages';
import { PatientsPage } from './pages/PatientsPage';
import { PatientDetailPage } from './pages/PatientDetailPage';

function Layout() {
  const { t, toggle } = useI18n();
  const { user, logout } = useAuth();
  if (!user || user.role !== 'CAREGIVER') return <Navigate to="/login" replace />;
  return (
    <>
      <header className="topbar">
        <strong>{t.appName}</strong>
        <span className="grow" />
        <span className="muted">{user.fullName}</span>
        <button className="btn" onClick={toggle}>{t.language}</button>
        <button className="btn" onClick={logout}>{t.signOut}</button>
      </header>
      <main className="page"><Outlet /></main>
    </>
  );
}

export default function App() {
  const { toggle, t } = useI18n();
  const { user } = useAuth();
  return (
    <>
      <Routes>
        <Route path="/login" element={<LoginPage />} />
        <Route path="/register" element={<RegisterPage />} />
        <Route element={<Layout />}>
          <Route index element={<PatientsPage />} />
          <Route path="patients/:id" element={<PatientDetailPage />} />
        </Route>
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
      {!user && <button className="lang-float btn" onClick={toggle}>{t.language}</button>}
    </>
  );
}

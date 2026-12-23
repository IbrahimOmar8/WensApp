import { useState, type FormEvent } from 'react';
import { Link, Navigate, useNavigate } from 'react-router-dom';
import { useAuth } from '../auth/AuthContext';
import { useI18n } from '../i18n';
import { ErrorBox, Field } from '../components/ui';

function Shell({ title, children }: { title: string; children: React.ReactNode }) {
  const { t } = useI18n();
  return (
    <main className="auth-card">
      <h1>{t.appName}</h1>
      <h2>{title}</h2>
      {children}
    </main>
  );
}

export function LoginPage() {
  const { t } = useI18n();
  const { user, login, logout } = useAuth();
  const nav = useNavigate();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState<unknown>(null);
  const [busy, setBusy] = useState(false);
  const [patientBlocked, setPatientBlocked] = useState(false);

  if (user?.role === 'CAREGIVER') return <Navigate to="/" replace />;

  async function submit(e: FormEvent) {
    e.preventDefault(); setBusy(true); setError(null);
    try {
      const u = await login(email.trim(), password);
      if (u.role !== 'CAREGIVER') { logout(); setPatientBlocked(true); } else nav('/');
    } catch (err) { setError(err); } finally { setBusy(false); }
  }

  return (
    <Shell title={t.signIn}>
      <form onSubmit={submit}>
        <Field label={t.email}><input type="email" required value={email} onChange={e => setEmail(e.target.value)} autoComplete="username" /></Field>
        <Field label={t.password}><input type="password" required value={password} onChange={e => setPassword(e.target.value)} autoComplete="current-password" /></Field>
        <ErrorBox error={error} />
        {patientBlocked && <div className="error" role="alert">{t.patientAccount}</div>}
        <button className="btn primary" disabled={busy}>{t.signIn}</button>
      </form>
      <p className="muted">{t.noAccount} <Link to="/register">{t.register}</Link></p>
    </Shell>
  );
}

export function RegisterPage() {
  const { t } = useI18n();
  const { user, register } = useAuth();
  const nav = useNavigate();
  const [f, setF] = useState({ fullName: '', email: '', phone: '', password: '' });
  const [error, setError] = useState<unknown>(null);
  const [busy, setBusy] = useState(false);
  if (user) return <Navigate to="/" replace />;

  async function submit(e: FormEvent) {
    e.preventDefault(); setBusy(true); setError(null);
    try {
      await register({ fullName: f.fullName.trim(), email: f.email.trim(), phone: f.phone.trim() || undefined, password: f.password, role: 'CAREGIVER' });
      nav('/');
    } catch (err) { setError(err); } finally { setBusy(false); }
  }
  const set = (k: keyof typeof f) => (e: React.ChangeEvent<HTMLInputElement>) => setF({ ...f, [k]: e.target.value });

  return (
    <Shell title={t.register}>
      <form onSubmit={submit}>
        <Field label={t.fullName}><input required value={f.fullName} onChange={set('fullName')} /></Field>
        <Field label={t.email}><input type="email" required value={f.email} onChange={set('email')} /></Field>
        <Field label={t.phone}><input value={f.phone} onChange={set('phone')} /></Field>
        <Field label={t.password}><input type="password" required minLength={8} maxLength={72} value={f.password} onChange={set('password')} autoComplete="new-password" /></Field>
        <ErrorBox error={error} />
        <button className="btn primary" disabled={busy}>{t.register}</button>
      </form>
      <p className="muted">{t.haveAccount} <Link to="/login">{t.signIn}</Link></p>
    </Shell>
  );
}

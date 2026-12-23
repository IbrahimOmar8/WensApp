import type { ReactNode } from 'react';
import { errorText, useI18n } from '../i18n';

export function Field({ label, children }: { label: string; children: ReactNode }) {
  return <label className="field"><span>{label}</span>{children}</label>;
}

export function ErrorBox({ error }: { error: unknown }) {
  const { t } = useI18n();
  if (!error) return null;
  return <div className="error" role="alert">{errorText(t, error)}</div>;
}

export function Loading() {
  const { t } = useI18n();
  return <p className="muted">{t.loading}</p>;
}

export function QueryState({ isLoading, error, refetch }: { isLoading: boolean; error: unknown; refetch: () => void }) {
  const { t } = useI18n();
  if (isLoading) return <Loading />;
  if (error) return <div><ErrorBox error={error} /><button className="btn" onClick={refetch}>{t.retry}</button></div>;
  return null;
}

export function today(): string {
  const d = new Date();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  return `${d.getFullYear()}-${m}-${String(d.getDate()).padStart(2, '0')}`;
}

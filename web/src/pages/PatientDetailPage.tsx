import { useEffect, useState, type FormEvent } from 'react';
import { Link, useParams } from 'react-router-dom';
import { AdherenceChart } from '../components/AdherenceChart';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { alertApi, appointmentApi, doseApi, locationApi, medicationApi, patientApi, reportApi } from '../api/endpoints';
import type { Day, DoseStatus, ProfileInput } from '../api/types';
import { useI18n } from '../i18n';
import { ErrorBox, Field, QueryState, today } from '../components/ui';

type Tab = 'profile' | 'contacts' | 'medicines' | 'today' | 'alerts' | 'appointments' | 'location' | 'report';

export function PatientDetailPage() {
  const { t } = useI18n();
  const id = Number(useParams().id);
  const [tab, setTab] = useState<Tab>('profile');
  const patients = useQuery({ queryKey: ['patients'], queryFn: patientApi.list });
  const patient = patients.data?.find(p => p.id === id);
  // Checked in the background so the Alerts tab shows a number even when another tab is open.
  const alerts = useQuery({ queryKey: ['alerts', id], queryFn: () => alertApi.list(id), refetchInterval: 30_000 });
  const openAlerts = alerts.data?.filter(a => a.status === 'OPEN').length ?? 0;
  const hasOpenSos = alerts.data?.some(a => a.status === 'OPEN' && a.type === 'SOS') ?? false;
  const tabs: [Tab, string][] = [['profile', t.profile], ['contacts', t.contacts], ['medicines', t.medicines], ['today', t.today], ['alerts', t.alerts], ['appointments', t.appointments], ['location', t.location], ['report', t.report]];

  return (
    <section>
      <Link to="/" className="back">&larr; {t.back}</Link>
      <h2>{patient?.fullName ?? '...'}</h2>
      {patient && !patient.linked && <InviteCard patientId={id} />}
      <nav className="tabs" role="tablist">
        {tabs.map(([k, label]) => (
          <button key={k} role="tab" aria-selected={tab === k} className={tab === k ? 'tab active' : 'tab'} onClick={() => setTab(k)}>
            {label}
            {k === 'alerts' && openAlerts > 0 && <span className={hasOpenSos ? 'badge bad count' : 'badge wait count'} aria-label={`${openAlerts} ${t.open}`}>{openAlerts}</span>}
          </button>
        ))}
      </nav>
      {tab === 'profile' && <ProfileTab id={id} />}
      {tab === 'contacts' && <ContactsTab id={id} />}
      {tab === 'medicines' && <MedicinesTab id={id} />}
      {tab === 'today' && <TodayTab id={id} />}
      {tab === 'alerts' && <AlertsTab id={id} />}
      {tab === 'appointments' && <AppointmentsTab id={id} />}
      {tab === 'location' && <LocationTab id={id} />}
      {tab === 'report' && <ReportTab id={id} />}
    </section>
  );
}

function InviteCard({ patientId }: { patientId: number }) {
  const { t } = useI18n();
  const gen = useMutation({ mutationFn: () => patientApi.inviteCode(patientId) });
  return (
    <div className="panel invite">
      <h3>{t.inviteCode}</h3>
      {gen.data && (
        <p><span className="code">{gen.data.code}</span> <span className="muted">{t.codeExpires} {new Date(gen.data.expiresAt).toLocaleString()}</span></p>
      )}
      <ErrorBox error={gen.error} />
      <button className="btn" onClick={() => gen.mutate()} disabled={gen.isPending}>{t.generateCode}</button>
    </div>
  );
}

const emptyProfile: ProfileInput = { fullName: '', dateOfBirth: null, gender: null, bloodType: null, diagnosis: null, allergies: null, doctorName: null, doctorPhone: null, notes: null };

function ProfileTab({ id }: { id: number }) {
  const { t } = useI18n();
  const qc = useQueryClient();
  const q = useQuery({ queryKey: ['profile', id], queryFn: () => patientApi.profile(id) });
  const [f, setF] = useState<ProfileInput>(emptyProfile);
  useEffect(() => { if (q.data) { const { id: _id, ...rest } = q.data; setF(rest); } }, [q.data]);
  const save = useMutation({
    mutationFn: () => patientApi.updateProfile(id, f),
    onSuccess: () => { qc.invalidateQueries({ queryKey: ['profile', id] }); qc.invalidateQueries({ queryKey: ['patients'] }); },
  });
  const text = (k: keyof ProfileInput) => (e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement>) =>
    setF({ ...f, [k]: e.target.value === '' ? null : e.target.value });
  const val = (k: keyof ProfileInput) => (f[k] as string | null) ?? '';

  if (q.isLoading || q.error) return <QueryState isLoading={q.isLoading} error={q.error} refetch={q.refetch} />;
  return (
    <form className="panel" onSubmit={(e: FormEvent) => { e.preventDefault(); save.mutate(); }}>
      <div className="grid">
        <Field label={t.fullName}><input required value={f.fullName} onChange={e => setF({ ...f, fullName: e.target.value })} /></Field>
        <Field label={t.dob}><input type="date" value={val('dateOfBirth')} onChange={text('dateOfBirth')} /></Field>
        <Field label={t.gender}><input maxLength={10} value={val('gender')} onChange={text('gender')} /></Field>
        <Field label={t.bloodType}><input maxLength={5} value={val('bloodType')} onChange={text('bloodType')} /></Field>
        <Field label={t.diagnosis}><input value={val('diagnosis')} onChange={text('diagnosis')} /></Field>
        <Field label={t.allergies}><input value={val('allergies')} onChange={text('allergies')} /></Field>
        <Field label={t.doctorName}><input value={val('doctorName')} onChange={text('doctorName')} /></Field>
        <Field label={t.doctorPhone}><input value={val('doctorPhone')} onChange={text('doctorPhone')} /></Field>
      </div>
      <Field label={t.notes}><textarea rows={3} value={val('notes')} onChange={text('notes')} /></Field>
      <ErrorBox error={save.error} />
      {save.isSuccess && <p className="ok-text">{t.saved}</p>}
      <button className="btn primary" disabled={save.isPending}>{t.save}</button>
    </form>
  );
}

function ContactsTab({ id }: { id: number }) {
  const { t } = useI18n();
  const qc = useQueryClient();
  const q = useQuery({ queryKey: ['contacts', id], queryFn: () => patientApi.contacts(id) });
  const [f, setF] = useState({ name: '', phone: '', relationship: '' });
  const refresh = () => qc.invalidateQueries({ queryKey: ['contacts', id] });
  const add = useMutation({
    mutationFn: () => patientApi.addContact(id, { name: f.name.trim(), phone: f.phone.trim(), relationship: f.relationship.trim() || null }),
    onSuccess: () => { setF({ name: '', phone: '', relationship: '' }); refresh(); },
  });
  const remove = useMutation({ mutationFn: (cid: number) => patientApi.removeContact(id, cid), onSuccess: refresh });
  const full = (q.data?.length ?? 0) >= 5;

  return (
    <div>
      <QueryState isLoading={q.isLoading} error={q.error} refetch={q.refetch} />
      <ul className="list">
        {q.data?.map(c => (
          <li key={c.id}>
            <span><strong>{c.name}</strong> <span className="muted">{c.relationship}</span></span>
            <a href={`tel:${c.phone}`}>{c.phone}</a>
            <button className="btn danger" aria-label={`${t.delete} ${c.name}`} onClick={() => remove.mutate(c.id)}>{t.delete}</button>
          </li>
        ))}
      </ul>
      <ErrorBox error={remove.error} />
      {full ? <p className="muted">{t.contactLimit}</p> : (
        <form className="panel" onSubmit={(e: FormEvent) => { e.preventDefault(); add.mutate(); }}>
          <div className="grid">
            <Field label={t.name}><input required value={f.name} onChange={e => setF({ ...f, name: e.target.value })} /></Field>
            <Field label={t.phone}><input required value={f.phone} onChange={e => setF({ ...f, phone: e.target.value })} /></Field>
            <Field label={t.relationship}><input value={f.relationship} onChange={e => setF({ ...f, relationship: e.target.value })} /></Field>
          </div>
          <ErrorBox error={add.error} />
          <button className="btn primary" disabled={add.isPending}>{t.addContact}</button>
        </form>
      )}
    </div>
  );
}

const ALL_DAYS: Day[] = ['MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY'];
const short = (d: Day) => d.slice(0, 3);

function MedicinesTab({ id }: { id: number }) {
  const { t } = useI18n();
  const qc = useQueryClient();
  const q = useQuery({ queryKey: ['medications', id], queryFn: () => medicationApi.list(id) });
  const refresh = () => { qc.invalidateQueries({ queryKey: ['medications', id] }); qc.invalidateQueries({ queryKey: ['doses', id] }); };
  const [f, setF] = useState({ name: '', dosage: '', instructions: '', time: '08:00' });
  const add = useMutation({
    mutationFn: () => medicationApi.create(id, {
      name: f.name.trim(), dosage: f.dosage.trim(), instructions: f.instructions.trim() || undefined,
      schedules: f.time ? [{ timeOfDay: f.time }] : [],
    }),
    onSuccess: () => { setF({ name: '', dosage: '', instructions: '', time: '08:00' }); refresh(); },
  });
  const remove = useMutation({ mutationFn: (mid: number) => medicationApi.remove(mid), onSuccess: refresh });
  const addTime = useMutation({ mutationFn: (v: { mid: number; time: string }) => medicationApi.addSchedule(v.mid, v.time), onSuccess: refresh });
  const removeTime = useMutation({ mutationFn: (sid: number) => medicationApi.removeSchedule(sid), onSuccess: refresh });
  const [newTime, setNewTime] = useState<Record<number, string>>({});

  return (
    <div>
      <QueryState isLoading={q.isLoading} error={q.error} refetch={q.refetch} />
      {q.data?.length === 0 && <p className="muted">{t.noMedicines}</p>}
      <ul className="cards">
        {q.data?.map(m => (
          <li key={m.id} className="card static">
            <div className="between">
              <div><strong>{m.name}</strong> <span className="muted">{m.dosage}</span>
                {m.instructions && <div className="muted">{m.instructions}</div>}</div>
              <button className="btn danger" onClick={() => { if (window.confirm(t.confirmDelete)) remove.mutate(m.id); }}>{t.delete}</button>
            </div>
            <div className="chips">
              {m.schedules.map(s => (
                <span className="chip" key={s.id}>
                  {s.timeOfDay.slice(0, 5)} · {s.daysOfWeek.length === 0 || s.daysOfWeek.length === 7 ? t.everyDay : ALL_DAYS.filter(d => s.daysOfWeek.includes(d)).map(short).join(' ')}
                  <button aria-label={`${t.delete} ${s.timeOfDay}`} onClick={() => removeTime.mutate(s.id)}>×</button>
                </span>
              ))}
              <form className="inline" onSubmit={(e: FormEvent) => { e.preventDefault(); const v = newTime[m.id]; if (v) addTime.mutate({ mid: m.id, time: v }); }}>
                <input type="time" aria-label={t.addTime} value={newTime[m.id] ?? ''} onChange={e => setNewTime({ ...newTime, [m.id]: e.target.value })} />
                <button className="btn">{t.addTime}</button>
              </form>
            </div>
          </li>
        ))}
      </ul>
      <ErrorBox error={remove.error ?? addTime.error ?? removeTime.error} />
      <form className="panel" onSubmit={(e: FormEvent) => { e.preventDefault(); add.mutate(); }}>
        <h3>{t.addMedicine}</h3>
        <div className="grid">
          <Field label={t.medicine}><input required value={f.name} onChange={e => setF({ ...f, name: e.target.value })} /></Field>
          <Field label={t.dosage}><input required value={f.dosage} onChange={e => setF({ ...f, dosage: e.target.value })} /></Field>
          <Field label={t.instructions}><input value={f.instructions} onChange={e => setF({ ...f, instructions: e.target.value })} /></Field>
          <Field label={t.time}><input type="time" value={f.time} onChange={e => setF({ ...f, time: e.target.value })} /></Field>
        </div>
        <ErrorBox error={add.error} />
        <button className="btn primary" disabled={add.isPending}>{t.addMedicine}</button>
      </form>
    </div>
  );
}

function TodayTab({ id }: { id: number }) {
  const { t } = useI18n();
  const [date, setDate] = useState(today());
  const qc = useQueryClient();
  const q = useQuery({ queryKey: ['doses', id, date], queryFn: () => medicationApi.doses(id, date), refetchInterval: 60_000 });
  const take = useMutation({ mutationFn: (doseId: number) => doseApi.take(doseId), onSuccess: () => qc.invalidateQueries({ queryKey: ['doses', id] }) });
  return (
    <div>
      <Field label={t.date}><input type="date" value={date} onChange={e => e.target.value && setDate(e.target.value)} /></Field>
      <QueryState isLoading={q.isLoading} error={q.error} refetch={q.refetch} />
      {q.data?.length === 0 && <p className="muted">{t.noDoses}</p>}
      <table className="table">
        <tbody>
          {q.data?.map(d => (
            <tr key={d.id}>
              <td>{d.scheduledAt.slice(11, 16)}</td>
              <td><strong>{d.medicationName}</strong> <span className="muted">{d.dosage}</span></td>
              <td><span className={`badge ${statusClass(d.status)}`}>{t[d.status]}</span></td>
              <td className="muted">{d.actionAt ? d.actionAt.slice(11, 16) : ''}</td>
              <td>{(d.status === 'PENDING' || d.status === 'MISSED') && (
                <button className="btn" disabled={take.isPending} onClick={() => take.mutate(d.id)}>{t.markTaken}</button>
              )}</td>
            </tr>
          ))}
        </tbody>
      </table>
      <ErrorBox error={take.error} />
    </div>
  );
}
const statusClass = (s: DoseStatus) => ({ TAKEN: 'ok', PENDING: 'wait', SKIPPED: 'skip', MISSED: 'bad' }[s]);

function AlertsTab({ id }: { id: number }) {
  const { t } = useI18n();
  const qc = useQueryClient();
  const q = useQuery({ queryKey: ['alerts', id], queryFn: () => alertApi.list(id), refetchInterval: 30_000 });
  const ack = useMutation({ mutationFn: (aid: number) => alertApi.acknowledge(aid), onSuccess: () => qc.invalidateQueries({ queryKey: ['alerts', id] }) });
  return (
    <div>
      <QueryState isLoading={q.isLoading} error={q.error} refetch={q.refetch} />
      {q.data?.length === 0 && <p className="muted">{t.noAlerts}</p>}
      <ul className="list">
        {q.data?.map(a => (
          <li key={a.id}>
            <span>
              {a.type === 'SOS' && <span className="badge bad">{t.sos}</span>} <strong>{a.message}</strong>
              <div className="muted">{new Date(a.createdAt).toLocaleString()}</div>
            </span>
            {a.status === 'OPEN'
              ? <button className="btn primary" disabled={ack.isPending} onClick={() => ack.mutate(a.id)}>{t.acknowledge}</button>
              : <span className="badge ok">{t.acknowledged}</span>}
          </li>
        ))}
      </ul>
      <ErrorBox error={ack.error} />
    </div>
  );
}

function AppointmentsTab({ id }: { id: number }) {
  const { t } = useI18n();
  const qc = useQueryClient();
  const q = useQuery({ queryKey: ['appointments', id], queryFn: () => appointmentApi.list(id) });
  const [f, setF] = useState({ title: '', dateTime: '', place: '' });
  const refresh = () => qc.invalidateQueries({ queryKey: ['appointments', id] });
  const add = useMutation({
    mutationFn: () => appointmentApi.create(id, { title: f.title.trim(), dateTime: f.dateTime.length === 16 ? `${f.dateTime}:00` : f.dateTime, place: f.place.trim() || undefined }),
    onSuccess: () => { setF({ title: '', dateTime: '', place: '' }); refresh(); },
  });
  const remove = useMutation({ mutationFn: (aid: number) => appointmentApi.remove(aid), onSuccess: refresh });
  return (
    <div>
      <QueryState isLoading={q.isLoading} error={q.error} refetch={q.refetch} />
      {q.data?.length === 0 && <p className="muted">{t.noAppointments}</p>}
      <ul className="list">
        {q.data?.map(a => (
          <li key={a.id}>
            <span><strong>{a.title}</strong> <span className="muted">{a.place}</span>
              <div className="muted">{new Date(a.dateTime).toLocaleString()}</div></span>
            <button className="btn danger" aria-label={`${t.delete} ${a.title}`} onClick={() => remove.mutate(a.id)}>{t.delete}</button>
          </li>
        ))}
      </ul>
      <ErrorBox error={remove.error} />
      <form className="panel" onSubmit={(e: FormEvent) => { e.preventDefault(); add.mutate(); }}>
        <h3>{t.addAppointment}</h3>
        <div className="grid">
          <Field label={t.title}><input required value={f.title} onChange={e => setF({ ...f, title: e.target.value })} /></Field>
          <Field label={t.dateTime}><input type="datetime-local" required value={f.dateTime} onChange={e => setF({ ...f, dateTime: e.target.value })} /></Field>
          <Field label={t.place}><input value={f.place} onChange={e => setF({ ...f, place: e.target.value })} /></Field>
        </div>
        <ErrorBox error={add.error} />
        <button className="btn primary" disabled={add.isPending}>{t.addAppointment}</button>
      </form>
    </div>
  );
}

function LocationTab({ id }: { id: number }) {
  const { t } = useI18n();
  const q = useQuery({ queryKey: ['location', id], queryFn: () => locationApi.latest(id), refetchInterval: 30_000 });
  if (q.isLoading) return <QueryState isLoading error={null} refetch={q.refetch} />;
  if ((q.error as { status?: number } | null)?.status === 404) return <p className="muted">{t.noLocation}</p>;
  if (q.error || !q.data) return <QueryState isLoading={false} error={q.error} refetch={q.refetch} />;
  const { latitude: lat, longitude: lng } = q.data;
  const d = 0.005;
  const embed = `https://www.openstreetmap.org/export/embed.html?bbox=${lng - d},${lat - d},${lng + d},${lat + d}&layer=mapnik&marker=${lat},${lng}`;
  return (
    <div>
      <p>
        <strong>{t.lastSeen}:</strong> {new Date(q.data.recordedAt).toLocaleString()}
        {q.data.batteryLevel !== null && <> · <strong>{t.battery}:</strong> {q.data.batteryLevel}%</>}
      </p>
      <iframe title="map" className="map" src={embed} />
      <p><a href={`https://www.google.com/maps?q=${lat},${lng}`} target="_blank" rel="noreferrer">{t.openMap}</a></p>
    </div>
  );
}

function isoDay(d: Date) {
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
}

function ReportTab({ id }: { id: number }) {
  const { t } = useI18n();
  const end = new Date();
  const start = new Date(); start.setDate(end.getDate() - 6);
  const [from, setFrom] = useState(isoDay(start));
  const [to, setTo] = useState(isoDay(end));
  const q = useQuery({ queryKey: ['report', id, from, to], queryFn: () => reportApi.adherence(id, from, to) });
  return (
    <div>
      <div className="row no-print">
        <Field label={t.from}><input type="date" value={from} onChange={e => e.target.value && setFrom(e.target.value)} /></Field>
        <Field label={t.to}><input type="date" value={to} onChange={e => e.target.value && setTo(e.target.value)} /></Field>
      </div>
      <QueryState isLoading={q.isLoading} error={q.error} refetch={q.refetch} />
      {q.data && (
        <div className="report">
          <h3>{q.data.patientName} · {q.data.from} – {q.data.to}</h3>
          <p className="big-percent" aria-label={t.adherence}>{q.data.percent}%</p>
          <p className="muted">{t.taken} {q.data.totals.taken} · {t.skipped} {q.data.totals.skipped} · {t.missed} {q.data.totals.missed}</p>
          <h4>{t.dailyChart}</h4>
          <AdherenceChart days={q.data.days} labels={{ taken: t.taken, skipped: t.skipped, missed: t.missed, title: t.dailyChart }} />
          <table className="table">
            <thead><tr><th>{t.medicine}</th><th>{t.taken}</th><th>{t.skipped}</th><th>{t.missed}</th><th>%</th></tr></thead>
            <tbody>
              {q.data.medications.map(m => (
                <tr key={m.medicationId}><td>{m.name} <span className="muted">{m.dosage}</span></td><td>{m.counts.taken}</td><td>{m.counts.skipped}</td><td>{m.counts.missed}</td><td>{m.percent}%</td></tr>
              ))}
            </tbody>
          </table>
          <table className="table">
            <thead><tr><th>{t.day}</th><th>{t.taken}</th><th>{t.skipped}</th><th>{t.missed}</th><th>%</th></tr></thead>
            <tbody>
              {q.data.days.map(d => (
                <tr key={d.date}><td>{d.date}</td><td>{d.counts.taken}</td><td>{d.counts.skipped}</td><td>{d.counts.missed}</td><td>{d.percent}%</td></tr>
              ))}
            </tbody>
          </table>
          <button className="btn no-print" onClick={() => window.print()}>{t.print}</button>
        </div>
      )}
    </div>
  );
}

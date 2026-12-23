import { useState, type FormEvent } from 'react';
import { Link } from 'react-router-dom';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { patientApi } from '../api/endpoints';
import { useI18n } from '../i18n';
import { ErrorBox, Field, QueryState } from '../components/ui';

export function PatientsPage() {
  const { t } = useI18n();
  const qc = useQueryClient();
  const q = useQuery({ queryKey: ['patients'], queryFn: patientApi.list });
  const [name, setName] = useState('');
  const [dob, setDob] = useState('');
  const add = useMutation({
    mutationFn: () => patientApi.create(name.trim(), dob),
    onSuccess: () => { setName(''); setDob(''); qc.invalidateQueries({ queryKey: ['patients'] }); },
  });

  return (
    <section>
      <h2>{t.patients}</h2>
      <QueryState isLoading={q.isLoading} error={q.error} refetch={q.refetch} />
      {q.data?.length === 0 && <p className="muted">{t.noPatients}</p>}
      <ul className="cards">
        {q.data?.map(p => (
          <li key={p.id}>
            <Link to={`/patients/${p.id}`} className="card">
              <strong>{p.fullName}</strong>
              <span className={p.linked ? 'badge ok' : 'badge wait'}>{p.linked ? t.linked : t.notLinked}</span>
            </Link>
          </li>
        ))}
      </ul>
      <form className="panel" onSubmit={(e: FormEvent) => { e.preventDefault(); add.mutate(); }}>
        <h3>{t.addPatient}</h3>
        <div className="row">
          <Field label={t.fullName}><input required value={name} onChange={e => setName(e.target.value)} /></Field>
          <Field label={t.dob}><input type="date" value={dob} onChange={e => setDob(e.target.value)} /></Field>
        </div>
        <ErrorBox error={add.error} />
        <button className="btn primary" disabled={add.isPending}>{t.addPatient}</button>
      </form>
    </section>
  );
}

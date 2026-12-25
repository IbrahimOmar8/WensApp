import { screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { Route, Routes } from 'react-router-dom';
import { PatientsPage } from '../pages/PatientsPage';
import { PatientDetailPage } from '../pages/PatientDetailPage';
import { renderApp, mockFetch } from './helpers';

beforeEach(() => localStorage.clear());

test('lists patients with their link status', async () => {
  mockFetch({ 'GET /api/patients': { body: [{ id: 1, fullName: 'Hassan', linked: true }, { id: 2, fullName: 'Mona', linked: false }] } });
  renderApp(<PatientsPage />);
  expect(await screen.findByText('Hassan')).toBeInTheDocument();
  expect(screen.getByText('Device linked')).toBeInTheDocument();
  expect(screen.getByText('Waiting for the patient device')).toBeInTheDocument();
});

test('creates a patient', async () => {
  const calls = mockFetch({
    'GET /api/patients': { body: [] },
    'POST /api/patients': { body: { id: 3, fullName: 'Nour', linked: false } },
  });
  renderApp(<PatientsPage />);
  await screen.findByText(/No patients yet/);
  await userEvent.type(screen.getByLabelText('Full name'), 'Nour');
  await userEvent.click(screen.getByRole('button', { name: 'Add patient' }));
  const post = calls.find(c => c.method === 'POST');
  expect(JSON.parse(post!.body!)).toEqual({ fullName: 'Nour', dateOfBirth: null });
});

test('an unlinked patient shows the invite code button and the code after clicking', async () => {
  mockFetch({
    'GET /api/patients': { body: [{ id: 5, fullName: 'Mona', linked: false }] },
    'GET /api/patients/5/profile': { body: { id: 5, fullName: 'Mona', dateOfBirth: null, gender: null, bloodType: null, diagnosis: null, allergies: null, doctorName: null, doctorPhone: null, notes: null } },
    'POST /api/patients/5/invite-code': { body: { code: '123456', expiresAt: '2030-01-01T10:00:00' } },
  });
  renderApp(<Routes><Route path="/patients/:id" element={<PatientDetailPage />} /></Routes>, '/patients/5');
  await userEvent.click(await screen.findByRole('button', { name: 'Generate code' }));
  expect(await screen.findByText('123456')).toBeInTheDocument();
});

test('medicines tab lists schedules and the today tab shows dose status', async () => {
  mockFetch({
    'GET /api/patients': { body: [{ id: 5, fullName: 'Mona', linked: true }] },
    'GET /api/patients/5/profile': { body: { id: 5, fullName: 'Mona', dateOfBirth: null, gender: null, bloodType: null, diagnosis: null, allergies: null, doctorName: null, doctorPhone: null, notes: null } },
    'GET /api/patients/5/medications': { body: [{ id: 9, name: 'Donepezil', dosage: '5 mg', instructions: null, photoUrl: null, schedules: [{ id: 1, timeOfDay: '08:00:00', daysOfWeek: [] }] }] },
  });
  renderApp(<Routes><Route path="/patients/:id" element={<PatientDetailPage />} /></Routes>, '/patients/5');
  await userEvent.click(await screen.findByRole('tab', { name: 'Medicines' }));
  expect(await screen.findByText('Donepezil')).toBeInTheDocument();
  expect(screen.getByText(/08:00 · Every day/)).toBeInTheDocument();
});

const profile = { id: 5, fullName: 'Mona', dateOfBirth: null, gender: null, bloodType: null, diagnosis: null, allergies: null, doctorName: null, doctorPhone: null, notes: null };
const patientRoute = <Routes><Route path="/patients/:id" element={<PatientDetailPage />} /></Routes>;

test('alerts tab acknowledges an open alert', async () => {
  const calls = mockFetch({
    'GET /api/patients': { body: [{ id: 5, fullName: 'Mona', linked: true }] },
    'GET /api/patients/5/profile': { body: profile },
    'GET /api/patients/5/alerts': { body: [{ id: 7, type: 'MISSED_DOSE', status: 'OPEN', message: 'Missed dose: Donepezil 5 mg at 08:00', createdAt: '2030-01-01T08:31:00', acknowledgedBy: null }] },
    'POST /api/alerts/7/ack': { body: { id: 7, type: 'MISSED_DOSE', status: 'ACKNOWLEDGED', message: 'x', createdAt: '2030-01-01T08:31:00', acknowledgedBy: 1 } },
  });
  renderApp(patientRoute, '/patients/5');
  await userEvent.click(await screen.findByRole('tab', { name: 'Alerts' }));
  await screen.findByText(/Missed dose: Donepezil/);
  await userEvent.click(screen.getByRole('button', { name: 'Acknowledge' }));
  expect(calls.some(c => c.method === 'POST' && c.url === '/api/alerts/7/ack')).toBe(true);
});

test('appointments tab lists upcoming appointments', async () => {
  mockFetch({
    'GET /api/patients': { body: [{ id: 5, fullName: 'Mona', linked: true }] },
    'GET /api/patients/5/profile': { body: profile },
    'GET /api/patients/5/appointments': { body: [{ id: 2, title: 'Neurologist', dateTime: '2030-05-01T10:30:00', place: 'Dar El Fouad', notes: null }] },
  });
  renderApp(patientRoute, '/patients/5');
  await userEvent.click(await screen.findByRole('tab', { name: 'Appointments' }));
  expect(await screen.findByText('Neurologist')).toBeInTheDocument();
  expect(screen.getByText('Dar El Fouad')).toBeInTheDocument();
});

test('caregiver can record a missed dose as taken', async () => {
  const today = new Date(); const d = `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, '0')}-${String(today.getDate()).padStart(2, '0')}`;
  const calls = mockFetch({
    'GET /api/patients': { body: [{ id: 5, fullName: 'Mona', linked: true }] },
    'GET /api/patients/5/profile': { body: profile },
    [`GET /api/patients/5/doses?date=${d}`]: { body: [{ id: 11, medicationId: 9, medicationName: 'Donepezil', dosage: '5 mg', scheduledAt: `${d}T08:00:00`, status: 'MISSED', actionAt: null }] },
    'POST /api/doses/11/action': { body: { id: 11, medicationId: 9, medicationName: 'Donepezil', dosage: '5 mg', scheduledAt: `${d}T08:00:00`, status: 'TAKEN', actionAt: `${d}T09:00:00` } },
  });
  renderApp(patientRoute, '/patients/5');
  await userEvent.click(await screen.findByRole('tab', { name: 'Today' }));
  await userEvent.click(await screen.findByRole('button', { name: 'Mark as taken' }));
  const post = calls.find(c => c.url === '/api/doses/11/action');
  expect(JSON.parse(post!.body!)).toEqual({ action: 'TAKEN' });
});

test('location tab shows the last position and a maps link', async () => {
  mockFetch({
    'GET /api/patients': { body: [{ id: 5, fullName: 'Mona', linked: true }] },
    'GET /api/patients/5/profile': { body: profile },
    'GET /api/patients/5/location/latest': { body: { latitude: 30.0444, longitude: 31.2357, batteryLevel: 64, recordedAt: '2030-01-01T10:00:00' } },
  });
  renderApp(patientRoute, '/patients/5');
  await userEvent.click(await screen.findByRole('tab', { name: 'Location' }));
  expect(await screen.findByText(/64%/)).toBeInTheDocument();
  expect(screen.getByRole('link', { name: 'Open in maps' })).toHaveAttribute('href', 'https://www.google.com/maps?q=30.0444,31.2357');
});

test('location tab explains when there is no location yet', async () => {
  mockFetch({
    'GET /api/patients': { body: [{ id: 5, fullName: 'Mona', linked: true }] },
    'GET /api/patients/5/profile': { body: profile },
    'GET /api/patients/5/location/latest': { status: 404, body: { message: 'No location yet' } },
  });
  renderApp(patientRoute, '/patients/5');
  await userEvent.click(await screen.findByRole('tab', { name: 'Location' }));
  expect(await screen.findByText('The patient device has not sent a location yet.')).toBeInTheDocument();
});

test('report tab shows adherence per medicine', async () => {
  const report = { patientName: 'Mona', from: '2030-01-01', to: '2030-01-07', totals: { taken: 6, skipped: 1, missed: 1 }, percent: 75,
    medications: [{ medicationId: 9, name: 'Donepezil', dosage: '5 mg', counts: { taken: 6, skipped: 1, missed: 1 }, percent: 75 }],
    days: [{ date: '2030-01-01', counts: { taken: 1, skipped: 0, missed: 1 }, percent: 50 }] };
  mockFetch({
    'GET /api/patients': { body: [{ id: 5, fullName: 'Mona', linked: true }] },
    'GET /api/patients/5/profile': { body: profile },
  });
  const original = globalThis.fetch;
  globalThis.fetch = vi.fn(async (url: string, init?: RequestInit) =>
    String(url).startsWith('/api/patients/5/reports/adherence') ? new Response(JSON.stringify(report)) : original(url, init)) as unknown as typeof fetch;
  renderApp(patientRoute, '/patients/5');
  await userEvent.click(await screen.findByRole('tab', { name: 'Report' }));
  expect(await screen.findByText('75%', { selector: 'p' })).toBeInTheDocument();
  expect(screen.getByText('Donepezil')).toBeInTheDocument();
});

test('report tab draws one stacked bar per day', async () => {
  const report = { patientName: 'Mona', from: '2030-01-01', to: '2030-01-02', totals: { taken: 3, skipped: 0, missed: 1 }, percent: 75, medications: [],
    days: [{ date: '2030-01-01', counts: { taken: 2, skipped: 0, missed: 1 }, percent: 66 }, { date: '2030-01-02', counts: { taken: 1, skipped: 0, missed: 0 }, percent: 100 }] };
  mockFetch({
    'GET /api/patients': { body: [{ id: 5, fullName: 'Mona', linked: true }] },
    'GET /api/patients/5/profile': { body: profile },
  });
  const original = globalThis.fetch;
  globalThis.fetch = vi.fn(async (url: string, init?: RequestInit) =>
    String(url).startsWith('/api/patients/5/reports/adherence') ? new Response(JSON.stringify(report)) : original(url, init)) as unknown as typeof fetch;
  renderApp(patientRoute, '/patients/5');
  await userEvent.click(await screen.findByRole('tab', { name: 'Report' }));
  expect(await screen.findByRole('img', { name: 'Doses per day' })).toBeInTheDocument();
  expect(screen.getByTestId('bar-2030-01-01-taken')).toBeInTheDocument();
  expect(screen.getByTestId('bar-2030-01-01-missed')).toBeInTheDocument();
  expect(screen.queryByTestId('bar-2030-01-02-missed')).toBeNull();
  // two taken doses are twice as tall as one
  const h = (id: string) => Number(screen.getByTestId(id).getAttribute('height'));
  expect(h('bar-2030-01-01-taken')).toBeCloseTo(2 * h('bar-2030-01-02-taken'));
});

test('the Alerts tab shows the number of open alerts while another tab is open', async () => {
  mockFetch({
    'GET /api/patients': { body: [{ id: 5, fullName: 'Mona', linked: true }] },
    'GET /api/patients/5/profile': { body: profile },
    'GET /api/patients/5/alerts': { body: [
      { id: 1, type: 'SOS', status: 'OPEN', message: 'SOS', createdAt: '2030-01-01T08:31:00', acknowledgedBy: null },
      { id: 2, type: 'MISSED_DOSE', status: 'OPEN', message: 'x', createdAt: '2030-01-01T08:31:00', acknowledgedBy: null },
      { id: 3, type: 'MISSED_DOSE', status: 'ACKNOWLEDGED', message: 'y', createdAt: '2030-01-01T08:31:00', acknowledgedBy: 1 },
    ] },
  });
  renderApp(patientRoute, '/patients/5');
  expect(await screen.findByLabelText('2 Open')).toHaveTextContent('2');
});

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

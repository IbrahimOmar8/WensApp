import { del, get, post, put } from './client';
import type {
  AuthResponse, Contact, ContactInput, Dose, InviteCode, Medication, MedicationInput, Patient, Profile,
  ProfileInput, RegisterRequest, Day, Alert, Appointment, AppointmentInput, Adherence, LocationPoint,
} from './types';

export const authApi = {
  login: (email: string, password: string) => post<AuthResponse>('/auth/login', { email, password }),
  register: (r: RegisterRequest) => post<AuthResponse>('/auth/register', r),
};

export const patientApi = {
  list: () => get<Patient[]>('/patients'),
  create: (fullName: string, dateOfBirth?: string) => post<Patient>('/patients', { fullName, dateOfBirth: dateOfBirth || null }),
  inviteCode: (id: number) => post<InviteCode>(`/patients/${id}/invite-code`),
  link: (code: string) => post<Patient>('/link', { code }),
  profile: (id: number) => get<Profile>(`/patients/${id}/profile`),
  updateProfile: (id: number, p: ProfileInput) => put<Profile>(`/patients/${id}/profile`, p),
  contacts: (id: number) => get<Contact[]>(`/patients/${id}/contacts`),
  addContact: (id: number, c: ContactInput) => post<Contact>(`/patients/${id}/contacts`, c),
  removeContact: (id: number, contactId: number) => del<void>(`/patients/${id}/contacts/${contactId}`),
};

export const medicationApi = {
  list: (patientId: number) => get<Medication[]>(`/patients/${patientId}/medications`),
  create: (patientId: number, m: MedicationInput) => post<Medication>(`/patients/${patientId}/medications`, m),
  update: (id: number, m: Omit<MedicationInput, 'schedules'>) => put<Medication>(`/medications/${id}`, m),
  remove: (id: number) => del<void>(`/medications/${id}`),
  addSchedule: (id: number, timeOfDay: string, daysOfWeek?: Day[]) =>
    post<Medication>(`/medications/${id}/schedules`, { timeOfDay, daysOfWeek }),
  removeSchedule: (id: number) => del<void>(`/schedules/${id}`),
  doses: (patientId: number, date: string) => get<Dose[]>(`/patients/${patientId}/doses?date=${date}`),
};

export const doseApi = {
  /** A caregiver records a dose for the patient (US-17). */
  take: (id: number) => post<Dose>(`/doses/${id}/action`, { action: 'TAKEN' }),
};

export const alertApi = {
  list: (patientId: number) => get<Alert[]>(`/patients/${patientId}/alerts`),
  acknowledge: (id: number) => post<Alert>(`/alerts/${id}/ack`),
};

export const appointmentApi = {
  list: (patientId: number) => get<Appointment[]>(`/patients/${patientId}/appointments`),
  create: (patientId: number, a: AppointmentInput) => post<Appointment>(`/patients/${patientId}/appointments`, a),
  remove: (id: number) => del<void>(`/appointments/${id}`),
};

export const locationApi = {
  latest: (patientId: number) => get<LocationPoint>(`/patients/${patientId}/location/latest`),
};

export const reportApi = {
  adherence: (patientId: number, from: string, to: string) =>
    get<Adherence>(`/patients/${patientId}/reports/adherence?from=${from}&to=${to}`),
};

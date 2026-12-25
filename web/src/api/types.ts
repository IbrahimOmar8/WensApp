export type Role = 'CAREGIVER' | 'PATIENT';
export type DoseStatus = 'PENDING' | 'TAKEN' | 'SKIPPED' | 'MISSED';
export type Day = 'MONDAY' | 'TUESDAY' | 'WEDNESDAY' | 'THURSDAY' | 'FRIDAY' | 'SATURDAY' | 'SUNDAY';

export interface User { id: number; fullName: string; email: string; role: Role }
export interface AuthResponse { token: string; user: User }
export interface RegisterRequest { fullName: string; email: string; password: string; phone?: string; role: Role }

export interface Patient { id: number; fullName: string; linked: boolean }
export interface InviteCode { code: string; expiresAt: string }
export interface Profile {
  id: number; fullName: string; dateOfBirth: string | null; gender: string | null; bloodType: string | null;
  diagnosis: string | null; allergies: string | null; doctorName: string | null; doctorPhone: string | null; notes: string | null;
}
export type ProfileInput = Omit<Profile, 'id'>;
export interface Contact { id: number; name: string; phone: string; relationship: string | null }
export type ContactInput = Omit<Contact, 'id'>;

export interface Schedule { id: number; timeOfDay: string; daysOfWeek: Day[] }
export interface Medication {
  id: number; name: string; dosage: string; instructions: string | null; photoUrl: string | null; schedules: Schedule[];
}
export interface MedicationInput {
  name: string; dosage: string; instructions?: string; photoUrl?: string;
  schedules: { timeOfDay: string; daysOfWeek?: Day[] }[];
}
export interface Dose {
  id: number; medicationId: number; medicationName: string; dosage: string;
  scheduledAt: string; status: DoseStatus; actionAt: string | null;
}

export interface ApiErrorBody { message?: string; fields?: Record<string, string> }

export type AlertType = 'MISSED_DOSE' | 'SOS';
export interface Alert { id: number; type: AlertType; status: 'OPEN' | 'ACKNOWLEDGED'; message: string; createdAt: string; acknowledgedBy: number | null }
export interface Appointment { id: number; title: string; dateTime: string; place: string | null; notes: string | null }
export interface AppointmentInput { title: string; dateTime: string; place?: string; notes?: string }

export interface LocationPoint { latitude: number; longitude: number; batteryLevel: number | null; recordedAt: string }
export interface Counts { taken: number; skipped: number; missed: number }
export interface Adherence {
  patientName: string; from: string; to: string; totals: Counts; percent: number;
  medications: { medicationId: number; name: string; dosage: string; counts: Counts; percent: number }[];
  days: { date: string; counts: Counts; percent: number }[];
}

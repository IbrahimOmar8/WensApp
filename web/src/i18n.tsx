import { createContext, useContext, useEffect, useMemo, useState, type ReactNode } from 'react';

const en = {
  appName: 'Wens', signIn: 'Sign in', signOut: 'Sign out', register: 'Create account', email: 'Email', password: 'Password',
  fullName: 'Full name', phone: 'Phone', noAccount: 'No account?', haveAccount: 'Have an account?',
  patients: 'Patients', addPatient: 'Add patient', dob: 'Date of birth', save: 'Save', cancel: 'Cancel', delete: 'Delete',
  profile: 'Profile', contacts: 'Emergency contacts', medicines: 'Medicines', today: 'Today',
  linked: 'Device linked', notLinked: 'Waiting for the patient device', inviteCode: 'Invitation code',
  generateCode: 'Generate code', codeExpires: 'Valid until', gender: 'Gender', bloodType: 'Blood type', diagnosis: 'Diagnosis',
  allergies: 'Allergies', doctorName: 'Doctor', doctorPhone: 'Doctor phone', notes: 'Notes', name: 'Name', relationship: 'Relationship',
  addContact: 'Add contact', contactLimit: 'A patient can have at most 5 contacts.', medicine: 'Medicine', dosage: 'Dosage',
  instructions: 'Instructions', times: 'Times', addTime: 'Add time', addMedicine: 'Add medicine', date: 'Date',
  noPatients: 'No patients yet. Add the first one.', noMedicines: 'No medicines yet.', noDoses: 'No doses on this day.',
  status: 'Status', time: 'Time', PENDING: 'Pending', TAKEN: 'Taken', SKIPPED: 'Skipped', MISSED: 'Missed',
  everyDay: 'Every day', loading: 'Loading...', retry: 'Retry', saved: 'Saved', back: 'Back',
  patientAccount: 'This web app is for caregivers. Patients use the mobile app.',
  errNetwork: 'Cannot reach the server.', errUnauthorized: 'Wrong email or password.', errConflict: 'This already exists or a limit was reached.',
  errNotFound: 'Not found.', errForbidden: 'You are not allowed to do this.', errGeneric: 'Something went wrong. Try again.',
  language: 'العربية', confirmDelete: 'Delete this item?',
  alerts: 'Alerts', appointments: 'Appointments', noAlerts: 'No alerts.', dailyChart: 'Doses per day', acknowledge: 'Acknowledge', acknowledged: 'Acknowledged', open: 'Open',
  location: 'Location', report: 'Report', noLocation: 'The patient device has not sent a location yet.', lastSeen: 'Last seen', battery: 'Battery',
  openMap: 'Open in maps', from: 'From', to: 'To', adherence: 'Adherence', taken: 'Taken', skipped: 'Skipped', missed: 'Missed', day: 'Day', print: 'Print / save as PDF', sos: 'SOS',
  markTaken: 'Mark as taken', title: 'Title', place: 'Place', dateTime: 'Date and time', addAppointment: 'Add appointment', noAppointments: 'No upcoming appointments.',
};
export type Messages = typeof en;
const ar: Messages = {
  appName: 'ونس', signIn: 'تسجيل الدخول', signOut: 'تسجيل الخروج', register: 'إنشاء حساب', email: 'البريد الإلكتروني', password: 'كلمة المرور',
  fullName: 'الاسم بالكامل', phone: 'الهاتف', noAccount: 'ليس لديك حساب؟', haveAccount: 'لديك حساب؟',
  patients: 'المرضى', addPatient: 'إضافة مريض', dob: 'تاريخ الميلاد', save: 'حفظ', cancel: 'إلغاء', delete: 'حذف',
  profile: 'الملف الطبي', contacts: 'جهات اتصال الطوارئ', medicines: 'الأدوية', today: 'اليوم',
  linked: 'تم ربط الجهاز', notLinked: 'في انتظار جهاز المريض', inviteCode: 'كود الدعوة',
  generateCode: 'إنشاء كود', codeExpires: 'صالح حتى', gender: 'النوع', bloodType: 'فصيلة الدم', diagnosis: 'التشخيص',
  allergies: 'الحساسية', doctorName: 'الطبيب', doctorPhone: 'هاتف الطبيب', notes: 'ملاحظات', name: 'الاسم', relationship: 'صلة القرابة',
  addContact: 'إضافة جهة اتصال', contactLimit: 'الحد الأقصى 5 جهات اتصال للمريض.', medicine: 'الدواء', dosage: 'الجرعة',
  instructions: 'التعليمات', times: 'المواعيد', addTime: 'إضافة موعد', addMedicine: 'إضافة دواء', date: 'التاريخ',
  noPatients: 'لا يوجد مرضى بعد. أضف أول مريض.', noMedicines: 'لا توجد أدوية بعد.', noDoses: 'لا توجد جرعات في هذا اليوم.',
  status: 'الحالة', time: 'الوقت', PENDING: 'في الانتظار', TAKEN: 'تم أخذها', SKIPPED: 'تم تخطيها', MISSED: 'فائتة',
  everyDay: 'كل يوم', loading: 'جارٍ التحميل...', retry: 'إعادة المحاولة', saved: 'تم الحفظ', back: 'رجوع',
  patientAccount: 'هذا الموقع لمقدمي الرعاية. المرضى يستخدمون تطبيق الموبايل.',
  errNetwork: 'تعذر الاتصال بالخادم.', errUnauthorized: 'البريد أو كلمة المرور غير صحيحة.', errConflict: 'العنصر موجود أو تم الوصول للحد الأقصى.',
  errNotFound: 'غير موجود.', errForbidden: 'غير مسموح لك بهذا الإجراء.', errGeneric: 'حدث خطأ. حاول مرة أخرى.',
  language: 'English', confirmDelete: 'حذف هذا العنصر؟',
  alerts: 'التنبيهات', appointments: 'المواعيد', noAlerts: 'لا توجد تنبيهات.', dailyChart: 'الجرعات في كل يوم', acknowledge: 'تأكيد الاستلام', acknowledged: 'تم الاستلام', open: 'مفتوح',
  location: 'الموقع', report: 'التقرير', noLocation: 'لم يرسل جهاز المريض موقعاً بعد.', lastSeen: 'آخر ظهور', battery: 'البطارية',
  openMap: 'فتح في الخرائط', from: 'من', to: 'إلى', adherence: 'الالتزام', taken: 'تم أخذها', skipped: 'تم تخطيها', missed: 'فائتة', day: 'اليوم', print: 'طباعة / حفظ PDF', sos: 'طوارئ',
  markTaken: 'تسجيل كمأخوذة', title: 'العنوان', place: 'المكان', dateTime: 'التاريخ والوقت', addAppointment: 'إضافة موعد', noAppointments: 'لا توجد مواعيد قادمة.',
};

type Lang = 'en' | 'ar';
interface I18n { t: Messages; lang: Lang; toggle: () => void }
const Ctx = createContext<I18n | null>(null);

export function I18nProvider({ children }: { children: ReactNode }) {
  const [lang, setLang] = useState<Lang>(() => (localStorage.getItem('wens.lang') as Lang) || 'en');
  useEffect(() => {
    document.documentElement.lang = lang;
    document.documentElement.dir = lang === 'ar' ? 'rtl' : 'ltr';
    localStorage.setItem('wens.lang', lang);
  }, [lang]);
  const value = useMemo<I18n>(() => ({
    t: lang === 'ar' ? ar : en, lang, toggle: () => setLang(l => (l === 'en' ? 'ar' : 'en')),
  }), [lang]);
  return <Ctx.Provider value={value}>{children}</Ctx.Provider>;
}

export function useI18n() {
  const v = useContext(Ctx);
  if (!v) throw new Error('I18nProvider missing');
  return v;
}

export function errorText(t: Messages, e: unknown): string {
  const s = (e as { status?: number }).status;
  if (s === 0) return t.errNetwork;
  if (s === 401) return t.errUnauthorized;
  if (s === 403) return t.errForbidden;
  if (s === 404) return t.errNotFound;
  if (s === 409) return t.errConflict;
  const m = (e as { message?: string }).message;
  return s === 400 && m ? m : t.errGeneric;
}

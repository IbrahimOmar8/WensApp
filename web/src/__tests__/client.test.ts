import { ApiError, get, post, tokenStore } from '../api/client';
import { mockFetch } from './helpers';

beforeEach(() => localStorage.clear());

test('sends the bearer token when logged in', async () => {
  tokenStore.set('abc');
  const calls = mockFetch({ 'GET /api/patients': { body: [] } });
  await get('/patients');
  expect(calls[0].headers.Authorization).toBe('Bearer abc');
});

test('maps error responses to ApiError with message and fields', async () => {
  mockFetch({ 'POST /api/auth/register': { status: 400, body: { message: 'Validation failed', fields: { email: 'must be valid' } } } });
  const err = (await post('/auth/register', {}).catch((e: ApiError) => e)) as ApiError;
  expect(err).toBeInstanceOf(ApiError);
  expect(err.status).toBe(400);
  expect(err.fields).toEqual({ email: 'must be valid' });
});

test('network failure becomes status 0', async () => {
  globalThis.fetch = vi.fn(async () => { throw new TypeError('offline'); }) as unknown as typeof fetch;
  const err = (await get('/patients').catch((e: ApiError) => e)) as ApiError;
  expect(err.status).toBe(0);
});

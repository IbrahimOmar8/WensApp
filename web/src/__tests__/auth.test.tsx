import { screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { Route, Routes } from 'react-router-dom';
import { LoginPage } from '../pages/AuthPages';
import { renderApp, mockFetch } from './helpers';
import { tokenStore } from '../api/client';

beforeEach(() => localStorage.clear());

const ui = <Routes><Route path="/login" element={<LoginPage />} /><Route path="/" element={<div>home</div>} /></Routes>;

async function fill() {
  await userEvent.type(screen.getByLabelText('Email'), 'a@b.com');
  await userEvent.type(screen.getByLabelText('Password'), 'password1');
  await userEvent.click(screen.getByRole('button', { name: 'Sign in' }));
}

test('a caregiver signs in and the token is stored', async () => {
  mockFetch({ 'POST /api/auth/login': { body: { token: 't1', user: { id: 1, fullName: 'Sara', email: 'a@b.com', role: 'CAREGIVER' } } } });
  renderApp(ui, '/login');
  await fill();
  await waitFor(() => expect(screen.getByText('home')).toBeInTheDocument());
  expect(tokenStore.get()).toBe('t1');
});

test('a patient account is refused on the web app', async () => {
  mockFetch({ 'POST /api/auth/login': { body: { token: 't2', user: { id: 2, fullName: 'Ali', email: 'a@b.com', role: 'PATIENT' } } } });
  renderApp(ui, '/login');
  await fill();
  expect(await screen.findByText(/for caregivers/)).toBeInTheDocument();
  expect(tokenStore.get()).toBeNull();
});

test('wrong password shows a message', async () => {
  mockFetch({ 'POST /api/auth/login': { status: 401, body: { message: 'Bad credentials' } } });
  renderApp(ui, '/login');
  await fill();
  expect(await screen.findByText('Wrong email or password.')).toBeInTheDocument();
});

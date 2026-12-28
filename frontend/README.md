# ClinicMS Frontend

The ClinicMS frontend is a role-based clinic operations application for the Wardline interface. It is built with Next.js 16 App Router, React 19, Auth.js/NextAuth, TanStack Query, Axios, Zustand, and Tailwind CSS.

The application connects to the ClinicMS NestJS API for authentication, clinic setup, scheduling, patient records, billing, reports, and dashboard data.

## Technology stack

- Next.js 16 App Router
- React 19 and TypeScript
- Auth.js/NextAuth credentials provider
- TanStack React Query
- TanStack React Table
- Axios
- Zustand
- Tailwind CSS 4
- Radix UI and shadcn-style components
- Lucide React icons
- Sonner toast notifications
- date-fns and React Day Picker
- OpenNext for Cloudflare deployment

## Project structure

```text
frontend/
├── app/
│   ├── (auth)/              # Login and password/register screens
│   ├── (onBoarding)/        # First-clinic setup
│   ├── (dashboard)/         # Protected operational pages
│   ├── api/                 # Auth route handlers
│   ├── status/              # Application status page
│   ├── layout.tsx
│   ├── page.tsx
│   └── providers.tsx
├── api/
│   ├── hooks/               # TanStack Query hooks
│   ├── services/            # Backend API operations
│   ├── schemas/             # Form/schema definitions
│   └── httpClient.ts
├── components/
│   ├── auth/                # Protected routes and permission gates
│   ├── dashboard/
│   ├── appointments/
│   ├── patients/
│   ├── doctors/
│   ├── receptionists/
│   ├── bills/
│   ├── reports/
│   └── ui/
├── stores/
│   ├── accessTokenStore.ts
│   └── clinicStore.ts
├── auth.ts
├── lib/
└── public/
```

## Setup

### Requirements

- Node.js compatible with Next.js 16
- npm
- A running ClinicMS backend

### Install

From the frontend directory:

```bash
npm install
```

### Environment variables

Configure:

```env
NEXT_PUBLIC_API_URL=http://localhost:3010
AUTH_API_URL=http://localhost:3010
AUTH_SECRET=<a-long-random-secret>
```

| Variable | Purpose |
|---|---|
| `NEXT_PUBLIC_API_URL` | Browser and Axios base URL for the NestJS API |
| `AUTH_API_URL` | Server-side base URL used by Auth.js |
| `AUTH_SECRET` | Secret used to encrypt Auth.js/JWT session state |

The frontend is currently configured to run on port `3005`.

### Run locally

```bash
npm run dev
```

Open `http://localhost:3005`.

The default development setup assumes the backend is available at `http://localhost:3010`. Update `NEXT_PUBLIC_API_URL` and `AUTH_API_URL` if the backend uses another host or port.

## Available scripts

| Script | Purpose |
|---|---|
| `npm run dev` | Start the Next.js development server on port 3005 |
| `npm run build` | Build with OpenNext for Cloudflare |
| `npm run start` | Start the standard Next.js server |
| `npm run lint` | Run ESLint |
| `npm run preview` | Preview the OpenNext Cloudflare build |
| `npm run deploy` | Build and deploy with Wrangler |

## Application navigation

The main dashboard provides role-aware navigation for:

- Dashboard
- Doctor schedules
- Visit types
- Appointments
- Patients
- Doctors
- Receptionists
- Doctor, patient, and appointment reports
- Bills
- Clinic settings

Navigation items are filtered by backend permissions. This prevents users from seeing actions or pages they are not allowed to use, while the backend remains the final authorization authority.

## Authentication and session lifecycle

### Login and registration

The credentials provider sends register or sign-in requests to the backend:

- `POST /auth/register`
- `POST /auth/signin`

A successful response provides a short-lived access token and sets a refresh-token cookie. Auth.js stores the access and refresh tokens in a JWT session.

### Access token storage

The application keeps the current access token in a Zustand store and treats it as valid for 15 minutes. Axios automatically adds it to API requests:

```http
Authorization: Bearer <accessToken>
```

The token is refreshed approximately every 13 minutes or when a protected session refresh occurs.

### Refresh and sign-out

The refresh flow calls:

- `POST /auth/refresh`

When a refresh fails or a session becomes invalid, the frontend clears the local token and signs out.

Sign-out calls:

- `POST /auth/logout`

and redirects the browser to `/login`.

### Protected routes

The dashboard layout uses `ProtectedRoute`, which redirects unauthenticated or invalid sessions to `/login`.

After authentication, the session refresh component:

1. Adds the access token to the local Zustand store.
2. Refreshes the Auth.js session.
3. Loads the current clinic and permissions.
4. Redirects users without a clinic to `/onboarding`.

## Clinic onboarding

Users with no clinic membership are sent through the three-step onboarding workflow:

1. Clinic name
2. Contact details and address
3. Optional clinic logo

The logo is uploaded by multipart form data through `POST /clinics`. Supported formats are PNG, JPG, and WebP, with a 2 MB maximum per the backend contract.

After creation, the frontend refreshes the clinic store and Auth.js session before opening the dashboard.

## Roles and permissions

The frontend receives the authenticated role and permission list from `/clinics/me` or the backend user session.

### Clinic owner

Typically has access to clinic configuration, doctors, receptionists, schedules, visit types, patients, appointments, medical records, prescriptions, billing, and reports.

### Doctor

Typically works with:

- Assigned schedules
- Patient and appointment information
- Today's and in-progress queues
- Medical record creation and editing
- Prescription creation and editing
- Appointment completion

Doctor dashboard data is restricted to the signed-in doctor's clinic and appointments.

### Receptionist

Typically works with:

- Patient registration and updates
- Appointments and rescheduling
- Doctor schedules and visit types
- Waiting and in-progress patient queues
- Bill creation and payment recording

`PermissionGate` hides UI actions based on permission names. Route layouts also render an access-denied page when required permissions are absent.

## Dashboard experience

The dashboard is role-aware and combines:

- Today's appointment summary
- Current waiting queue
- In-progress patient cards
- Unpaid bills
- Role-specific quick actions
- Activity and clinic information
- Top navigation and responsive sidebar

Doctors see clinical queue controls, including medical record and prescription actions. Receptionists see unpaid-bill controls and patient-flow actions. Clinic owners see administrative dashboard actions.

## Main feature areas

### Appointments

The appointments page supports:

- Paginated appointment lists
- Creating appointments
- Editing appointment details
- Cancelling appointments with a reason
- Completing appointments
- Deleting appointments
- Opening creation mode from `?action=create`

Frontend validation requires doctor, patient, visit type, date, start/end time, status, reason, and notes. The backend remains responsible for schedule availability and conflict prevention.

### Doctor schedules

The schedule page supports role-aware doctor schedule selection and schedule management. It validates weekday, time range, slot duration, and effective dates before submission. Existing appointments prevent schedule edits or deletion.

### Visit types

Visit types define reusable appointment categories and can include:

- Name
- Default duration
- Price
- Color
- Follow-up status
- Active status

Permissions control create, update, and delete actions.

### Patients

Patient workflows include:

- Paginated patient search and lists
- Registration
- Patient profile details
- Related appointments
- Medical records
- Prescriptions
- Editing and deletion/archive operations

The patient profile conditionally renders clinical sections according to permissions.

### Doctors

Doctor management supports:

- Listing and filtering doctors
- Viewing doctor details
- Creating or updating doctor profiles
- Deleting doctors
- Viewing availability and schedules

### Receptionists

Receptionist management supports creation, editing, listing, and deletion for clinic staff with the receptionist role.

### Medical records and prescriptions

Doctors can create and manage draft records and prescriptions. UI actions are permission-gated and record/prescription lists are invalidated after mutations so the data refreshes.

### Billing

The bills area supports:

- Bill lists with patient and status context
- Bill creation
- Editing
- Deletion
- Recording a payment
- Viewing unpaid balance state

Frontend controls only expose payment actions when the user has `create:payments`.

### Reports

Permission-gated reports cover:

- Doctor reports
- Patient reports
- Today's appointments

The reports route requires at least one report permission and shows an access-denied page otherwise.

## API and data layer

API operations are grouped under `api/services`. Each service uses the shared Axios `httpClient`.

TanStack Query hooks:

- Cache backend responses
- Use a 30-second default stale interval
- Disable automatic refetch on window focus
- Keep loading, error, and mutation state
- Invalidate related queries after create/update/delete operations

Zustand stores manage:

- `accessTokenStore`: current access token and expiration
- `clinicStore`: current clinic, clinic user, loading, and error state

## Validation and feedback

- Form pages validate required fields and use inline or toast errors where appropriate.
- Sonner displays successful mutations and actionable API errors.
- Loading states show skeletons or inline progress indicators.
- React Query hooks expose backend errors to the UI.
- Backend availability is checked by `BackendAvailability`; it displays a recovery screen when the API or database is unavailable.

## Responsive behavior

The dashboard uses a collapsible sidebar and responsive layout. Mobile users open the sidebar through the top-bar menu button. Large dashboard sections switch to multi-column layouts at XL breakpoints.

## Deployment

The project uses OpenNext for Cloudflare:

```bash
npm run preview
npm run deploy
```

Deployment configuration is defined in `wrangler.jsonc`. Production environment variables must include:

- `NEXT_PUBLIC_API_URL`
- `AUTH_API_URL`
- `AUTH_SECRET`

The public API URL is embedded into browser bundles, so only public backend addresses should be assigned to `NEXT_PUBLIC_API_URL`. Secrets such as `AUTH_SECRET` must remain server-only.

Before deployment:

```bash
npm run lint
npm run build
```

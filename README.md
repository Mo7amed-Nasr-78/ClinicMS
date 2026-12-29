# Clinic Management System (ClinicMS)

ClinicMS is a full-stack clinic operations platform for managing patients, appointments, doctors, reception staff, medical records, prescriptions, billing, visit types, schedules, and reports.

## Features

- Clinic onboarding and clinic profile management
- Authentication and role-based authorization
- Reception, doctor, admin, and patient-oriented workflows
- Patient registration and searchable patient profiles
- Appointment scheduling, status updates, and appointment reports
- Doctor records and doctor schedule management
- Time-off and clinic visit-type configuration
- Medical records and prescription management
- Billing, invoice status, payments, and billing reports
- Receptionist management
- Dashboard statistics and activity views
- Report filtering for patients, doctors, and appointments
- NextAuth integration for frontend sessions

## Technology Stack

### Frontend

- Next.js 16
- React 19
- TypeScript
- Tailwind CSS 4
- TanStack Query and Table
- NextAuth
- Zustand
- Radix UI
- OpenNext for Cloudflare deployment
- Wrangler configuration

### Backend

- NestJS 11
- TypeScript
- Prisma 7
- PostgreSQL
- JWT access and refresh tokens
- bcrypt password hashing
- AWS S3-compatible storage integration
- HTTP validation and CORS support

## Project Structure

```text
ClinicMS/
├── backend/
│   ├── prisma/
│   └── src/
│       ├── modules/
│       ├── authorization/
│       └── guards/
└── frontend/
    ├── app/
    ├── api/
    ├── components/
    ├── stores/
    └── public/
```

## Prerequisites

- Node.js 22.18 or later
- npm
- PostgreSQL 15 or later
- Optional: S3-compatible object storage for clinic logos
- Optional: Cloudflare account for frontend deployment

## Backend Setup

```bash
cd backend
npm install
cp .env.example .env
```

Configure `backend/.env`:

```dotenv
DATABASE_URL="postgresql://USER:PASSWORD@localhost:5432/clinicms"
JWT_ACCESS_SECRET="replace-with-a-long-random-access-secret"
JWT_REFRESH_SECRET="replace-with-a-long-random-refresh-secret"
PORT=3000
NODE_ENV="development"

# Optional S3-compatible storage
SUPABASE_S3_ENDPOINT=""
SUPABASE_S3_REGION=""
SUPABASE_S3_ACCESS_KEY_ID=""
SUPABASE_S3_SECRET_ACCESS_KEY=""
SUPABASE_BUCKET=""
```

Generate the Prisma client, apply migrations, and start the API:

```bash
npm run prisma:generate
npm run migrate
npm run dev
```

The backend runs at `http://localhost:3000` by default.

Health endpoint: `http://localhost:3000/health`

## Frontend Setup

```bash
cd frontend
npm install
```

Create `frontend/.env.local`:

```dotenv
NEXT_PUBLIC_API_URL="http://localhost:3000"
AUTH_API_URL="http://localhost:3000"
AUTH_SECRET="replace-with-a-long-random-nextauth-secret"
```

Start the frontend:

```bash
npm run dev
```

The Next.js application runs at `http://localhost:3005` because this project defines the custom port in `package.json`.

## Database Commands

Run these commands from `backend/`:

```bash
npm run prisma:generate
npm run migrate
npm run migrate:deploy
npm run migration:status
```

For a production migration:

```bash
npm run deploy:migrations
```

## Available Scripts

### Backend

| Command | Purpose |
| --- | --- |
| `npm run dev` | Generate Prisma and watch the backend |
| `npm run build` | Generate Prisma and build the backend |
| `npm start` | Run the compiled server |
| `npm run test:authorization` | Run authorization tests |
| `npm run migrate` | Create and apply a development migration |
| `npm run migrate:deploy` | Apply migrations |
| `npm run migration:status` | Check migration status |

### Frontend

| Command | Purpose |
| --- | --- |
| `npm run dev` | Start Next.js on port 3005 |
| `npm run lint` | Run ESLint |
| `npm run build` | Build the OpenNext application |
| `npm run preview` | Preview the Cloudflare build |
| `npm run deploy` | Build and deploy with Wrangler |

## Main Application Areas

- `/` - landing page
- `/auth/login` - staff authentication
- `/onboarding` - clinic setup
- `/dashboard` - operational overview
- `/dashboard/patients` - patient management
- `/dashboard/appointments` - appointments
- `/dashboard/doctor-schedules` - provider scheduling
- `/dashboard/doctors` - doctor records
- `/dashboard/receptionists` - staff records
- `/dashboard/bills` - billing and payments
- `/dashboard/visit-types` - visit configuration
- `/dashboard/reports` - patient, doctor, and appointment reports

## Data Model Highlights

The Prisma schema includes clinics, users, doctors, receptionists, patients, schedules, visit types, appointments, medical records, prescriptions, lab orders, bills, payments, uploaded files, notifications, and audit logs.

The schema uses PostgreSQL relation mode and UUID-based IDs.

## Deployment

The frontend includes `wrangler.jsonc` and OpenNext scripts for Cloudflare deployment. Use `npm run deploy` from `frontend/` after configuring the required Cloudflare and application environment variables.
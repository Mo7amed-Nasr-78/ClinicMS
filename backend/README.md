# ClinicMS Backend

ClinicMS backend is a multi-clinic REST API built with NestJS, Prisma ORM 7, and PostgreSQL. It manages clinic membership, users, doctors, schedules, patients, appointments, clinical records, prescriptions, lab work, billing, notifications, files, reports, and audit history.

The API is used by the ClinicMS frontend and exposes JSON responses under the server origin. The default local URL is `http://localhost:3000`.

## Technology stack

- Node.js 22.18+ or 24.11+
- NestJS 11
- Prisma ORM 7 with PostgreSQL
- JWT access and refresh tokens
- bcrypt/bcryptjs password hashing
- Temporal polyfill for timezone and date handling
- AWS SDK S3 client for Supabase-compatible logo storage
- TypeScript and tsx/tsdown

## Project structure

```text
backend/
├── prisma/
│   ├── schema.prisma          # Database models and enums
│   ├── migrations/            # Checked-in migration history
│   ├── prisma.config.ts       # Prisma configuration
│   └── db.ts                  # Prisma client lifecycle
└── src/
    ├── authorization/         # Roles and permission definitions
    ├── guards/                # Bearer access-token guard
    ├── modules/               # Feature controllers, services, DTOs, and actions
    ├── app.module.ts
    └── main.ts
```

Feature modules include authentication, users, clinics, doctors, receptionists, doctor schedules, patients, appointments, medical records, prescriptions, bills, visit types, and reports.

## Setup

### 1. Requirements

- Node.js as specified in `package.json`
- PostgreSQL 15 or newer
- npm
- A Supabase project and S3-compatible bucket only when clinic logo uploads are required

### 2. Install dependencies

From the backend directory:

```bash
npm install
```

### 3. Configure the environment

Copy the example file:

```bash
copy .env.example .env
```

Configure the following variables:

| Variable | Required | Purpose |
|---|---:|---|
| `DATABASE_URL` | Yes | PostgreSQL connection string |
| `JWT_ACCESS_SECRET` | Production | Secret for 15-minute access JWTs |
| `JWT_REFRESH_SECRET` | Production | Secret for 7-day refresh JWTs |
| `PORT` | No | API port; defaults to `3000` |
| `NODE_ENV` | No | Set to `production` for secure refresh cookies |
| `SUPABASE_S3_ENDPOINT` | For logos | Supabase S3-compatible endpoint |
| `SUPABASE_S3_REGION` | For logos | Supabase storage region |
| `SUPABASE_S3_ACCESS_KEY_ID` | For logos | Supabase S3 access key |
| `SUPABASE_S3_SECRET_ACCESS_KEY` | For logos | Supabase S3 secret key |
| `SUPABASE_BUCKET` | For logos | Public bucket containing clinic logos |

Example PostgreSQL URL:

```env
DATABASE_URL="postgresql://clinic_user:password@localhost:5432/clinicms"
JWT_ACCESS_SECRET="replace-with-a-long-random-value"
JWT_REFRESH_SECRET="replace-with-a-different-long-random-value"
PORT=3000
NODE_ENV=development
```

Development fallback JWT secrets exist in the code, but they must not be used in production.

### 4. Prepare Prisma

For a new database:

```bash
npm run migrate:deploy
npm run prisma:generate
```

For local schema development:

```bash
npm run migrate
npm run prisma:generate
```

Useful migration commands:

```bash
npm run migration:status
npm run migrate:deploy
```

The generated Prisma client is written to `src/prisma/generated/client`.

### 5. Run the API

```bash
npm run dev
```

Use `npm run build` for a production build and `npm start` to run `dist/server.mjs`.

## Health and root endpoints

| Method | Endpoint | Access | Description |
|---|---|---|---|
| `GET` | `/` | Public | Basic API response |
| `GET` | `/health` | Public | Runs `SELECT 1` and confirms database connectivity |

## Authentication

Authentication endpoints return a short-lived access token. The refresh token is stored as an HTTP-only cookie at `/auth/refresh`.

| Method | Endpoint | Access | Description |
|---|---|---|---|
| `POST` | `/auth/register` | Public | Register a user |
| `POST` | `/auth/signin` | Public | Sign in and receive an access token |
| `POST` | `/auth/refresh` | Refresh cookie | Issue a new access token |
| `POST` | `/auth/logout` | Public | Clear the refresh cookie |

Protected endpoints require:

```http
Authorization: Bearer <accessToken>
```

Access JWTs expire after 15 minutes. Refresh JWTs expire after 7 days. The refresh cookie is HTTP-only, `Secure` in production, and uses `SameSite=Lax`.

## Roles and permissions

The API currently defines three active roles:

- `admin` - clinic owner with full clinic-management access
- `doctor` - clinical access restricted to the doctor's own schedule, appointments, patients, records, and prescriptions
- `receptionist` - operational access for patients, appointments, doctors, schedules, visit types, billing, and payments

The permission guard checks route permissions after the bearer access-token guard. Clinic records are also filtered in services so a request cannot normally access resources from another clinic.

## API areas

### Users

| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/users/me` | Current authenticated user |
| `GET` | `/users/:id` | A user by ID |
| `GET` | `/users` | User list |

### Clinics

| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/clinics` | Clinic owned or available through the current membership |
| `GET` | `/clinics/me` | Current clinic and permissions |
| `GET` | `/clinics/stats` | Doctor dashboard statistics |
| `GET` | `/clinics/:clinicId/doctors` | Clinic doctors with filters and pagination |
| `GET` | `/clinics/:clinicId/patients` | Clinic patients with pagination |
| `POST` | `/clinics` | Create a clinic, optionally with a PNG, JPG, or WebP logo up to 2 MB |
| `PATCH` | `/clinics/:clinicId` | Update clinic settings |
| `DELETE` | `/clinics/me` | Delete the current owner's clinic |

### Doctors and receptionists

| Method | Endpoint | Purpose |
|---|---|---|
| `GET / POST` | `/doctors` | List or create doctors |
| `GET / PATCH / DELETE` | `/doctors/:id` | Read, update, or delete a doctor |
| `GET` | `/doctors/:id/availability` | Available slots for a date |
| `GET` | `/doctors/:id/schedules` | Doctor schedules |
| `GET / POST` | `/receptionists` | List or create receptionists |
| `GET / PATCH / DELETE` | `/receptionists/:receptionistId` | Receptionist operations |

### Schedules and visit types

| Method | Endpoint | Purpose |
|---|---|---|
| `GET / POST` | `/doctor-schedules` | List or create schedules |
| `GET / PATCH / DELETE` | `/doctor-schedules/:id` | Read, update, or delete a schedule |
| `GET / POST` | `/visit-types` | List or create visit types |
| `GET / PATCH / DELETE` | `/visit-types/:visitTypeId` | Read, update, or delete a visit type |

### Patients

| Method | Endpoint | Purpose |
|---|---|---|
| `GET / POST` | `/patients` | List or create patients |
| `GET / PATCH / DELETE` | `/patients/:patientId` | Read, update, or archive/delete a patient |
| `GET` | `/patients/:patientId/medical-records` | Patient medical records |
| `GET` | `/patients/:patientId/prescriptions` | Patient prescriptions |

List endpoints support pagination through `page` and `limit` where documented by the controller. Status and clinic filters are supplied through query parameters.

### Appointments

| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/appointments` | List appointments; supports date, status, patient, page, and limit filters |
| `GET` | `/appointments/:appointmentId` | Appointment details |
| `POST` | `/appointments` | Create an appointment |
| `PATCH` | `/appointments/:appointmentId` | Update appointment details or schedule |
| `PATCH` | `/appointments/:appointmentId/complete` | Complete an appointment |
| `PATCH` | `/appointments/:appointmentId/cancel` | Cancel with a required reason |
| `DELETE` | `/appointments/:appointmentId` | Delete an appointment |

### Clinical records and prescriptions

| Method | Endpoint | Purpose |
|---|---|---|
| `GET / POST` | `/medical-records` | List or create medical records |
| `GET / PATCH / DELETE` | `/medical-records/:medicalRecordId` | Record operations |
| `GET / POST` | `/prescriptions` | List or create prescriptions |
| `GET / PATCH / DELETE` | `/prescriptions/:prescriptionId` | Prescription operations |

### Billing

| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/bills` | List bills with status and patient filters |
| `GET` | `/bills/:billId` | Bill details |
| `POST` | `/bills` | Create a bill |
| `POST` | `/bills/:billId/payments` | Record a payment |
| `PATCH` | `/bills/:billId` | Update a bill |
| `DELETE` | `/bills/:billId` | Delete a bill |

### Reports

| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/reports/doctors` | Filtered doctor report |
| `GET` | `/reports/patients` | Filtered patient report |
| `GET` | `/reports/appointments/today` | Today's appointments, optionally restricted to the signed-in doctor |

## Core business rules

### Clinic isolation

Users, doctors, receptionists, schedules, patients, appointments, records, prescriptions, bills, and other operational entities belong to a clinic. Services resolve the clinic from the authenticated user and reject references to entities outside that clinic.

### Appointment scheduling

- Appointment date and time ranges must be valid and `endTime` must be after `startTime`.
- The selected doctor must belong to the clinic.
- The patient and visit type must belong to the clinic and the visit type must be active.
- A patient cannot have more than one blocking appointment with the same doctor on the same date.
- A patient cannot overlap appointments with different doctors.
- A doctor cannot overlap existing appointments.
- The slot must fall inside an available doctor schedule and be aligned with schedule slot durations.
- Schedule locks and patient/doctor checks run inside transactions to reduce double-booking races.
- Creating an appointment automatically creates a bill using the visit-type price or doctor consultation fee.

### Schedule constraints

- Schedule end time must be later than start time.
- Slot duration must be a positive integer.
- Effective end date cannot precede effective start date.
- Overlapping schedules for the same weekday and doctor are rejected.
- A schedule with registered appointments cannot be updated or deleted.

### Billing

- Invoice numbers are unique within a clinic.
- Bills can refer to a patient and optionally an appointment.
- A bill's patient must match the appointment's patient.
- Only unpaid bills may receive a payment through the payment endpoint.

### Patient lifecycle

Patient status, archive metadata, and last-visit timestamps are represented in the database. Archived patients retain their clinical and billing relationships for reporting and audit purposes.

### Medical workflow

Medical records support draft/signed lifecycle fields. Prescriptions support pending, approved, and denied states. Lab orders move through ordered/resulted/cancelled states, and lab results can include abnormal and review metadata.

### Data integrity

Prisma uses UUIDv7 primary keys, timestamp types, relation indexes, clinic-scoped indexes, and a composite unique constraint on `(clinicId, invoiceNumber)`. Most delete operations are protected or filtered by clinic ownership according to the Prisma relations and service logic.

## Request validation

Global validation is enabled in `src/main.ts`:

- Unknown request properties are stripped.
- Unknown properties are rejected.
- Payload values are transformed into DTO classes.
- UUID route parameters are validated for appointment and patient operations.

NestJS exceptions are serialized by the framework and are typically returned as `400`, `401`, `404`, or `409` responses depending on the failure.

## Data model

`prisma/schema.prisma` contains the following core models:

| Model group | Models |
|---|---|
| Organization | `Clinic`, `User`, `Doctor`, `Receptionist` |
| Patients | `Patient` |
| Scheduling | `DoctorSchedule`, `DoctorTimeOff`, `VisitType`, `Appointment` |
| Clinical care | `MedicalRecord`, `Prescription`, `LabOrder`, `LabResult` |
| Financial | `Bill`, `Payment` |
| Platform | `Notification`, `File`, `AuditLog` |

Principal enums include role, status, gender, patient status, appointment status/source, bill status/payment method, record status, prescription status, lab order status, and file related type.

## Clinic logo storage

Logo uploads are sent to a public Supabase Storage bucket through an S3-compatible API.

Before enabling uploads:

1. Create the configured bucket in Supabase.
2. Make it public if its object URLs must be readable by the frontend.
3. Configure all `SUPABASE_*` variables.
4. Upload only PNG, JPG, or WebP files up to 2 MB.

## Database migration workflow

For development, create and apply migrations with:

```bash
npm run migrate
```

For a deployment, apply checked-in migrations with:

```bash
npm run migrate:deploy
```

For an existing database, baseline and compatibility migrations may need to be marked and deployed according to the migration instructions in the migration history.

## Build and deployment

```bash
npm run build
npm run deploy:migrations
npm start
```

`npm run deploy` is an alias for building the server. Run database migrations separately before or during deployment, based on the target environment. The process expects:

- `DATABASE_URL` to be reachable by the deployment environment
- production JWT secrets to be configured
- at least one production host process listening on `PORT`
- CORS to permit the frontend origin; this API enables credentialed CORS with `origin: true`

## Test command

The repository includes an authorization test suite:

```bash
npm run test:authorization
```

ALTER TABLE "public"."Appointment"
    ADD COLUMN "doctorScheduleId" CHAR(36);

CREATE INDEX "Appointment_doctorScheduleId_idx"
    ON "public"."Appointment"("doctorScheduleId");

ALTER TABLE "public"."Appointment"
    ADD CONSTRAINT "Appointment_doctorScheduleId_fkey"
    FOREIGN KEY ("doctorScheduleId")
    REFERENCES "public"."DoctorSchedule"("id")
    ON DELETE RESTRICT
    ON UPDATE CASCADE;

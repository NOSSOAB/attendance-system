CREATE TABLE "LeaveRequest" (
  "id" SERIAL PRIMARY KEY,
  "studentId" INTEGER NOT NULL REFERENCES "Student"("id") ON UPDATE CASCADE,
  "scheduleId" INTEGER NOT NULL REFERENCES "Schedule"("id") ON UPDATE CASCADE,
  "date" TEXT NOT NULL,
  "kind" TEXT NOT NULL CHECK ("kind" IN ('late','leave')),
  "arrival" TEXT,
  "reason" TEXT NOT NULL,
  "status" TEXT NOT NULL DEFAULT 'pending' CHECK ("status" IN ('pending','approved','rejected')),
  "decidedBy" TEXT,
  "decidedAt" TIMESTAMP(3),
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE UNIQUE INDEX "LeaveRequest_studentId_scheduleId_date_key" ON "LeaveRequest"("studentId","scheduleId","date");
CREATE INDEX "LeaveRequest_scheduleId_createdAt_idx" ON "LeaveRequest"("scheduleId","createdAt");

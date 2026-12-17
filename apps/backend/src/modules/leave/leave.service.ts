import { BadRequestException, ConflictException, NotFoundException } from '@nestjs/common';
import { Prisma, PrismaClient } from '@prisma/client';
import { parseSchoolDate, schoolDateKey } from '../schedules/business-time';
import { isScheduleOccurrenceOnDate } from '../schedules/schedule-recurrence';
import type { LeaveRequestDto } from './leave.dto';

// The caller supplies the same tenant and schedule scope used by attendance.
export class LeaveService {
  constructor(private readonly db: PrismaClient) {}

  async list(where: Prisma.LeaveRequestWhereInput) {
    const requests = await this.db.leaveRequest.findMany({
      where,
      include: {
        student: { select: { fullName: true, mssv: true } },
        schedule: { include: { course: true, studentClass: true, offering: true } },
      },
      orderBy: { createdAt: 'desc' },
    });
    return { items: requests.map((r) => ({
      id: r.id, date: r.date, reason: r.reason, kind: r.kind, arrival: r.arrival,
      status: r.status,
      label: r.status === 'approved' ? 'Đã duyệt' : r.status === 'rejected' ? 'Từ chối' : 'Chờ duyệt',
      studentName: r.student.fullName, mssv: r.student.mssv,
      classCode: r.schedule.offering?.code ?? r.schedule.course.code + '-' + r.schedule.studentClass.code,
      courseCode: r.schedule.course.code, courseName: r.schedule.course.name,
    })) };
  }

  async submit(studentId: number, scope: Prisma.ScheduleWhereInput, input: LeaveRequestDto) {
    const date = parseSchoolDate(input.date);
    if (!Number.isFinite(date.getTime()) || schoolDateKey(date) !== input.date ||
        input.date < schoolDateKey(new Date()) || (input.kind === 'late' && !input.arrival)) {
      throw new BadRequestException('Ngày học hoặc giờ tới muộn không hợp lệ');
    }
    const course = await this.db.schedule.findFirst({
      where: { AND: [scope, { id: input.scheduleId }] }, include: { offering: true },
    });
    if (!course || !isScheduleOccurrenceOnDate(course, date)) {
      throw new BadRequestException('Buổi học không thuộc lịch của sinh viên');
    }
    try {
      return await this.db.leaveRequest.create({
        data: { studentId, scheduleId: course.id, date: input.date, kind: input.kind,
          reason: input.reason.trim(), arrival: input.kind === 'late' ? input.arrival : null },
        select: { id: true, status: true },
      });
    } catch (e) {
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002') {
        throw new ConflictException('Bạn đã gửi đơn cho buổi học này');
      }
      throw e;
    }
  }

  async decide(id: number, scope: Prisma.ScheduleWhereInput, lecturerCode: string, approve: boolean) {
    return this.db.$transaction(async (tx) => {
      const where = { id, schedule: scope };
      const item = await tx.leaveRequest.findFirst({ where, include: { schedule: { include: { course: true } } } });
      if (!item) throw new NotFoundException('Không tìm thấy đơn');
      const status = approve ? 'approved' : 'rejected';
      const result = await tx.leaveRequest.updateMany({
        where: { ...where, status: 'pending' }, data: { status, decidedBy: lecturerCode, decidedAt: new Date() },
      });
      if (result.count !== 1) throw new ConflictException('Đơn đã được xử lý');
      await tx.studentNotification.create({ data: {
        studentId: item.studentId, type: 'leave_decision',
        title: approve ? 'Đơn đã được duyệt' : 'Đơn bị từ chối',
        body: item.schedule.course.name + ' • ' + item.date,
      } });
      return { id, status };
    });
  }
}

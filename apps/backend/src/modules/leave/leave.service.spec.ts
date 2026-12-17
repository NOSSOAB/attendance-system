import { BadRequestException, ConflictException, NotFoundException } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';
import { LeaveService } from './leave.service';

describe('LeaveService', () => {
  const scope = { id: 15 };

  function fixture() {
    const tx = {
      leaveRequest: {
        findFirst: jest.fn().mockResolvedValue({
          studentId: 123,
          date: '2030-12-01',
          schedule: { course: { name: 'Test course' } },
        }),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
      },
      studentNotification: { create: jest.fn() },
    };
    const db = {
      schedule: { findFirst: jest.fn().mockResolvedValue(null) },
      $transaction: jest.fn((work) => work(tx)),
    };
    return { tx, db, service: new LeaveService(db as unknown as PrismaClient) };
  }

  it('checks the student schedule scope and refuses an unrelated meeting', async () => {
    const { service, db } = fixture();
    await expect(service.submit(123, scope, {
      scheduleId: 16, date: '2099-12-01', reason: 'Test', kind: 'leave',
    })).rejects.toThrow(BadRequestException);
    expect(db.schedule.findFirst).toHaveBeenCalledWith(expect.objectContaining({
      where: { AND: [scope, { id: 16 }] },
    }));
  });

  it('requires a valid date and an arrival time for late requests', async () => {
    const { service, db } = fixture();
    const input = { scheduleId: 15, reason: 'Test', kind: 'late' as const };
    await expect(service.submit(123, scope, {
      ...input, date: '2099-02-28',
    })).rejects.toThrow(BadRequestException);
    await expect(service.submit(123, scope, {
      ...input, date: '2099-02-30', arrival: '08:15',
    })).rejects.toThrow(BadRequestException);
    expect(db.schedule.findFirst).not.toHaveBeenCalled();
  });

  it('rejects a decision outside the lecturer scope', async () => {
    const { service, tx } = fixture();
    tx.leaveRequest.findFirst.mockResolvedValue(null);
    await expect(service.decide(7, scope, 'GV1', true)).rejects.toThrow(NotFoundException);
    expect(tx.leaveRequest.findFirst).toHaveBeenCalledWith(expect.objectContaining({
      where: { id: 7, schedule: scope },
    }));
    expect(tx.leaveRequest.updateMany).not.toHaveBeenCalled();
  });

  it('allows only one decision even when another lecturer wins the race', async () => {
    const { service, tx } = fixture();
    tx.leaveRequest.updateMany.mockResolvedValue({ count: 0 });
    await expect(service.decide(7, scope, 'GV1', false)).rejects.toThrow(ConflictException);
    expect(tx.leaveRequest.updateMany).toHaveBeenCalledWith(expect.objectContaining({
      where: { id: 7, schedule: scope, status: 'pending' },
    }));
    expect(tx.studentNotification.create).not.toHaveBeenCalled();
  });

  it('notifies the student in the same transaction as a rejection', async () => {
    const { service, db, tx } = fixture();
    await expect(service.decide(7, scope, 'GV1', false)).resolves.toEqual({ id: 7, status: 'rejected' });
    expect(db.$transaction).toHaveBeenCalledTimes(1);
    expect(tx.studentNotification.create).toHaveBeenCalledWith({
      data: expect.objectContaining({ studentId: 123, type: 'leave_decision' }),
    });
  });
});

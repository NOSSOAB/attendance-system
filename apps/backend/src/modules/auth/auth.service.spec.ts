import { UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { Test, TestingModule } from '@nestjs/testing';
import { scryptSync } from 'node:crypto';
import { PrismaTenantService } from '../../database/prisma/prisma-tenant.service';
import { PrismaService } from '../../database/prisma/prisma.service';
import { AuthService } from './auth.service';

describe('AuthService', () => {
  let service: AuthService;
  let getTenantClient: jest.Mock;
  let signToken: jest.Mock;

  beforeEach(async () => {
    getTenantClient = jest.fn();
    signToken = jest.fn().mockResolvedValue('test-access-token');
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AuthService,
        {
          provide: JwtService,
          useValue: { signAsync: signToken },
        },
        {
          provide: PrismaService,
          useValue: {
            school: {
              findUnique: jest
                .fn()
                .mockResolvedValue({ code: 'HUCE', name: 'Test school' }),
            },
          },
        },
        {
          provide: PrismaTenantService,
          useValue: {
            getClient: getTenantClient,
          },
        },
      ],
    }).compile();

    service = module.get<AuthService>(AuthService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });

  describe.each(['student', 'lecturer'] as const)('%s login', (role) => {
    const password = 'test-password';
    const salt = '00000000000000000000000000000001';
    const passwordHash = `${salt}:${scryptSync(password, salt, 64).toString('hex')}`;
    const identifier = role === 'student' ? 'QA-STUDENT' : 'QA-LECTURER';
    const login = { schoolCode: 'HUCE', role, identifier, password };
    let updateAccount: jest.Mock;

    beforeEach(() => {
      updateAccount = jest.fn().mockResolvedValue({});
      getTenantClient.mockReturnValue({
        [role]: {
          findFirst: jest.fn().mockResolvedValue({
            id: 42,
            mssv: identifier,
            lecturerCode: identifier,
            fullName: 'Test user',
            account: { passwordHash },
            studentClass: {
              name: 'Test class',
              faculty: { name: 'Test faculty' },
            },
            faculty: { name: 'Test faculty' },
          }),
        },
        [`${role}Account`]: { update: updateAccount },
      });
    });

    it('accepts an existing password hash', async () => {
      await expect(service.login(login)).resolves.toMatchObject({
        role,
        accessToken: 'test-access-token',
      });
      expect(updateAccount).toHaveBeenCalledTimes(1);
      expect(signToken).toHaveBeenCalledTimes(1);
    });

    it('rejects an incorrect password before issuing a token', async () => {
      await expect(
        service.login({ ...login, password: 'wrong-password' }),
      ).rejects.toBeInstanceOf(UnauthorizedException);
      expect(updateAccount).not.toHaveBeenCalled();
      expect(signToken).not.toHaveBeenCalled();
    });
  });
});

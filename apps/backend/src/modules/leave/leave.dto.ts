import { IsBoolean, IsIn, IsInt, IsOptional, IsString, Matches, MaxLength, Min } from 'class-validator';

export class LeaveRequestDto {
  @IsInt()
  @Min(1)
  scheduleId!: number;

  @Matches(/^\d{4}-\d{2}-\d{2}$/)
  date!: string;

  @IsIn(['leave', 'late'])
  kind!: 'leave' | 'late';

  @IsString()
  @MaxLength(500)
  @Matches(/\S/)
  reason!: string;

  @IsOptional()
  @Matches(/^([01]\d|2[0-3]):[0-5]\d$/)
  arrival?: string;
}

export class LeaveDecisionDto {
  @IsBoolean()
  approve!: boolean;
}

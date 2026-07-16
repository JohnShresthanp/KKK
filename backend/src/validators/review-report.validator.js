import { z } from 'zod';

export const REPORT_REASONS = [
  'Spam',
  'Harassment',
  'Hate Speech',
  'Offensive Language',
  'Spoiler without Warning',
  'False Information',
  'Duplicate',
  'Other',
];

export const createReportSchema = z.object({
  reason: z.string().refine(
    (val) => REPORT_REASONS.includes(val),
    { message: 'Invalid report reason' }
  ),
  description: z.string().max(500, 'Description must be under 500 characters').optional(),
});

export const updateReportStatusSchema = z.object({
  status: z.enum(['PENDING', 'REVIEWED', 'DISMISSED', 'ACTION_TAKEN']),
});

export const reviewReportQuerySchema = z.object({
  page: z.coerce.number().int().positive().optional().default(1),
  limit: z.coerce.number().int().min(1).max(100).optional().default(20),
  status: z.enum(['PENDING', 'REVIEWED', 'DISMISSED', 'ACTION_TAKEN']).optional(),
  reason: z.string().optional(),
  movieId: z.string().uuid().optional(),
  reporterId: z.coerce.number().int().optional(),
  sort: z.enum(['createdAt', 'updatedAt', 'reason', 'status']).optional().default('createdAt'),
  order: z.enum(['asc', 'desc']).optional().default('desc'),
});

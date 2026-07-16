import { prisma } from '../../lib/prisma.js';
import { ApiError } from '../../utils/apiError.js';
import { getPagination } from '../../utils/pagination.js';

export const createReviewReport = async ({ reviewId, reporterId, reason, description }) => {
  const review = await prisma.review.findUnique({
    where: { id: reviewId },
    select: { id: true, userId: true, isDeleted: true },
  });

  if (!review || review.isDeleted) {
    throw new ApiError(404, 'Review not found');
  }

  if (review.userId === reporterId) {
    throw new ApiError(400, 'You cannot report your own review');
  }

  const existing = await prisma.reviewReport.findUnique({
    where: {
      reviewId_reporterId: { reviewId, reporterId },
    },
  });

  if (existing) {
    throw new ApiError(409, 'You have already reported this review');
  }

  const report = await prisma.reviewReport.create({
    data: {
      reviewId,
      reporterId,
      reason,
      description: description || null,
    },
    include: {
      review: {
        select: {
          id: true,
          body: true,
          rating: true,
          userId: true,
          movieId: true,
          movie: { select: { id: true, title: true, posterUrl: true } },
          user: { select: { id: true, username: true, avatar_url: true } },
        },
      },
      reporter: { select: { id: true, username: true } },
    },
  });

  return report;
};

export const getReviewReports = async (query) => {
  const page = Math.max(parseInt(query.page) || 1, 1);
  const limit = Math.min(Math.max(parseInt(query.limit) || 20, 1), 100);
  const skip = (page - 1) * limit;

  const where = {
    ...(query.status ? { status: query.status } : {}),
    ...(query.reason ? { reason: query.reason } : {}),
    ...(query.reviewId ? { reviewId: query.reviewId } : {}),
    ...(query.reporterId ? { reporterId: parseInt(query.reporterId) } : {}),
    ...(query.movieId
      ? { review: { movieId: query.movieId } }
      : {}),
  };

  const orderBy = {};
  orderBy[query.sort || 'createdAt'] = query.order || 'desc';

  const [reports, total] = await Promise.all([
    prisma.reviewReport.findMany({
      where,
      include: {
        review: {
          select: {
            id: true,
            body: true,
            rating: true,
            userId: true,
            movieId: true,
            movie: { select: { id: true, title: true, posterUrl: true } },
            user: { select: { id: true, username: true, avatar_url: true } },
          },
        },
        reporter: { select: { id: true, username: true, avatar_url: true } },
      },
      orderBy,
      skip,
      take: limit,
    }),
    prisma.reviewReport.count({ where }),
  ]);

  return getPagination({ data: reports, page, limit, total });
};

export const getReviewReportById = async (reportId) => {
  const report = await prisma.reviewReport.findUnique({
    where: { id: reportId },
    include: {
      review: {
        include: {
          movie: { select: { id: true, title: true, posterUrl: true, backdropUrl: true } },
          user: { select: { id: true, username: true, avatar_url: true } },
          _count: { select: { likes: true, comments: true } },
        },
      },
      reporter: { select: { id: true, username: true, avatar_url: true } },
    },
  });

  if (!report) {
    throw new ApiError(404, 'Report not found');
  }

  return report;
};

export const updateReportStatus = async ({ reportId, status }) => {
  const report = await prisma.reviewReport.findUnique({
    where: { id: reportId },
    select: { id: true, status: true },
  });

  if (!report) {
    throw new ApiError(404, 'Report not found');
  }

  return prisma.reviewReport.update({
    where: { id: reportId },
    data: { status },
    include: {
      review: {
        select: {
          id: true,
          body: true,
          rating: true,
          userId: true,
          movieId: true,
          movie: { select: { id: true, title: true } },
          user: { select: { id: true, username: true } },
        },
      },
      reporter: { select: { id: true, username: true } },
    },
  });
};

export const deleteReviewFromReport = async (reportId) => {
  const report = await prisma.reviewReport.findUnique({
    where: { id: reportId },
    select: { id: true, reviewId: true },
  });

  if (!report) {
    throw new ApiError(404, 'Report not found');
  }

  await prisma.review.update({
    where: { id: report.reviewId },
    data: { isDeleted: true },
  });

  await prisma.reviewReport.update({
    where: { id: reportId },
    data: { status: 'ACTION_TAKEN' },
  });

  return { message: 'Review deleted and report resolved' };
};

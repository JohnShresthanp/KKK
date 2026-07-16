import { asyncController } from '../../utils/asyncController.js';
import {
  createReviewReport,
  getReviewReports,
  getReviewReportById,
  updateReportStatus,
  deleteReviewFromReport,
} from './review-report.service.js';

export const create = asyncController(async (req, res) => {
  const report = await createReviewReport({
    reviewId: req.params.reviewId,
    reporterId: req.user.id,
    reason: req.body.reason,
    description: req.body.description,
  });
  res.status(201).json({ success: true, data: report });
});

export const list = asyncController(async (req, res) => {
  const result = await getReviewReports(req.query);
  res.status(200).json({ success: true, data: result });
});

export const show = asyncController(async (req, res) => {
  const report = await getReviewReportById(req.params.id);
  res.status(200).json({ success: true, data: report });
});

export const updateStatus = asyncController(async (req, res) => {
  const report = await updateReportStatus({
    reportId: req.params.id,
    status: req.body.status,
  });
  res.status(200).json({ success: true, data: report });
});

export const deleteReview = asyncController(async (req, res) => {
  const result = await deleteReviewFromReport(req.params.id);
  res.status(200).json({ success: true, data: result });
});

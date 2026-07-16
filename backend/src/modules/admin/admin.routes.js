import express from 'express';
import multer from 'multer';
import { requireAuth } from '../../middlewares/auth.middleware.js';
import { requireRole } from '../../middlewares/role.middleware.js';
import { validate } from '../../middlewares/validate.js';
import { updateRoleSchema, banUserSchema } from '../../validators/admin.validator.js';
import { updateReportStatusSchema } from '../../validators/review-report.validator.js';
import {
    list as reportList,
    show as reportShow,
    updateStatus as reportUpdateStatus,
    deleteReview as reportDeleteReview,
} from '../review-reports/review-report.controller.js';
import {
    addCast,
    allMovies,
    approve,
    ban,
    createMovie,
    createPerson,
    deleteReview,
    dismiss,
    editMovie,
    flag,
    flaggedReviews,
    flaggedUsers,
    flagUserController,
    importCsv,
    keep,
    nepaliMovies,
    recentReviews,
    removeCast,
    removeMovie,
    reports,
    searchPersons,
    stats,
    unban,
    unflagUserController,
    updateRole,
    users,
    warn
} from './admin.controller.js';

const router = express.Router();
const csvUpload = multer({ storage: multer.memoryStorage() });

router.get('/users', requireAuth, requireRole('super_admin'), users);
router.put('/users/:id/role', requireAuth, requireRole('super_admin'), validate(updateRoleSchema), updateRole);
router.delete('/users/:id', requireAuth, requireRole('super_admin'), validate(banUserSchema), ban);
router.put('/users/:id/unban', requireAuth, requireRole('super_admin'), unban);
router.post('/users/:id/warn', requireAuth, requireRole('super_admin'), warn);
router.post('/users/:id/flag', requireAuth, requireRole('moderator', 'super_admin'), flagUserController);
router.put('/users/:id/unflag', requireAuth, requireRole('super_admin'), unflagUserController);
router.get('/users/flagged', requireAuth, requireRole('moderator', 'super_admin'), flaggedUsers);
router.get('/reviews', requireAuth, requireRole('moderator', 'super_admin'), recentReviews);
router.get('/reviews/flagged', requireAuth, requireRole('moderator', 'super_admin'), flaggedReviews);
router.post('/reviews/:id/flag', requireAuth, requireRole('moderator', 'super_admin'), flag);
router.put('/reviews/:id/approve', requireAuth, requireRole('super_admin'), approve);
router.put('/reviews/:id/dismiss', requireAuth, requireRole('super_admin'), dismiss);
router.put('/reviews/:id/keep', requireAuth, requireRole('super_admin'), keep);
router.delete('/reviews/:id', requireAuth, requireRole('moderator', 'super_admin'), deleteReview);
router.get('/reports', requireAuth, requireRole('super_admin'), reports);
router.get('/movies/nepali', requireAuth, requireRole('moderator', 'super_admin'), nepaliMovies);
router.get('/movies', requireAuth, requireRole('moderator', 'super_admin'), allMovies);
router.put('/movies/:id', requireAuth, requireRole('super_admin'), editMovie);
router.delete('/movies/:id', requireAuth, requireRole('super_admin'), removeMovie);
router.get('/stats', requireAuth, requireRole('super_admin'), stats);
router.post('/movies', requireAuth, requireRole('moderator', 'super_admin'), createMovie);
router.get('/persons/search', requireAuth, requireRole('moderator', 'super_admin'), searchPersons);
router.post('/persons', requireAuth, requireRole('moderator', 'super_admin'), createPerson);
router.post('/cast', requireAuth, requireRole('moderator', 'super_admin'), addCast);
router.delete('/cast/:id', requireAuth, requireRole('moderator', 'super_admin'), removeCast);
router.post('/movies/import', requireAuth, requireRole('moderator', 'super_admin'), csvUpload.single('file'), importCsv);

router.get('/review-reports', requireAuth, requireRole('super_admin'), reportList);
router.get('/review-reports/:id', requireAuth, requireRole('super_admin'), reportShow);
router.patch('/review-reports/:id/status', requireAuth, requireRole('super_admin'), validate(updateReportStatusSchema), reportUpdateStatus);
router.delete('/review-reports/:id/review', requireAuth, requireRole('super_admin'), reportDeleteReview);

export default router;

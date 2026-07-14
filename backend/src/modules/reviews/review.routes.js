import express from 'express';
import { authenticate } from '../../middlewares/auth.middleware.js';
import { validate } from '../../middlewares/validate.js';
import { createReviewSchema, updateReviewSchema, createCommentSchema } from '../../validators/review.validator.js';
import {
    addComment,
    comments,
    create,
    like,
    remove,
    removeComment,
    show,
    update
} from './review.controller.js';

const router = express.Router();

router.post('/', authenticate, validate(createReviewSchema), create);
router.get('/:id', show);
router.put('/:id', authenticate, validate(updateReviewSchema), update);
router.delete('/:id', authenticate, remove);
router.post('/:id/like', authenticate, like);
router.get('/:id/comments', comments);
router.post('/:id/comments', authenticate, validate(createCommentSchema), addComment);
router.delete('/:id/comments/:commentId', authenticate, removeComment);

export default router;

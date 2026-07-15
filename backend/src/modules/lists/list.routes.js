import express from 'express';
import { authenticate, optionalAuthenticate } from '../../middlewares/auth.middleware.js';
import { validate } from '../../middlewares/validate.js';
import { createListSchema, updateListSchema, addMovieToListSchema } from '../../validators/list.validator.js';
import {
    addMovie,
    create,
    getList,
    index,
    remove,
    removeMovie,
    update,
    userLists,
    curated
} from './list.controller.js';

const router = express.Router();

router.get('/', authenticate, index);
router.get('/curated', curated);
router.post('/', authenticate, validate(createListSchema), create);
router.get('/user/:username', optionalAuthenticate, userLists);
router.get('/:id', optionalAuthenticate, getList);
router.put('/:id', authenticate, validate(updateListSchema), update);
router.delete('/:id', authenticate, remove);
router.post('/:id/movies', authenticate, validate(addMovieToListSchema), addMovie);
router.delete('/:id/movies/:movieId', authenticate, removeMovie);

export default router;

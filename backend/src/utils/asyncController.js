import { ApiError } from './apiError.js';

export const asyncController = (handler) => async (req, res, next) => {
    try {
        await handler(req, res, next);
    } catch (error) {
        if (error.response?.status) {
            return next(new ApiError(error.response.status, error.response.data?.status_message || error.message));
        }
        next(error);
    }
};

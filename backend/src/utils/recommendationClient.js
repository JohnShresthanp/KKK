import axios from 'axios';
import logger from './logger.js';

const recommendationClient = axios.create({
    baseURL: process.env.RECOMMENDATION_ENGINE_URL,
    timeout: 5000
});

export const getRecommendations = async (userId) => {
    if (!process.env.RECOMMENDATION_ENGINE_URL) {
        return [];
    }

    try {
        const response = await recommendationClient.get(`/recommend/${userId}`);
        return Array.isArray(response.data) ? response.data : response.data?.movieIds || [];
    } catch (error) {
        logger.warn(`Recommendation engine unavailable: ${error.message}`);
        return [];
    }
};

export const invalidateRecommendationCache = async (userId) => {
    if (!process.env.RECOMMENDATION_ENGINE_URL) return;

    try {
        await recommendationClient.post(`/invalidate-cache/${userId}`);
    } catch (error) {
        logger.warn(`Failed to invalidate recommendation cache for user ${userId}: ${error.message}`);
    }
};

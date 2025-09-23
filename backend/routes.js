import express from 'express';
import { getInspections } from './controllers/assetsController.js';

const router = express.Router();

// Asset routes
router.get('/assets/:id/inspections', getInspections);

export default router;

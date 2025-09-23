import express from 'express';
import {
  getInspections,
  validateAssetId,
} from './controllers/assetsController.js';
import {
  createWorkOrderHandler,
  validateWorkOrder,
} from './controllers/workOrdersController.js';

const router = express.Router();

router.get('/assets/:id/inspections', validateAssetId, getInspections);
router.post('/workorders', validateWorkOrder, createWorkOrderHandler);

export default router;

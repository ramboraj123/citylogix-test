import {
  checkInspectionExists,
  createWorkOrder,
  query,
} from '../models/workOrdersModel.js';
import { body, validationResult } from 'express-validator';
import logger from '../logger.js';

// Validation middleware
export const validateWorkOrder = [
  body('inspection_id').isUUID().withMessage('Valid inspection_id required'),
  body('asset_id').isUUID().withMessage('Valid asset_id required'),
  body('created_by').isUUID().withMessage('Valid created_by required'),
  body('status')
    .isIn(['open', 'in_progress', 'closed', 'cancelled'])
    .withMessage('Invalid status'),
];

// Controller with deduplication and logging
export async function createWorkOrderHandler(req, res) {
  logger.info(
    { Asset: req.body.asset_id },
    'POST /workorders controller called'
  );
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    logger.warn({ errors: errors.array() }, 'Validation errors');
    return res.status(400).json({ errors: errors.array() });
  }

  try {
    const {
      inspection_id,
      asset_id,
      created_by,
      status,
      description,
      scheduled_at,
      completed_at,
    } = req.body;

    // Check inspection exists
    const exists = await checkInspectionExists(inspection_id);
    if (!exists) {
      logger.warn('Inspection does not exist: %s', inspection_id);
      return res.status(400).json({ error: 'Inspection does not exist' });
    }

    // Deduplication check: Avoid duplicate work order with same inspection + status 'open'
    const { rows } = await query(
      `SELECT id FROM work_orders WHERE inspection_id = $1 AND status = 'open' LIMIT 1`,
      [inspection_id]
    );

    if (rows.length > 0) {
      logger.warn(
        'Duplicate work order detected for inspection %s',
        inspection_id
      );
      return res
        .status(409)
        .json({ error: 'Open work order already exists for this inspection' });
    }

    const newWorkOrder = await createWorkOrder({
      inspection_id,
      asset_id,
      created_by,
      status,
      description,
      scheduled_at,
      completed_at,
    });

    logger.info('Work order created with ID: %s', newWorkOrder.id);
    res.status(201).json(newWorkOrder);
  } catch (err) {
    logger.error(err, 'Error creating work order');
    res.status(500).json({ error: 'Internal server error' });
  }
}

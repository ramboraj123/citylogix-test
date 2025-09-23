import { getInspectionsByAssetId } from '../models/inspectionsModel.js';
import { param, validationResult } from 'express-validator';
import logger from '../logger.js';

// Validation middleware for assetId as a UUID param
export const validateAssetId = [
  param('id').isUUID().withMessage('Asset ID must be a valid UUID'),
];

// Controller function with logging and error handling
export async function getInspections(req, res) {
  logger.info({ assetId: req.params.id }, 'GET /assets/:id/inspections called');

  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    logger.warn({ errors: errors.array() }, 'Validation errors on assetId');
    return res.status(400).json({ errors: errors.array() });
  }

  try {
    const assetId = req.params.id;
    const inspections = await getInspectionsByAssetId(assetId);
    res.json(inspections);
    logger.info({ assetId, count: inspections.length }, 'Inspections fetched');
  } catch (error) {
    logger.error(
      { error, assetId: req.params.id },
      'DB/API error fetching inspections'
    );
    res.status(500).json({ error: 'Internal server error' });
  }
}

import { getInspectionsByAssetId } from '../models/inspectionsModel.js';

export async function getInspections(req, res) {
  console.log('Getting inspections for asset:', req.params.id);
  try {
    const assetId = req.params.id;
    const inspections = await getInspectionsByAssetId(assetId);
    res.json(inspections);
  } catch (error) {
    console.error('DB/API error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
}

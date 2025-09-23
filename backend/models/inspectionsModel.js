import pool from '../db.js';

export async function getInspectionsByAssetId(assetId) {
  const { rows } = await pool.query(
    `SELECT * FROM inspections WHERE asset_id = $1 ORDER BY performed_at DESC`,
    [assetId]
  );
  return rows;
}

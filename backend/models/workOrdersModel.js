import pool from '../db.js';

export async function checkInspectionExists(inspectionId) {
  const { rowCount } = await pool.query(
    `SELECT 1 FROM inspections WHERE id = $1`,
    [inspectionId]
  );
  return rowCount > 0;
}

// Expose query for deduplication check in controller
export async function query(text, params) {
  return pool.query(text, params);
}

export async function createWorkOrder(data) {
  const {
    inspection_id,
    asset_id,
    created_by,
    status,
    description,
    scheduled_at,
    completed_at,
  } = data;

  const result = await pool.query(
    `INSERT INTO work_orders (
      inspection_id, asset_id, created_by, status, description, scheduled_at, completed_at, created_at
    ) VALUES ($1, $2, $3, $4, $5, $6, $7, now()) RETURNING *`,
    [inspection_id, asset_id, created_by, status, description, scheduled_at || null, completed_at || null]
  );
  return result.rows[0];
}

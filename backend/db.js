import dotenv from 'dotenv';
dotenv.config();

import { Pool } from 'pg';

const pool = new Pool(); // Reads connection info from env by default

export default pool;

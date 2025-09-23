import express from 'express';
import router from './routes.js';
import pool from './db.js';
import cors from 'cors';
import logger from './logger.js';

const app = express();
app.use(express.json());
app.use(cors());

pool
  .query('SELECT NOW()')
  .then((res) => logger.info('Database connected: %s', res.rows[0].now))
  .catch((err) => logger.error('Database connection error: %s', err));

app.use((req, res, next) => {
  logger.info(`${req.method} ${req.url}`);
  next();
});

app.use(router);

app.get('/', (req, res) => {
  res.send('Citylogix Backend API is running');
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  logger.info(`Server is running on port ${PORT}`);
});

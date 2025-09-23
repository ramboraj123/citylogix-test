import express from 'express';
import router from './routes.js';
import pool from './db.js';

const app = express();
app.use(express.json());

pool
  .query('SELECT NOW()')
  .then((res) => console.log('Database connected:', res.rows[0].now))
  .catch((err) => console.error('Database connection error:', err));

app.use((req, res, next) => {
  console.log(`Incoming request: ${req.method} ${req.url}`);
  next();
});

app.use(router);

app.get('/', (req, res) => {
  res.send('Citylogix Backend API is running');
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
});

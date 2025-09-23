# Citylogix Backend

## Overview

This folder contains the Node.js/Express backend API implementation for the Citylogix technical assessment.  
The backend exposes REST endpoints to retrieve asset inspections and create work orders linked to inspections with validation and logging.

---

## Features

- **GET /assets/:id/inspections**: Fetch all inspections for a specific asset (by asset UUID).
- **POST /workorders**: Create a new work order linked to an existing inspection with full validation and duplication checks.
- Structured logging using `pino`.
- Input validation and sanitization using `express-validator`.
- CORS support enabled for flexible client access.

---

## Prerequisites

- Node.js (>=14 recommended)
- Access to the PostgreSQL database (see main repo for DB setup)
- npm package manager

---

## Setup & Run

1. Install dependencies: npm install

2. Create a `.env` file based on `.env.example`

3. Ensure the PostgreSQL database is running and accessible with the above credentials.

4. Start the backend server: npm start

The API server will start on the port specified by `PORT` in `.env` (default `3000`).

---

## Code Structure

- `index.js`: Express app initialization, database connection test, global middlewares (CORS, JSON parser, request logger), and main router mounting.
- `routes.js`: Defines and exports API route configurations with associated controllers and validation middleware.
- `controllers/`: Contains route handler logic and input validation rules using `express-validator`. Implements structured logging and error handling.
- `models/`: Contains PostgreSQL database query functions using `pg` client, separates DB logic from controllers.
- `logger.js`: Configured `pino` logger instance used throughout the backend.
- `.env`: Environment variables for DB connection and server port (not included in repo for security).

---

## Testing

Use tools like Postman or curl to test endpoints.  
Examples:

- **Get inspections for asset:**

GET http://localhost:3000/assets/:id/inspections

POST http://localhost:3000/workorders

POSTMAN COLLECTION: https://solar-spaceship-952189.postman.co/workspace/My-Workspace~3ad174cf-dd23-4cba-8327-5bf3d3ea3fb9/collection/10046224-f1cc1d2f-da85-4988-9400-e34b7e3d1555?action=share&source=copy-link&creator=10046224

---

## Improvements and Best Practices

- Comprehensive input validation with `express-validator`.
- Robust error handling with descriptive HTTP status codes.
- Structured logging with context for easier monitoring.
- Deduplication logic to prevent duplicate concurrent work orders.
- CORS enabled for cross-origin client requests.

---

Thank you for reviewing this backend API implementation. Feel free to ask for any clarifications or further details.

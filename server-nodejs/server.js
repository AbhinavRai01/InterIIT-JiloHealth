const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');
const connectDB = require('./config/database');
const userRoutes = require('./routes/userRoutes');
const dietRoutes = require('./routes/dietRoutes');
const logger = require('./middleware/logger');

// Load environment variables
dotenv.config();

// Connect to MongoDB
connectDB();

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Request logging middleware (should be after body parsers to log request body)
app.use(logger);

// Health check route
app.get('/', (req, res) => {
  console.log('[ENDPOINT] GET / - Root health check');
  res.json({
    status: 'success',
    message: 'Jilo Health Node.js Server is running',
    version: '1.0.0'
  });
});

app.get('/api/health', (req, res) => {
  console.log('[ENDPOINT] GET /api/health - Health check');
  res.json({
    status: 'healthy',
    service: 'Jilo Health API'
  });
});

// Routes
app.use('/api/users', userRoutes);
app.use('/api/diets', dietRoutes);

// Error handling middleware
app.use((err, req, res, next) => {
  console.error('Error:', err);
  res.status(500).json({
    success: false,
    message: 'Internal server error',
    error: process.env.NODE_ENV === 'development' ? err.message : undefined
  });
});

// 404 handler
app.use((req, res) => {
  console.log(`[ENDPOINT] 404 - Route not found: ${req.method} ${req.originalUrl || req.url}`);
  res.status(404).json({
    success: false,
    message: 'Route not found'
  });
});

app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
  console.log(`Environment: ${process.env.NODE_ENV || 'development'}`);
});


# Jilo Health Node.js Server

Node.js server with Express and MongoDB for the Jilo Health application.

## Setup

1. Install dependencies:
```bash
npm install
```

2. Create a `.env` file (copy from `.env.example`):
```bash
cp .env.example .env
```

3. Update `.env` with your MongoDB connection string:
```
PORT=3000
MONGODB_URI=mongodb://localhost:27017/jilohealth
NODE_ENV=development
```

4. Make sure MongoDB is running on your system.

5. Start the server:
```bash
# Development mode (with nodemon)
npm run dev

# Production mode
npm start
```

## API Endpoints

### Health Check
- `GET /` - Server status
- `GET /api/health` - Health check

### User Endpoints
- `POST /api/users` - Create or get user (requires email and firebaseUid)
- `GET /api/users?email=xxx` - Get user by email
- `GET /api/users?firebaseUid=xxx` - Get user by firebaseUid
- `PUT /api/users/:firebaseUid` - Update user profile
- `GET /api/users/all` - Get all users (for testing)

## User Model

- `email` (required, unique)
- `firebaseUid` (required, unique)
- `age` (number)
- `weight` (number, in kg)
- `height` (number, in cm)
- `biologicalSex` (enum: 'male', 'female', 'other')
- `medicalConditions` (object with: diabetes, hypertension, arthritis, copd, heartDisease, none)
- `profileCompleted` (boolean)
- `createdAt` (date)
- `updatedAt` (date)


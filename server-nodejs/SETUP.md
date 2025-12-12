# Node.js Server Setup Guide

## Prerequisites

1. **Node.js** (v14 or higher)
2. **MongoDB** (running locally or MongoDB Atlas connection string)

## Installation Steps

1. **Navigate to the server directory:**
   ```bash
   cd server-nodejs
   ```

2. **Install dependencies:**
   ```bash
   npm install
   ```

3. **Set up environment variables:**
   - Copy `.env.example` to `.env`
   - Update `MONGODB_URI` with your MongoDB connection string
   - For local MongoDB: `mongodb://localhost:27017/jilohealth`
   - For MongoDB Atlas: Use your Atlas connection string

4. **Start MongoDB** (if running locally):
   ```bash
   # On macOS/Linux
   mongod

   # On Windows
   # Start MongoDB service from Services or run mongod.exe
   ```

5. **Start the server:**
   ```bash
   # Development mode (with auto-reload)
   npm run dev

   # Production mode
   npm start
   ```

The server will run on `http://localhost:3000` by default.

## API Endpoints

### Health Check
- `GET /` - Server status
- `GET /api/health` - Health check

### User Endpoints
- `POST /api/users` - Create or get user
  ```json
  {
    "email": "user@example.com",
    "firebaseUid": "firebase-user-id"
  }
  ```

- `GET /api/users?email=xxx` - Get user by email
- `GET /api/users?firebaseUid=xxx` - Get user by firebaseUid

- `PUT /api/users/:firebaseUid` - Update user profile
  ```json
  {
    "age": 30,
    "weight": 70.5,
    "height": 175,
    "biologicalSex": "male",
    "medicalConditions": {
      "diabetes": false,
      "hypertension": true,
      "arthritis": false,
      "copd": false,
      "heartDisease": false,
      "none": false
    }
  }
  ```

## Flutter Integration

Update the `baseUrl` in `mobile/lib/services/api_service.dart`:

- **Android Emulator**: `http://10.0.2.2:3000/api`
- **iOS Simulator**: `http://localhost:3000/api`
- **Physical Device**: `http://YOUR_COMPUTER_IP:3000/api` (replace with your computer's local IP)

To find your computer's IP:
- **Windows**: `ipconfig` (look for IPv4 Address)
- **macOS/Linux**: `ifconfig` or `ip addr`

## Testing

You can test the API using curl or Postman:

```bash
# Health check
curl http://localhost:3000/api/health

# Create/get user
curl -X POST http://localhost:3000/api/users \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","firebaseUid":"test-uid-123"}'
```


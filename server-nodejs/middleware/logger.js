// Request logging middleware
const logger = (req, res, next) => {
  const timestamp = new Date().toISOString();
  const method = req.method;
  const url = req.originalUrl || req.url;
  const ip = req.ip || req.connection.remoteAddress;
  const userAgent = req.get('user-agent') || 'Unknown';

  // Log the incoming request
  console.log(`[${timestamp}] ${method} ${url} - IP: ${ip} - User-Agent: ${userAgent}`);

  // Log request body for POST/PUT requests (excluding sensitive data)
  if ((method === 'POST' || method === 'PUT') && req.body) {
    const bodyCopy = { ...req.body };
    // Mask sensitive information if present
    if (bodyCopy.password) bodyCopy.password = '***';
    if (bodyCopy.token) bodyCopy.token = '***';
    console.log(`[${timestamp}] Request Body:`, JSON.stringify(bodyCopy, null, 2));
  }

  // Log query parameters if present
  if (Object.keys(req.query).length > 0) {
    console.log(`[${timestamp}] Query Params:`, JSON.stringify(req.query, null, 2));
  }

  // Capture response status
  const originalSend = res.send;
  res.send = function (data) {
    const statusCode = res.statusCode;
    console.log(`[${timestamp}] Response: ${method} ${url} - Status: ${statusCode}`);
    
    // Log response data for errors (status >= 400)
    if (statusCode >= 400 && data) {
      try {
        const responseData = typeof data === 'string' ? JSON.parse(data) : data;
        console.log(`[${timestamp}] Error Response:`, JSON.stringify(responseData, null, 2));
      } catch (e) {
        console.log(`[${timestamp}] Error Response:`, data);
      }
    }
    
    originalSend.call(this, data);
  };

  next();
};

module.exports = logger;


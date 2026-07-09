// Importing necessary libraries and classes
const express = require('express');
const colors = require('colors');
const morgan = require('morgan');
const dotenv = require('dotenv');
const connectToDatabase = require('./config/db');

// Video Upload
// const storage = multer.diskStorage({
//   destination: (req, file, cb) => {
//     cb(null, 'uploads/'); // Store uploaded files in the 'uploads' directory
//   },
//   filename: (req, file, cb) => {
//     cb(null, file.originalname);
//   },
// });
// const upload = multer({ storage })

// dotenv config
dotenv.config();

// MongoDB connection
connectToDatabase();

// Rest Object
const app = express();

// Middlewares
app.use(express.json());
app.use(morgan('dev'));

// CORS
const cors = require('cors');
app.use(cors());

// Routes
app.use('/api/user', require('./routes/userRoutes'));

// Listen Port
const port = process.env.PORT || 8080;
app.listen(port, () => {
  console.log(`Server running in ${process.env.NODE_MODE} mode on port ${process.env.PORT}`.bgCyan.white);
});

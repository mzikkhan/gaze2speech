// Importing necessary libraries and classes
const express = require("express")
const { userExistPhone, userDataController, loginController, getAudioController, uploadController,signupController, authController, verifyEmail, getUserData, uploadImageController } = require("../controllers/userController")
const authMiddleware = require("../middlewares/authMiddleware")

// Router object
const router = express.Router()
const multer = require('multer');
const upload = multer({ storage: multer.memoryStorage() });

// LOGIN | POST | USER
router.post("/login", loginController)

//  SIGNUP | POST | USER
router.post("/signup", signupController)

// AUTH | POST | USER
router.post('/getUserData', authMiddleware, authController)

// RETRIVE DATA | POST | USER
router.post('/getData', userDataController)

// RETRIVE DATA | GET | USER
router.get('/getUserData/:id', getUserData)

// EMAIL VERIFICATION | GET | USER
router.get('/verify-email', verifyEmail)

// UPLOAD VIDEO | POST | USER
router.post("/uploadVideo", upload.single('video'), uploadController)

// AUDIO RETRIEVAL | GET | USER
router.get('/getAudio', getAudioController)

// USER VERIFICATION | GET | USER
router.get('/checkUserExistsPhone/:phoneNumber', userExistPhone)

// UPLOAD IMAGE | POST | USER
router.post('/uploadImage', uploadImageController)

// Making our router accessible to other files
module.exports = router
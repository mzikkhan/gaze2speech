// Importing required libraries and classes
const userModel = require('../models/userModels')
const imageModel = require('../models/imageModels')
const bcrypt = require('bcryptjs')
const jwt = require('jsonwebtoken')
const crypto = require('crypto')
const nodemailer = require('nodemailer')
const { google } = require('googleapis');
const fs = require('fs');
const { Readable } = require('stream');
const { PythonShell } = require('python-shell');

// Load the credentials from the JSON file you downloaded
const credentials = require('./galvanic-botany-404012-3f2ebefb1765.json');

// Create an OAuth2 client using the service account credentials
const auth = new google.auth.JWT({
    email: credentials.client_email,
    key: credentials.private_key,
    scopes: ['https://www.googleapis.com/auth/drive.file'],
  });
  
// Authenticate with the Google Drive API
const drive = google.drive({ version: 'v3', auth });

// Mail Sender Details
var transporter = nodemailer.createTransport({
    service: 'gmail',
    auth:{
        user: process.env.EMAIL,
        pass: process.env.PASS,
    },
    tls:{
        rejectUnauthorized: false
    }
})

// Function to encrypt password
const hashPassword = async (pass) => {
    const salt = await bcrypt.genSalt(10).then()
    const hashedPassword = await bcrypt.hash(pass, salt).then()
    return hashedPassword
}

// Setting Mail Options
const setMailOptions = (email, name, host, emailToken) =>{
    var mailOptions = {
        from: ` "Verify your email" <gaze2speech@gmail.com>`,
        to: email,
        subject: 'Gaze2Speech -verify your email',
        html: `<h2> Hi ${name}! Thank You for registering with Gaze2Speech </h2>
        <h4> Please click the link below to verify your email.</h4>
        <a href="http://${host}/api/user/verify-email?token=${emailToken}">Verify Your Email</a>`
    }
    return mailOptions
}

// Sending Mail
const sendEmail = (mail) =>{
    transporter.sendMail(mail, function(error, info){
        if(error){
            console.log(error)
        }else{
            alert('Verification link is sent to your email!')
        }
    })
}

// SignUp Callback Function
const signupController = async (req, res) => {
    try {
        // Check if user with this mail already exists
        const exists = await userModel.findOne({email:req.body.email}).then()
        if(exists){
            return res.status(200).send({message:'User already Exists', success:false})
        }

        // Encrypting user password
        req.body.password = await hashPassword(req.body.password)

        // For email verification
        req.body.emailToken = crypto.randomBytes(64).toString('hex')
        req.body.isVerified = false

        // Save new user to database
        const newUser = new userModel(req.body)
        await newUser.save()

        // Sending verification mail
        var mailOptions = setMailOptions(newUser.email, newUser.name, req.headers.host, newUser.emailToken)
        sendEmail(mailOptions)

        // Show success if all processes carried out
        res.status(201).send({ message:"Please verify mail to proceed.", success: true })
    }catch (error) {
        console.log(error),
        res.status(500).send({success:false, message: `Signup Controller ${error.message}`})
    }
}

// Login Callback
const loginController = async (req, res) => {
    try {
        // Check if mail exists in database
        const user = await userModel.findOne({email:req.body.email})
        if(!user){
            return res.status(200).send({message:'User Not Found', success:false})
        }

        // Check if password matches given mail
        const isMatch = await bcrypt.compare(req.body.password, user.password)
        if(!isMatch){
            return res.status(200).send({message:'Invalid email or password.', success:false})
        }

        // Check if mail is verified
        if(user.isVerified){
            // Assign token for protection
            const token = jwt.sign({id:user._id}, process.env.JWT_SECRET, {expiresIn: '1d'})
            res.status(200).send({message:'Logged In Successfully!', success:true, token, data: {
                name: user.name,
                id:user.id,
                email: user.email,
                number: user.number,
                verified: user.isVerified,
                address: user.address,
            }})
        }else{
            res.status(200).send({message:'Account not verified.', success:false})
        }
    } catch (error) {
        console.log(error)
        res.status(500).send({message:`Error in Login Controller ${error.message}`})
    }
}

// Authentication
const authController = async (req, res) => {
    try {
        // Check if user exists
        const user = await userModel.findOne({_id:req.body.userId})
        if(!user){
            return res.status(200).send({
                message:"User Not Found",
                success:false,
            })
        }else{
            res.status(200).send({
                success: true,
                data: {
                    name: user.name,
                    email: user.email,
                },
            })
        }
    } catch (error) {
        console.log(error)
        res.status(500).send({
            message:'Auth Error',
            success: false,
            error,
        })
    }
}

// Email Verification
const verifyEmail = async(req, res)=>{
    try {
        // Extract token from query and find user with matching emailToken
        const token = req.query.token
        const user = await userModel.findOne({ emailToken : token})
        if(user){
            // Verify user
            user.emailToken = null
            user.isVerified = true
            await user.save()
            res.redirect('https://gaze2speech-verified.netlify.app/')
        }else{
            res.redirect('http://localhost:3000/signup')
            console.log('Email not verified')
        }
    } catch (error) {
        console.log(error)
    }
} 

// Retrieve User Data
const userDataController = async (req, res) => {
    try {
        // Check if user exists
        const user = await userModel.findOne({email:req.body.email})
        if(!user){
            return res.status(200).send({
                message:"User Not Found",
                success:false,
            })
        }else{
            res.status(200).send({
                success: true,
                data: {
                    name: user.name,
                    email: user.email,
                    number: user.number,
                },
            })
        }
    } catch (error) {
        console.log(error)
        res.status(500).send({
            message:'Auth Error',
            success: false,
            error,
        })
    }
}

// Retrieve User Data By id
const getUserData = async (req, res) => {
    try {
        // Check if user exists
        const user = await userModel.findOne({_id:req.params.id})
        if(!user){
            return res.status(200).send({
                message:"User Not Found",
                success:false,
            })
        }else{
            res.status(200).send({
                success: true,
                data: {
                    name: user.name,
                    email: user.email,
                    number: user.number,
                    address: user.address
                },
            })
        }
    } catch (error) {
        console.log(error)
        res.status(500).send({
            message:'Auth Error',
            success: false,
            error,
        })
    }
}

// Upload Video Function
const uploadController = async (req, res) => {
    try {
        // Check if the user exists in the database
        const user = await userModel.findOne({ email: req.body.email });

        if (!user) {
            return res.status(200).send({ message: 'User Not Found', success: false });
        }

        // Bridgin py and js
        const tempFilePath = 'temp_video.mp4'; // You can specify the desired filename and extension
        fs.writeFileSync(tempFilePath, req.file.buffer);

        let options = {
            mode: 'text',
            args: [tempFilePath]
        };

        var letter = '';
        var audio = '';

        const results = await PythonShell.run('ai_pipeline.py', options).then(results=>{
        letter = results[0]
        audio = results[1]
        image = results[2]
        });

        res.status(201).send({ message: 'Video uploaded to AI Pipeline.', success: true, letter, audio, image});
    } catch (error) {
        console.log(error);
        res.status(500).send({ success: false, message: `Upload Controller Error: ${error.message}` });
    }
};

// Upload Image Function
const uploadImageController = async (req, res) => {
    try {
        // Define the file metadata
        const fileMetadata = {
            name: `${req.body.character}.png`, // Name of the file in your Google Drive
            parents: ['1w0RjFz5ZY-N0JIkN595n6eP-GdzxERA7'], // Replace with the folder ID where you want to upload
        };
        // const fileBuffer = Buffer.from(req.file.buffer, 'base64');
        // const fileBuffer = req.body.image;
        const fileBuffer = Buffer.from(req.body.image, 'base64');

        // Create a readable stream for the image file
        const media = {
            mimeType: 'image/png',
            body: Readable.from(fileBuffer), // Replace with the actual file path
        };

        // Upload the video file to your Google Drive folder
        drive.files.create(
            {
                resource: fileMetadata,
                media: media,
                fields: 'id, webContentLink', // Specify the fields you want to retrieve after upload
            },
            async (err, file) => {
                if (err) {
                    console.error('Error uploading the file:', err);
                    res.status(500).send({ success: false, message: `Error uploading the file: ${err.message}` });
                } else {
                    console.log('File ID:', file.data.id);

                    // Now, you can save the URL in your database or respond to the client
                    const image = new imageModel({ imageUrl: file.data.webContentLink});
                    await image.save();
                    res.status(201).send({ message: 'Image uploaded and stored in Google Drive.', success: true});
                }
            }
        );
    } catch (error) {
        console.log(error);
        res.status(500).send({ success: false, message: `Upload Controller Error: ${error.message}` });
    }
};

// Get Audio Function
const getAudioController = async (req, res) => {
    try {
        const audioFilePath = req.body.audio;
        res.header('Content-Type', 'audio/mpeg'); // Set the appropriate content type
        res.sendFile(audioFilePath, function (err) {
            if (err) {
                next(err);
            } else {
                console.log('Sent:', audioFilePath);
            }
        });
    } catch (error) {
        console.log(error);
        res.status(500).send({ success: false, message: `Upload Controller Error: ${error.message}` });
    }
};

// Confirm User by Phone Number
const userExistPhone = async (req, res) => {
    try {
        // Check if user exists
        const user = await userModel.findOne({number:req.params.phoneNumber})
        if(!user){
            return res.status(200).send({
                message:"User Not Found",
                success:false,
            })
        }else{
            res.status(200).send({
                success: true,
            })
        }
    } catch (error) {
        console.log(error)
        res.status(500).send({
            message:'Auth Error',
            success: false,
            error,
        })
    }
}

module.exports = {userExistPhone, uploadController, loginController, signupController, authController, verifyEmail, userDataController, getUserData, getAudioController, uploadImageController}
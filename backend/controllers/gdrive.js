const { google } = require('googleapis');
const fs = require('fs');

// Load the credentials from the JSON file you downloaded
const credentials = require('client_secret_194181473056-oics97g1c4phcvnejoo65ia4809k9n0r.apps.googleusercontent.com.json');

// Create an OAuth2 client
const oauth2Client = new google.auth.OAuth2(
  credentials.web.client_id,
  credentials.web.client_secret,
  credentials.web.redirect_uris[0]
);

// Set up the authentication URL
const authUrl = oauth2Client.generateAuthUrl({
  access_type: 'offline',
  scope: ['https://www.googleapis.com/auth/drive.file'],
});

// Exchange the authorization code for an access token
oauth2Client.getToken('YOUR_AUTHORIZATION_CODE', (err, token) => {
  if (err) {
    console.error('Error getting access token:', err);
    return;
  }

  oauth2Client.setCredentials(token);

  // Now you can use the authenticated client to interact with Google Drive
  // (e.g., create and upload files)
});

const drive = google.drive({ version: 'v3', auth: oauth2Client });

const fileMetadata = {
  name: 'my-video.mp4', // Name of the file in Google Drive
};

const media = {
  mimeType: 'video/mp4',
  body: fs.createReadStream('path-to-your-local-video.mp4'),
};

drive.files.create(
  {
    resource: fileMetadata,
    media: media,
    fields: 'id', // Specify the fields you want to retrieve after upload
  },
  (err, file) => {
    if (err) {
      console.error('Error uploading the file:', err);
    } else {
      console.log('File ID:', file.data.id);
    }
  }
);



//  req.body.email
// req.body.videopath
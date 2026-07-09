// Importing mongoose library to act as a frontend to work with MongoDB
const mongoose = require("mongoose")

// Creating the users schema
const imageSchema = new mongoose.Schema({
    imageUrl: String,
})

// Establishing link between our model and our collection in MongoDB
const imageModel = mongoose.model("image", imageSchema)

// Making our model available to other files
module.exports = imageModel
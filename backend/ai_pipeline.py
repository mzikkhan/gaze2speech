from PIL import Image
import cv2
import sys
import matplotlib.pyplot as plt
import numpy as np
from PIL import Image as PILImage
import io
from gtts import gTTS
import os
import sys
import base64
import pickle
import mediapipe as mp
import pyautogui

# show predicted label
listalph = ['A','B','C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L' , 'M' , 'N' , 'O' , 'P' , 'Q' , 'R' ,'S' ,'T' , 'Y' , 'V' , 'W','X','Y','Z']
dictalph = {}
for i in range(26):
    dictalph.update({i : listalph[i]})

# Load the saved model from file
with open('hcr.pkl', 'rb') as f:
    RFC = pickle.load(f)

def predict_handwritten_custom(row_list, row_values):
    y_pred = RFC.predict(row_list)
    ti = dictalph.get(list(y_pred)[0])
    return ti
    
def translate(img):
    # Resize the image to 28x28 pixels
    img_resized = img.resize((28, 28))
    # Convert the image to grayscale if it's not already
    img_resized = img_resized.convert('L')
    # Convert the image to a NumPy array
    img_array = np.array(img_resized)
    # Apply thresholding: values between 0 and 20 become 0
    img_array[img_array <= 250] = 0
    # Invert the pixel values
    inverted_img_array = 255 - img_array
    # Flatten the 2D array into a 1D list
    pixel_values = inverted_img_array.reshape(-1)
    # Reshape the pixel_values to match the expected input shape
    pixel_values_2d = pixel_values.reshape(1, -1)
    # Passing pixel values into model
    predicted_letter = predict_handwritten_custom(pixel_values_2d, pixel_values)

    # Create a PIL image object from the img_array
    img_to_save = Image.fromarray(img_array)

    # Save the image as a PNG file
    # img_to_save.save('extracted_letter.png')

    # Return a nice picture
    ret_image = img.resize((300, 300))
    ret_image = ret_image.convert('L') 
    ret_img_array = np.array(ret_image)
    ret_img_array[ret_img_array <= 250] = 0
    ret_img_to_save = Image.fromarray(ret_img_array)
    ret_img_to_save.save('extracted_letter.png')


    # Convert the image to base64 encoding
    with open('extracted_letter.png', 'rb') as img_file:
        img_base64 = base64.b64encode(img_file.read()).decode('utf-8')

    # Encode the image
    # with io.BytesIO() as buffer:
    #     img.save(buffer, format="PNG")
    #     img_base64 = base64.b64encode(buffer.getvalue()).decode('utf-8')

    # Convert the letter to speech
    tts = gTTS(predicted_letter)
    audio_filename = "letter.mp3"
    tts.save(audio_filename)  # Save the speech to an audio file

    if os.path.exists(audio_filename):
        with open(audio_filename, "rb") as audio_file:
            audio_base64 = base64.b64encode(audio_file.read()).decode('utf-8')
        return predicted_letter, audio_base64, img_base64
    else:
        print(f"File '{audio_filename}' not found.")
        return None

def track(videopath):
    #  Initializes the FaceMesh model from the MediaPipe library. The refine_landmarks=True argument is used to get more accurate facial landmarks.
    face_mesh = mp.solutions.face_mesh.FaceMesh(refine_landmarks=True)
    # Opens the video file specified by videopath for reading using OpenCV's VideoCapture function and assigns it to the variable cap
    cap = cv2.VideoCapture(videopath)
    # This line gets the screen resolution using pyautogui.size().
    screen_w, screen_h = pyautogui.size()

    # Initialize empty lists to store the x and y coordinates of the left pupil.
    x_values = []
    y_values = []

    # Enters an infinite loop to continuously read frames from the video file.
    while True:
        # Reads a frame from the video file. ret indicates whether the frame was successfully read, and frame contains the image data
        ret, frame = cap.read()
        # Checks if the frame was not successfully read. If ret is False, it breaks out of the loop.
        if not ret:
            break

        # Converts the BGR frame to RGB color space.
        rgb_frame = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
        
        # Processes the RGB frame to detect face landmarks using the FaceMesh model.
        results = face_mesh.process(rgb_frame)
        # landmark_points contains the facial landmarks detected in the frame. frame_h and frame_w store the height and width of the frame.
        landmark_points = results.multi_face_landmarks
        frame_h, frame_w, _ = frame.shape
        
        # If facial landmarks are detected, this code iterates over specific landmarks (between indices 474 and 477), draws circles on those landmarks
        if landmark_points:
            landmarks = landmark_points[0].landmark
            # Iterates over each detected face landmark.
            for id, landmark in enumerate(landmarks[474:478]):
                x = int(landmark.x * frame_w)
                y = int(landmark.y * frame_h)
                cv2.circle(frame, (x, y), 3, (0, 255, 0))
                if id == 1:
                    screen_x = screen_w * landmark.x
                    screen_y = screen_h * landmark.y

                    # Append mouse pointer coordinates to lists
                    x_values.append(screen_x)
                    y_values.append(screen_y*10)
        
        # cv2.imshow('Eye Controlled Mouse', frame)
        # cv2.waitKey(1)

    # Releases the video capture object.
    cap.release()
    # Closes all OpenCV windows.
    cv2.destroyAllWindows() 

    # Plot the movement
    try:
        plt.plot(x_values, y_values)
        plt.gca().invert_yaxis()  # Invert Y-axis to match screen coordinates
        plt.axis('off') 
        buf = io.BytesIO()
        plt.savefig(buf, format='png')
        buf.seek(0)
        img = PILImage.open(buf)
        return img
    except ValueError:
        print("No eye Detected")


if __name__ == '__main__':
    args = sys.argv[1]
    letter, audio, image = translate(track(args))
    print(letter)
    print(audio)
    print(image)
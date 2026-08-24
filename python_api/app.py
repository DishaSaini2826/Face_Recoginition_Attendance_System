# C:\Users\USER\eclipse-workspace\FaceRecognitionAttendance\python_api
# py -3.10 app.py

import os
import face_recognition
import numpy as np
from flask import Flask, request, jsonify
from flask_cors import CORS
from PIL import Image

app = Flask(__name__)
CORS(app)

KNOWN_FACES_DIR = "C:/face_attendance_images/"

# Pre-load all known face encodings at startup
known_encodings = {}

def load_all_known_faces():
    global known_encodings
    known_encodings = {}
    if not os.path.exists(KNOWN_FACES_DIR):
        os.makedirs(KNOWN_FACES_DIR)
        return
    for filename in os.listdir(KNOWN_FACES_DIR):
        if filename.lower().endswith(('.jpg', '.jpeg', '.png')):
            student_id = os.path.splitext(filename)[0]
            image_path = os.path.join(KNOWN_FACES_DIR, filename)
            image = face_recognition.load_image_file(image_path)
            encodings = face_recognition.face_encodings(image)
            if encodings:
                known_encodings[student_id] = encodings[0]
                print(f"Loaded face for student: {student_id}")
            else:
                print(f"Warning: No face found in image for student {student_id}")

load_all_known_faces()

@app.route('/recognize', methods=['POST'])
def recognize():
    try:
        student_id_from_form = request.form.get('student_id')
        if not student_id_from_form:
            return jsonify({"status": "error", "message": "Missing student_id"}), 400

        file = request.files['image']
        pil_img = Image.open(file.stream)
        if pil_img.mode != 'RGB':
            pil_img = pil_img.convert('RGB')
        img = np.array(pil_img)
        if not img.flags['C_CONTIGUOUS']:
            img = np.ascontiguousarray(img)

        face_locations = face_recognition.face_locations(img)
        if not face_locations:
            return jsonify({"status": "not_matched", "message": "No face detected"})

        face_encodings = face_recognition.face_encodings(img, face_locations)
        if not face_encodings:
            return jsonify({"status": "not_matched", "message": "Could not encode face"})

        live_encoding = face_encodings[0]

        matched_student_id = None
        for sid, known_enc in known_encodings.items():
            matches = face_recognition.compare_faces([known_enc], live_encoding, tolerance=0.4)
            if matches[0]:
                matched_student_id = sid
                break

        # Debug prints
        print(f"Recognized student ID from live face: {matched_student_id}")
        print(f"Claimed student ID from form: {student_id_from_form}")

        if matched_student_id:
            if matched_student_id == student_id_from_form:
                return jsonify({"status": "matched", "student_id": matched_student_id})
            else:
                return jsonify({"status": "not_matched", "message": f"Face belongs to {matched_student_id}, not logged-in student"})
        else:
            return jsonify({"status": "not_matched", "message": "Face not recognized in database"})

    except Exception as e:
        print("Error:", e)
        return jsonify({"status": "error", "message": str(e)}), 500

@app.route('/reload_faces', methods=['POST'])
def reload_faces():
    load_all_known_faces()
    return jsonify({"status": "success", "message": f"Loaded {len(known_encodings)} faces"})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)
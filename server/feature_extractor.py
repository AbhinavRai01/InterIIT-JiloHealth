import cv2
import mediapipe as mp
import numpy as np
from PIL import Image
import io
import base64

class FacialFeatureExtractor:
    def __init__(self):
        # Initialize MediaPipe Face Mesh
        self.mp_face_mesh = mp.solutions.face_mesh
        self.face_mesh = self.mp_face_mesh.FaceMesh(
            static_image_mode=True,
            max_num_faces=1,
            refine_landmarks=True,
            min_detection_confidence=0.5
        )

        # Define landmark indices for different regions
        self.FACE_OVAL = [10, 338, 297, 332, 284, 251, 389, 356, 454, 323, 361, 288,
                         397, 365, 379, 378, 400, 377, 152, 148, 176, 149, 150, 136,
                         172, 58, 132, 93, 234, 127, 162, 21, 54, 103, 67, 109]

        # Eye regions (upper and lower lids)
        self.LEFT_EYE = [362, 382, 381, 380, 374, 373, 390, 249, 263, 466, 388, 387, 386, 385, 384, 398]
        self.RIGHT_EYE = [33, 7, 163, 144, 145, 153, 154, 155, 133, 173, 157, 158, 159, 160, 161, 246]

        # Lower eyelid area (below eye for pulling down)
        self.LEFT_LOWER_LID = [380, 381, 382, 362, 398, 384, 385, 386, 387, 388, 466]
        self.RIGHT_LOWER_LID = [159, 158, 157, 173, 133, 155, 154, 153, 145, 144, 163]

        # Mouth/teeth/gum region
        self.MOUTH_OUTER = [61, 185, 40, 39, 37, 0, 267, 269, 270, 409, 291, 375, 321, 405, 314, 17, 84, 181, 91, 146]
        self.MOUTH_INNER = [78, 191, 80, 81, 82, 13, 312, 311, 310, 415, 308, 324, 318, 402, 317, 14, 87, 178, 88, 95]

        # Tongue area (open mouth)
        self.TONGUE_REGION = [0, 17, 14, 13]

    def extract_face(self, image):
        """Extract face region using MediaPipe Face Mesh"""
        image_rgb = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
        results = self.face_mesh.process(image_rgb)

        if not results.multi_face_landmarks:
            return None, None

        landmarks = results.multi_face_landmarks[0]
        h, w, _ = image.shape

        # Get face oval bounding box
        face_points = []
        for idx in self.FACE_OVAL:
            landmark = landmarks.landmark[idx]
            face_points.append([int(landmark.x * w), int(landmark.y * h)])

        face_points = np.array(face_points)
        x, y, fw, fh = cv2.boundingRect(face_points)

        # Add margin
        margin = 30
        x = max(0, x - margin)
        y = max(0, y - margin)
        fw = min(w - x, fw + 2 * margin)
        fh = min(h - y, fh + 2 * margin)

        face_crop = image[y:y+fh, x:x+fw]
        return face_crop, landmarks

    def extract_eye_region(self, image, eye='both'):
        """Extract eye region including lower eyelid area (for pulling down skin)"""
        image_rgb = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
        results = self.face_mesh.process(image_rgb)

        if not results.multi_face_landmarks:
            return None

        landmarks = results.multi_face_landmarks[0]
        h, w, _ = image.shape

        # Extract both eyes with lower lid area
        eye_regions = []

        if eye in ['left', 'both']:
            left_eye_points = []
            for idx in self.LEFT_EYE + self.LEFT_LOWER_LID:
                landmark = landmarks.landmark[idx]
                left_eye_points.append([int(landmark.x * w), int(landmark.y * h)])

            left_eye_points = np.array(left_eye_points)
            x, y, ew, eh = cv2.boundingRect(left_eye_points)

            # Expand vertically to capture pulled-down area
            margin_h = int(eh * 0.5)
            margin_w = int(ew * 0.3)
            y_new = max(0, y - margin_h//2)
            eh_new = min(h - y_new, eh + margin_h)
            x_new = max(0, x - margin_w)
            ew_new = min(w - x_new, ew + 2*margin_w)

            left_eye_crop = image[y_new:y_new+eh_new, x_new:x_new+ew_new]
            eye_regions.append(('left_eye', left_eye_crop))

        if eye in ['right', 'both']:
            right_eye_points = []
            for idx in self.RIGHT_EYE + self.RIGHT_LOWER_LID:
                landmark = landmarks.landmark[idx]
                right_eye_points.append([int(landmark.x * w), int(landmark.y * h)])

            right_eye_points = np.array(right_eye_points)
            x, y, ew, eh = cv2.boundingRect(right_eye_points)

            # Expand vertically to capture pulled-down area
            margin_h = int(eh * 0.5)
            margin_w = int(ew * 0.3)
            y_new = max(0, y - margin_h//2)
            eh_new = min(h - y_new, eh + margin_h)
            x_new = max(0, x - margin_w)
            ew_new = min(w - x_new, ew + 2*margin_w)

            right_eye_crop = image[y_new:y_new+eh_new, x_new:x_new+ew_new]
            eye_regions.append(('right_eye', right_eye_crop))

        return eye_regions

    def extract_teeth_gum(self, image):
        """Extract teeth and gum region (lower lip pulled down)"""
        image_rgb = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
        results = self.face_mesh.process(image_rgb)

        if not results.multi_face_landmarks:
            return None

        landmarks = results.multi_face_landmarks[0]
        h, w, _ = image.shape

        # Get mouth region
        mouth_points = []
        for idx in self.MOUTH_OUTER + self.MOUTH_INNER:
            landmark = landmarks.landmark[idx]
            mouth_points.append([int(landmark.x * w), int(landmark.y * h)])

        mouth_points = np.array(mouth_points)
        x, y, mw, mh = cv2.boundingRect(mouth_points)

        # Expand region to capture pulled-down lip
        margin_h = int(mh * 0.8)
        margin_w = int(mw * 0.2)

        y_new = max(0, y - margin_h//3)
        mh_new = min(h - y_new, mh + margin_h)
        x_new = max(0, x - margin_w)
        mw_new = min(w - x_new, mw + 2*margin_w)

        teeth_gum_crop = image[y_new:y_new+mh_new, x_new:x_new+mw_new]
        return teeth_gum_crop

    def extract_tongue(self, image):
        """Extract tongue region (open mouth with tongue out)"""
        image_rgb = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
        results = self.face_mesh.process(image_rgb)

        if not results.multi_face_landmarks:
            return None

        landmarks = results.multi_face_landmarks[0]
        h, w, _ = image.shape

        # Get mouth region (larger area for tongue)
        mouth_points = []
        for idx in self.MOUTH_OUTER + self.MOUTH_INNER:
            landmark = landmarks.landmark[idx]
            mouth_points.append([int(landmark.x * w), int(landmark.y * h)])

        mouth_points = np.array(mouth_points)
        x, y, mw, mh = cv2.boundingRect(mouth_points)

        # Expand significantly for tongue
        margin_h = int(mh * 1.0)
        margin_w = int(mw * 0.3)

        y_new = max(0, y - margin_h//4)
        mh_new = min(h - y_new, mh + margin_h)
        x_new = max(0, x - margin_w)
        mw_new = min(w - x_new, mw + 2*margin_w)

        tongue_crop = image[y_new:y_new+mh_new, x_new:x_new+mw_new]
        return tongue_crop

    def process_four_images(self, face_img, eye_img, teeth_gum_img, tongue_img):
        """Process all 4 images and extract required features"""
        results = {}

        # 1. Extract face
        face_crop, _ = self.extract_face(face_img)
        results['face'] = face_crop

        # 2. Extract eyes (both eyes with lower lid area)
        eye_regions = self.extract_eye_region(eye_img, eye='both')
        if eye_regions:
            for name, crop in eye_regions:
                results[name] = crop

        # 3. Extract teeth and gum
        teeth_gum_crop = self.extract_teeth_gum(teeth_gum_img)
        results['teeth_gum'] = teeth_gum_crop

        # 4. Extract tongue
        tongue_crop = self.extract_tongue(tongue_img)
        results['tongue'] = tongue_crop

        return results

    def image_to_base64(self, image):
        """Convert OpenCV image to base64 string"""
        if image is None:
            return None
        
        # Convert BGR to RGB
        image_rgb = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
        
        # Convert to PIL Image
        pil_image = Image.fromarray(image_rgb)
        
        # Save to bytes buffer
        buffer = io.BytesIO()
        pil_image.save(buffer, format='JPEG')
        buffer.seek(0)
        
        # Encode to base64
        img_base64 = base64.b64encode(buffer.getvalue()).decode('utf-8')
        return img_base64


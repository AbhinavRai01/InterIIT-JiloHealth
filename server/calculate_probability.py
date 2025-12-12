"""
Disease Probability Calculator
Analyzes eye, teeth, and tongue images to detect health conditions
Based on color analysis and medical research
"""

import cv2
import numpy as np
from typing import Dict, Tuple, List


class HealthAnalyzer:
    """Main class for analyzing health conditions from facial images"""
    
    def __init__(self):
        # Thresholds based on medical research
        self.thresholds = {
            'anemia': {
                'low_saturation': 30,      # Below this = high risk
                'moderate_saturation': 50,  # Below this = moderate risk
            },
            'jaundice': {
                'yellow_hue_min': 15,       # Yellow hue range in HSV
                'yellow_hue_max': 45,
                'high_risk_percent': 40,    # % of yellow pixels for high risk
                'moderate_risk_percent': 25,
            },
            'dental': {
                'yellow_threshold': 100,    # Yellow/brown discoloration
                'red_threshold': 25,        # Red pixels % for gingivitis
            },
            'tongue': {
                'white_coating_threshold': 50,  # % white coating
                'smoothness_threshold': 0.3,    # Edge density for glossitis
            }
        }
        
        # Reference values for Chikungunya tongue analysis in CIELAB space
        self.ref_healthy_pink = np.array([140, 160, 110])  # Approx Lab for healthy tongue
        self.ref_coated_white = np.array([200, 128, 128])  # Approx Lab for white coating
    
    def analyze_all(self, left_eye_img, right_eye_img, teeth_img, tongue_img, face_img=None) -> Dict:
        """
        Analyze all images and return comprehensive health assessment.
        UPDATED: Now passes tongue_img to detect_anemia for glossitis check.
        Includes chikungunya and conjunctivitis detection.
        """
        results = {
            # Pass tongue_img here for combined Anemia check
            'anemia': self.detect_anemia(left_eye_img, right_eye_img, tongue_img),
            'jaundice': self.detect_jaundice(left_eye_img, right_eye_img, face_img),
            'dental_health': self.analyze_dental(teeth_img),
            'tongue_health': self.analyze_tongue(tongue_img),
            'conjunctivitis': self.detect_conjunctivitis(left_eye_img, right_eye_img),
            'chikungunya': self.detect_chikungunya(left_eye_img, right_eye_img, tongue_img),
            'overall_health_score': 0,
            'urgent_conditions': []
        }
        
        results['overall_health_score'] = self._calculate_overall_score(results)
        results['urgent_conditions'] = self._identify_urgent_conditions(results)
        
        return results

    # ==================== INTEGRATED ANEMIA DETECTION (EYES + TONGUE) ====================

    def detect_anemia(self, left_eye_img, right_eye_img, tongue_img=None) -> Dict:
        """
        Detect anemia by combining:
        1. Conjunctival Pallor (Eyes) - Primary Indicator
        2. Atrophic Glossitis (Tongue) - Secondary Indicator (B12/Iron Deficiency)
        """
        # --- 1. EYE ANALYSIS (Pallor) ---
        left_res = self._analyze_conjunctiva_lab(left_eye_img)
        right_res = self._analyze_conjunctiva_lab(right_eye_img)
        
        # Weighted average for eyes
        if left_res['valid_pixels'] > right_res['valid_pixels']:
            eye_redness_score = (left_res['a_score'] * 0.7) + (right_res['a_score'] * 0.3)
        else:
            eye_redness_score = (right_res['a_score'] * 0.7) + (left_res['a_score'] * 0.3)

        # Eye Thresholds (a* channel): >138 Healthy, <132 Severe
        # Normalize eye score to 0-100 scale (100 = Severe Anemia)
        # 128 is grey, 145 is very red. Range approx 17 units.
        normalized_eye_risk = np.clip((142 - eye_redness_score) / 10, 0, 1) * 100

        # --- 2. TONGUE ANALYSIS (Glossitis) ---
        glossitis_risk = 0.0
        glossitis_details = "Tongue normal."
        
        if tongue_img is not None and tongue_img.size > 0:
            glossitis_res = self.detect_glossitis(tongue_img)
            # If high risk glossitis detected, it contributes to anemia risk
            if glossitis_res['risk_level'] == 'high':
                glossitis_risk = 100.0
                glossitis_details = "Glossitis detected (Smooth/Beefy Red Tongue)."
            elif glossitis_res['risk_level'] == 'moderate':
                glossitis_risk = 50.0
                glossitis_details = "Possible mild glossitis."

        # --- 3. FUSION LOGIC ---
        # Weighted Score: Eyes (70%) + Tongue (30%)
        # However, if Eyes are NORMAL, Glossitis alone usually points to Vitamin deficiency, 
        # not necessarily general Anemia, so we dampen the score slightly.
        
        final_anemia_score = (normalized_eye_risk * 0.7) + (glossitis_risk * 0.3)
        
        # Determine Final Risk Level
        risk_level = 'low'
        confidence = 75
        details = f"Eyes: Normal redness. {glossitis_details}"
        recommendation = "✅ No strong signs of anemia."

        if final_anemia_score > 65:
            risk_level = 'high'
            confidence = 85
            details = f"Severe indicators. Eye Pallor Score: {normalized_eye_risk:.0f}, {glossitis_details}"
            recommendation = "⚠️ HIGH RISK: Multi-symptom match (Pallor + Glossitis). Urgent CBC & B12 test recommended."
        elif final_anemia_score > 40:
            risk_level = 'moderate'
            confidence = 70
            details = f"Moderate indicators. Eye Pallor Score: {normalized_eye_risk:.0f}, {glossitis_details}"
            recommendation = "Monitor symptoms. Increase iron/B12 intake. Consult doctor if fatigue persists."

        return {
            'risk_level': risk_level,
            'confidence': confidence,
            'score': round(final_anemia_score, 1),
            'eye_redness_index': round(eye_redness_score, 2),
            'glossitis_detected': glossitis_risk > 0,
            'details': details,
            'recommendation': recommendation
        }

    def detect_glossitis(self, tongue_img) -> Dict:
        """
        Helper: Detect Atrophic Glossitis (Smooth/Beefy Red Tongue).
        """
        # Convert to grayscale for texture
        gray = cv2.cvtColor(tongue_img, cv2.COLOR_BGR2GRAY)
        
        # 1. Texture Analysis (Edge Density)
        edges = cv2.Canny(gray, 100, 200)
        edge_density = np.sum(edges > 0) / (tongue_img.shape[0] * tongue_img.shape[1])
        
        # 2. Color Analysis (Redness in LAB)
        lab = cv2.cvtColor(tongue_img, cv2.COLOR_BGR2LAB)
        l, a, b = cv2.split(lab)
        avg_redness = np.mean(a) # a* channel (Green-Red)

        # Thresholds
        SMOOTH_THRESHOLD = 0.025  # Below this = Bald/Smooth
        REDNESS_THRESHOLD = 155   # Above this = Beefy Red

        is_smooth = edge_density < SMOOTH_THRESHOLD
        is_beefy = avg_redness > REDNESS_THRESHOLD
        
        risk = 'low'
        if is_smooth and is_beefy: risk = 'high'
        elif is_smooth or is_beefy: risk = 'moderate'

        return {'risk_level': risk}

    def _analyze_conjunctiva_lab(self, eye_img) -> Dict:
        """Helper: Analyze lower conjunctiva using LAB color space."""
        if eye_img is None or eye_img.size == 0:
            return {'a_score': 128, 'valid_pixels': 0}

        h, w = eye_img.shape[:2]
        # Crop to bottom 35%
        roi = eye_img[int(h * 0.65):h, :] 
        
        # Blur and convert to LAB
        blurred = cv2.GaussianBlur(roi, (5, 5), 0)
        lab = cv2.cvtColor(blurred, cv2.COLOR_BGR2LAB)
        l, a, b = cv2.split(lab)

        # Mask: Red (a > 130) AND Not Dark (L > 40)
        mask = (a > 130) & (l > 40)
        red_values = a[mask]

        if len(red_values) == 0:
            return {'a_score': np.mean(a), 'valid_pixels': 0}

        # Use 75th percentile for robust redness metric
        return {'a_score': np.percentile(red_values, 75), 'valid_pixels': len(red_values)}
    
    def _analyze_eye_pallor(self, eye_img) -> Dict:
        """Analyze single eye for pallor indicators"""
        if eye_img is None or eye_img.size == 0:
            return {'avg_saturation': 50, 'red_pixels': 0}
        
        # Convert to HSV for color analysis
        hsv = cv2.cvtColor(eye_img, cv2.COLOR_BGR2HSV)
        
        # Focus on red/pink regions (hue 0-10 and 160-180)
        lower_red1 = np.array([0, 30, 30])
        upper_red1 = np.array([10, 255, 255])
        lower_red2 = np.array([160, 30, 30])
        upper_red2 = np.array([180, 255, 255])
        
        mask1 = cv2.inRange(hsv, lower_red1, upper_red1)
        mask2 = cv2.inRange(hsv, lower_red2, upper_red2)
        red_mask = cv2.bitwise_or(mask1, mask2)
        
        # Calculate average saturation in red regions
        red_pixels = hsv[red_mask > 0]
        if len(red_pixels) > 0:
            avg_saturation = np.mean(red_pixels[:, 1])  # Saturation channel
        else:
            # Fallback: calculate overall saturation
            avg_saturation = np.mean(hsv[:, :, 1])
        
        return {
            'avg_saturation': avg_saturation,
            'red_pixels': len(red_pixels)
        }
    
    # ==================== JAUNDICE DETECTION ====================
    
    def detect_jaundice(self, left_eye_img, right_eye_img, face_img=None) -> Dict:
        """
        Detect jaundice using CIELAB color space analysis and fuzzy logic
        
        Medical basis: Elevated bilirubin causes yellow sclera
        Detection: b* channel analysis in LAB color space (more accurate than HSV)
        
        Returns:
            Similar structure to detect_anemia
        """
        # Calculate eye score using improved LAB method
        left_eye_score, left_debug = self._calculate_jaundice_score(left_eye_img, region_type='eye')
        right_eye_score, right_debug = self._calculate_jaundice_score(right_eye_img, region_type='eye')
        
        # Average eye scores
        eye_score = (left_eye_score + right_eye_score) / 2
        
        # Calculate face score if available
        face_score = 0.0
        if face_img is not None and face_img.size > 0:
            face_score, face_debug = self._calculate_jaundice_score(face_img, region_type='face')
        
        # Use fuzzy logic to combine eye and face scores
        final_score = self._fuzzy_jaundice_risk(eye_score, face_score)
        
        # Determine risk level based on fuzzy logic output
        if final_score >= 0.7:
            risk_level = 'high'
            confidence = 85
            details = f"Significant jaundice detected. Eye score: {eye_score:.2f}, Face score: {face_score:.2f}, Combined risk: {final_score:.2f}"
            recommendation = "🚨 URGENT: Consult doctor immediately for liver function tests (LFTs) and bilirubin levels. May indicate hepatitis, cirrhosis, or bile duct obstruction."
        elif final_score >= 0.4:
            risk_level = 'moderate'
            confidence = 70
            details = f"Mild jaundice indicators detected. Eye score: {eye_score:.2f}, Face score: {face_score:.2f}, Combined risk: {final_score:.2f}"
            recommendation = "Schedule medical appointment for liver function evaluation. Monitor for other symptoms (dark urine, pale stools, fatigue)."
        else:
            risk_level = 'low'
            confidence = 90
            details = f"Normal coloration. Eye score: {eye_score:.2f}, Face score: {face_score:.2f}, Combined risk: {final_score:.2f}"
            recommendation = "✅ Normal appearance. No signs of jaundice."
        
        return {
            'risk_level': risk_level,
            'confidence': confidence,
            'score': final_score * 100,  # Convert to percentage
            'eye_score': round(eye_score, 3),
            'face_score': round(face_score, 3),
            'combined_score': round(final_score, 3),
            'details': details,
            'recommendation': recommendation
        }
    
    def _calculate_jaundice_score(self, img, region_type='eye'):
        """
        Calculate jaundice score using CIELAB color space analysis
        Based on research-backed b* channel analysis
        """
        if img is None or img.size == 0:
            return 0.0, {"error": "No valid image"}
        
        # Resize for consistent processing
        height, width = img.shape[:2]
        max_dim = 600
        if max(height, width) > max_dim:
            scale = max_dim / max(height, width)
            img = cv2.resize(img, None, fx=scale, fy=scale)
        
        # Convert to LAB and YCrCb color spaces
        img_lab = cv2.cvtColor(img, cv2.COLOR_BGR2LAB)
        img_ycrcb = cv2.cvtColor(img, cv2.COLOR_BGR2YCrCb)
        
        mask = None
        
        # Region of Interest (ROI) Segmentation
        if region_type == 'eye':
            # EYE STRATEGY: Select brightest pixels (sclera)
            L, a, b = cv2.split(img_lab)
            
            # Threshold: Select top 30% brightest pixels to isolate sclera
            l_flat = L.flatten()
            threshold_val = np.percentile(l_flat, 70)
            _, mask = cv2.threshold(L, threshold_val, 255, cv2.THRESH_BINARY)
            
            # Morphological opening to remove noise
            kernel = np.ones((3, 3), np.uint8)
            mask = cv2.morphologyEx(mask, cv2.MORPH_OPEN, kernel)
            
        elif region_type == 'face':
            # FACE STRATEGY: Use YCrCb skin detection
            # Range: 133<=Cr<=173, 77<=Cb<=127
            min_YCrCb = np.array([0, 133, 77], np.uint8)
            max_YCrCb = np.array([255, 173, 127], np.uint8)
            
            mask = cv2.inRange(img_ycrcb, min_YCrCb, max_YCrCb)
            
            # Morphological processing
            kernel = np.ones((5, 5), np.uint8)
            mask = cv2.morphologyEx(mask, cv2.MORPH_OPEN, kernel)
        
        # Extract b* channel (Blue-Yellow axis)
        L, A, B = cv2.split(img_lab)
        
        # Apply mask to get only relevant pixels
        relevant_pixels = B[mask > 0]
        
        if len(relevant_pixels) == 0:
            return 0.0, {"error": "No valid region detected"}
        
        # Calculate Mean b* value
        # In OpenCV Lab, b* is scaled to 0-255
        # 128 is neutral (grey), >128 is Yellow, <128 is Blue
        mean_b = np.mean(relevant_pixels)
        
        # Score Mapping (Research Backed Thresholds)
        if region_type == 'eye':
            # Sclera should be white/blue-ish (low b)
            neutral_point = 128
            max_limit = 160  # Very yellow
        else:
            # Skin has natural yellow tones
            neutral_point = 135  # Standard skin has some yellow
            max_limit = 170
        
        # Calculate Score (0.0 to 1.0)
        score = (mean_b - neutral_point) / (max_limit - neutral_point)
        score = np.clip(score, 0.0, 1.0)
        
        metrics = {
            "mean_b_val": round(mean_b, 2),
            "neutral_baseline": neutral_point,
            "pixel_count": len(relevant_pixels)
        }
        
        return round(score, 4), metrics
    
    def _fuzzy_jaundice_risk(self, eye_score, face_score):
        """
        Fuzzy logic system for combining eye and face jaundice scores
        Uses membership functions and inference rules
        """
        # Define risk levels
        risk_levels = {
            'HEALTHY': 0.1,
            'OBSERVATION': 0.4,
            'POSSIBLE': 0.6,
            'LIKELY': 0.8,
            'SEVERE': 0.95
        }
        
        # Membership functions
        def membership_low(x):
            """Z-shaped: 1.0 at 0, 0.0 at 0.3"""
            if x <= 0.0: return 1.0
            if x >= 0.3: return 0.0
            return 1.0 - (x / 0.3)
        
        def membership_mid(x):
            """Triangular: Peak at 0.4"""
            if x <= 0.2 or x >= 0.6: return 0.0
            if x < 0.4:
                return (x - 0.2) / 0.2
            return (0.6 - x) / 0.2
        
        def membership_high(x):
            """S-shaped: 0.0 at 0.4, 1.0 at 0.6+"""
            if x <= 0.4: return 0.0
            if x >= 0.6: return 1.0
            return (x - 0.4) / 0.2
        
        # FUZZIFICATION
        eye_lo = membership_low(eye_score)
        eye_mid = membership_mid(eye_score)
        eye_hi = membership_high(eye_score)
        
        face_lo = membership_low(face_score)
        face_mid = membership_mid(face_score)
        face_hi = membership_high(face_score)
        
        # INFERENCE (Applying Matrix Rules)
        rules = []
        
        # ROW 1: Eye is LOW (The Veto) - Eye is the primary indicator
        w1 = eye_lo
        rules.append((w1, risk_levels['HEALTHY']))
        
        # ROW 2: Eye is MID
        w2 = min(eye_mid, face_lo)
        rules.append((w2, risk_levels['OBSERVATION']))
        
        w3 = min(eye_mid, face_mid)
        rules.append((w3, risk_levels['POSSIBLE']))
        
        w4 = min(eye_mid, face_hi)
        rules.append((w4, risk_levels['LIKELY']))
        
        # ROW 3: Eye is HIGH
        w5 = min(eye_hi, face_lo)
        rules.append((w5, risk_levels['LIKELY']))
        
        w6 = min(eye_hi, face_mid)
        rules.append((w6, risk_levels['SEVERE']))
        
        w7 = min(eye_hi, face_hi)
        rules.append((w7, risk_levels['SEVERE']))
        
        # DEFUZZIFICATION (Weighted Average)
        numerator = sum(w * risk for w, risk in rules)
        denominator = sum(w for w, risk in rules)
        
        if denominator == 0:
            return 0.0
        
        return round(numerator / denominator, 4)
    
    # ==================== DENTAL HEALTH ANALYSIS ====================
    
    def analyze_dental(self, teeth_img) -> Dict:
        """
        Analyze teeth and gums for dental issues
        
        Detection:
        - Yellow/brown discoloration (caries, poor hygiene)
        - Red gums (gingivitis)
        - Tartar buildup
        
        Returns:
            Similar structure to other detection methods
        """
        if teeth_img is None or teeth_img.size == 0:
            return self._empty_result('Unable to analyze teeth')
        
        # Analyze teeth discoloration
        teeth_score = self._analyze_teeth_color(teeth_img)
        
        # Analyze gum health
        gum_score = self._analyze_gum_health(teeth_img)
        
        # Combined score
        combined_score = (teeth_score['discoloration_score'] + gum_score['redness_score']) / 2
        
        # Determine risk level
        if combined_score > 60 or gum_score['redness_score'] > 40:
            risk_level = 'high'
            confidence = 65
            details = f"Dental issues detected. Teeth discoloration: {teeth_score['discoloration_score']:.1f}%, Gum redness: {gum_score['redness_score']:.1f}%"
            recommendation = "Schedule dental appointment soon. Signs of possible gingivitis or caries. Improve oral hygiene: brush twice daily, floss, use mouthwash."
        elif combined_score > 35:
            risk_level = 'moderate'
            confidence = 60
            details = f"Minor dental concerns. Slight discoloration or gum inflammation detected."
            recommendation = "Maintain good oral hygiene. Consider professional teeth cleaning. Schedule routine dental checkup."
        else:
            risk_level = 'low'
            confidence = 70
            details = "Good dental appearance. Teeth and gums look healthy."
            recommendation = "✅ Maintain current oral hygiene routine. Schedule regular dental checkups (every 6 months)."
        
        return {
            'risk_level': risk_level,
            'confidence': confidence,
            'score': combined_score,
            'teeth_discoloration': round(teeth_score['discoloration_score'], 2),
            'gum_redness': round(gum_score['redness_score'], 2),
            'details': details,
            'recommendation': recommendation
        }
    
    def _analyze_teeth_color(self, teeth_img) -> Dict:
        """Analyze teeth for yellow/brown discoloration"""
        # Convert to HSV
        hsv = cv2.cvtColor(teeth_img, cv2.COLOR_BGR2HSV)
        
        # Look for yellow/brown tones
        lower_yellow = np.array([15, 30, 80])
        upper_yellow = np.array([35, 180, 255])
        yellow_mask = cv2.inRange(hsv, lower_yellow, upper_yellow)
        
        lower_brown = np.array([10, 50, 20])
        upper_brown = np.array([25, 255, 200])
        brown_mask = cv2.inRange(hsv, lower_brown, upper_brown)
        
        # Combine masks
        discolored_mask = cv2.bitwise_or(yellow_mask, brown_mask)
        
        # Calculate discoloration percentage
        total_pixels = teeth_img.shape[0] * teeth_img.shape[1]
        discolored_pixels = np.sum(discolored_mask > 0)
        discoloration_score = (discolored_pixels / total_pixels) * 100
        
        return {
            'discoloration_score': discoloration_score,
            'discolored_pixels': discolored_pixels
        }
    
    def _analyze_gum_health(self, teeth_img) -> Dict:
        """Analyze gums for redness (gingivitis indicator)"""
        # Convert to HSV
        hsv = cv2.cvtColor(teeth_img, cv2.COLOR_BGR2HSV)
        
        # Look for red regions (inflamed gums)
        lower_red1 = np.array([0, 70, 50])
        upper_red1 = np.array([10, 255, 255])
        lower_red2 = np.array([170, 70, 50])
        upper_red2 = np.array([180, 255, 255])
        
        red_mask1 = cv2.inRange(hsv, lower_red1, upper_red1)
        red_mask2 = cv2.inRange(hsv, lower_red2, upper_red2)
        red_mask = cv2.bitwise_or(red_mask1, red_mask2)
        
        # Calculate redness percentage
        total_pixels = teeth_img.shape[0] * teeth_img.shape[1]
        red_pixels = np.sum(red_mask > 0)
        redness_score = (red_pixels / total_pixels) * 100
        
        return {
            'redness_score': redness_score,
            'red_pixels': red_pixels
        }
    
    # ==================== TONGUE HEALTH ANALYSIS ====================
    
    def analyze_tongue(self, tongue_img) -> Dict:
        """
        Analyze tongue for abnormalities
        
        Detection:
        - White coating (vitamin deficiency, oral thrush)
        - Smooth surface (glossitis from anemia)
        - Cracks/fissures (dehydration)
        - Discoloration
        
        Returns:
            Similar structure to other detection methods
        """
        if tongue_img is None or tongue_img.size == 0:
            return self._empty_result('Unable to analyze tongue')
        
        # Analyze white coating
        coating_score = self._analyze_tongue_coating(tongue_img)
        
        # Analyze texture/smoothness
        texture_score = self._analyze_tongue_texture(tongue_img)
        
        # Combined assessment
        combined_score = (coating_score['white_percent'] * 1.5 + texture_score['smoothness_score'] * 50) / 2
        
        # Determine risk level
        if coating_score['white_percent'] > 60 or texture_score['is_very_smooth']:
            risk_level = 'high'
            confidence = 65
            details = f"Tongue abnormalities detected. White coating: {coating_score['white_percent']:.1f}%, Texture score: {texture_score['smoothness_score']:.2f}"
            recommendation = "Consult doctor. May indicate vitamin deficiency (B12, iron), oral thrush, or dehydration. Consider improving hydration and nutrition."
        elif coating_score['white_percent'] > 35 or texture_score['smoothness_score'] > 0.4:
            risk_level = 'moderate'
            confidence = 60
            details = "Mild tongue abnormalities detected. Some coating or texture changes."
            recommendation = "Increase water intake. Maintain oral hygiene (brush tongue). If symptoms persist, consult doctor for vitamin levels."
        else:
            risk_level = 'low'
            confidence = 75
            details = "Normal tongue appearance. Healthy color and texture."
            recommendation = "✅ Tongue appears healthy. Continue good oral hygiene and hydration."
        
        return {
            'risk_level': risk_level,
            'confidence': confidence,
            'score': combined_score,
            'white_coating_percent': round(coating_score['white_percent'], 2),
            'texture_smoothness': round(texture_score['smoothness_score'], 2),
            'details': details,
            'recommendation': recommendation
        }
    
    def _analyze_tongue_coating(self, tongue_img) -> Dict:
        """Analyze tongue for white coating"""
        # Convert to LAB color space (better for white detection)
        lab = cv2.cvtColor(tongue_img, cv2.COLOR_BGR2LAB)
        l_channel = lab[:, :, 0]
        
        # High L values = white/light colors
        white_mask = l_channel > 180
        
        # Calculate white percentage
        total_pixels = tongue_img.shape[0] * tongue_img.shape[1]
        white_pixels = np.sum(white_mask)
        white_percent = (white_pixels / total_pixels) * 100
        
        return {
            'white_percent': white_percent,
            'white_pixels': white_pixels
        }
    
    def _analyze_tongue_texture(self, tongue_img) -> Dict:
        """Analyze tongue texture for smoothness (glossitis)"""
        # Convert to grayscale
        gray = cv2.cvtColor(tongue_img, cv2.COLOR_BGR2GRAY)
        
        # Apply edge detection
        edges = cv2.Canny(gray, 50, 150)
        
        # Calculate edge density (low density = smooth = glossitis)
        edge_pixels = np.sum(edges > 0)
        total_pixels = edges.shape[0] * edges.shape[1]
        edge_density = edge_pixels / total_pixels
        
        # Smoothness score (inverse of edge density)
        smoothness_score = 1 - edge_density
        is_very_smooth = smoothness_score > self.thresholds['tongue']['smoothness_threshold']
        
        return {
            'smoothness_score': smoothness_score,
            'edge_density': edge_density,
            'is_very_smooth': is_very_smooth
        }
    
    # ==================== CONJUNCTIVITIS DETECTION ====================
    
    def detect_conjunctivitis(self, left_eye_img, right_eye_img) -> Dict:
        """
        Detect Conjunctivitis (Pink Eye) using Normalized Redness in Sclera.
        
        Medical basis: Conjunctivitis causes red/inflamed sclera
        Detection: Elevated a* channel in CIELAB space indicates redness
        
        Returns:
            {
                'risk_level': 'low'|'moderate'|'high',
                'confidence': float (0-100),
                'score': float (0-100),
                'details': str,
                'recommendation': str
            }
        """
        # Analyze both eyes
        left_score, left_data = self._analyze_eye_conjunctivitis(left_eye_img)
        right_score, right_data = self._analyze_eye_conjunctivitis(right_eye_img)
        
        # Average both eyes
        avg_score = (left_score + right_score) / 2
        
        # Determine risk level
        if avg_score >= 0.6:
            risk_level = 'high'
            confidence = 80
            details = f"Significant conjunctival redness detected. Left eye: {left_score:.2f}, Right eye: {right_score:.2f}"
            recommendation = "⚠️ HIGH RISK: Possible conjunctivitis (pink eye). Consult doctor for proper diagnosis. Avoid touching eyes, wash hands frequently, and avoid sharing towels."
        elif avg_score >= 0.3:
            risk_level = 'moderate'
            confidence = 70
            details = f"Mild conjunctival redness detected. Left eye: {left_score:.2f}, Right eye: {right_score:.2f}"
            recommendation = "Monitor symptoms. If redness increases or discharge appears, consult doctor. May be allergic reaction or mild infection."
        else:
            risk_level = 'low'
            confidence = 85
            details = f"Normal sclera appearance. Left eye: {left_score:.2f}, Right eye: {right_score:.2f}"
            recommendation = "✅ Eyes appear healthy. No signs of conjunctivitis."
        
        return {
            'risk_level': risk_level,
            'confidence': confidence,
            'score': avg_score * 100,
            'left_eye_score': round(left_score, 3),
            'right_eye_score': round(right_score, 3),
            'left_eye_data': left_data,
            'right_eye_data': right_data,
            'details': details,
            'recommendation': recommendation
        }
    
    def _analyze_eye_conjunctivitis(self, eye_img) -> Tuple[float, Dict]:
        """
        Analyze single eye for conjunctivitis using CIELAB a* channel.
        Based on research: Normal eye a* < 130, Conjunctivitis a* > 135
        """
        if eye_img is None or eye_img.size == 0:
            return 0.0, {"error": "No valid image"}
        
        # 1. Sclera Segmentation (Luminance-based)
        img_lab = cv2.cvtColor(eye_img, cv2.COLOR_BGR2LAB)
        L, A, B = cv2.split(img_lab)
        
        # Threshold: Top 30% brightest pixels (sclera is white)
        thresh = np.percentile(L, 70)
        _, mask = cv2.threshold(L, thresh, 255, cv2.THRESH_BINARY)
        
        # 2. Redness Quantification (a* channel)
        # In LAB: 128 is neutral, >128 is red, <128 is green
        roi_a = A[mask > 0]
        
        if len(roi_a) == 0:
            return 0.0, {"error": "No sclera found"}
        
        mean_a = np.mean(roi_a)
        
        # 3. Score Mapping
        # Normal eye: a* ~125-130 (slightly neutral/pink)
        # Conjunctivitis: a* >135 (red)
        # Map 130->0.0 and 150->1.0
        score = (mean_a - 130) / (150 - 130)
        score = np.clip(score, 0.0, 1.0)
        
        return round(score, 4), {"mean_a_channel": round(mean_a, 2), "valid_pixels": len(roi_a)}
    
    # ==================== CHIKUNGUNYA DETECTION ====================
    
    def detect_chikungunya(self, left_eye_img, right_eye_img, tongue_img) -> Dict:
        """
        Detect Chikungunya using combined Eye (Conjunctivitis) and Tongue (White Coating) analysis.
        Uses Fuzzy Logic to combine symptoms.
        
        Medical basis: 
        - Chikungunya often presents with conjunctivitis (red eyes)
        - White tongue coating is a common symptom
        
        Returns:
            Similar structure to other detection methods
        """
        # 1. Get Eye Score (Conjunctivitis)
        left_eye_score, _ = self._analyze_eye_conjunctivitis(left_eye_img)
        right_eye_score, _ = self._analyze_eye_conjunctivitis(right_eye_img)
        eye_score = (left_eye_score + right_eye_score) / 2
        
        # 2. Get Tongue Score (White Coating)
        tongue_score = self._analyze_tongue_white_coating_chikungunya(tongue_img)
        
        # 3. Apply Fuzzy Logic
        final_risk = self._fuzzy_chikungunya_risk(eye_score, tongue_score)
        
        # 4. Determine Risk Level
        if final_risk >= 0.7:
            risk_level = 'high'
            confidence = 75
            details = f"Strong indicators detected. Eye score: {eye_score:.2f}, Tongue score: {tongue_score:.2f}, Combined risk: {final_risk:.2f}"
            recommendation = "⚠️ HIGH RISK: Combined symptoms suggest possible Chikungunya. Consult doctor immediately for blood test (IgM/IgG antibodies). Rest, stay hydrated, and take fever medication as advised."
        elif final_risk >= 0.4:
            risk_level = 'moderate'
            confidence = 65
            details = f"Moderate indicators detected. Eye score: {eye_score:.2f}, Tongue score: {tongue_score:.2f}, Combined risk: {final_risk:.2f}"
            recommendation = "Monitor symptoms. If fever, joint pain, or rash develops, consult doctor. May indicate early-stage viral infection."
        else:
            risk_level = 'low'
            confidence = 80
            details = f"Low risk. Eye score: {eye_score:.2f}, Tongue score: {tongue_score:.2f}, Combined risk: {final_risk:.2f}"
            recommendation = "✅ No strong signs of Chikungunya. If you have specific symptoms (high fever, severe joint pain), consult doctor."
        
        return {
            'risk_level': risk_level,
            'confidence': confidence,
            'score': final_risk * 100,
            'eye_score': round(eye_score, 3),
            'tongue_score': round(tongue_score, 3),
            'combined_risk': round(final_risk, 3),
            'details': details,
            'recommendation': recommendation
        }
    
    def _analyze_tongue_white_coating_chikungunya(self, tongue_img) -> float:
        """
        Detect White Coating on tongue using Lab Color Distance.
        Used specifically for Chikungunya detection.
        """
        if tongue_img is None or tongue_img.size == 0:
            return 0.0
        
        img_lab = cv2.cvtColor(tongue_img, cv2.COLOR_BGR2LAB)
        
        # 1. Center ROI (avoid background interference)
        h, w = img_lab.shape[:2]
        center_x, center_y = w // 2, h // 2
        crop_w, crop_h = w // 2, h // 2
        roi = img_lab[center_y - crop_h // 2:center_y + crop_h // 2,
                      center_x - crop_w // 2:center_x + crop_w // 2]
        
        if roi.size == 0:
            return 0.0
        
        # 2. Pixel Classification
        # Calculate Euclidean distance to "Healthy Pink" vs "Coated White"
        pixels = roi.reshape(-1, 3).astype(np.float32)
        
        dist_pink = np.linalg.norm(pixels - self.ref_healthy_pink, axis=1)
        dist_white = np.linalg.norm(pixels - self.ref_coated_white, axis=1)
        
        # Classify pixel as "Coated" if closer to white than pink
        coated_pixels = np.sum(dist_white < dist_pink)
        total_pixels = len(pixels)
        
        if total_pixels == 0:
            return 0.0
        
        coating_ratio = coated_pixels / total_pixels
        
        # 3. Score Mapping
        # If >40% of tongue is closer to white, high probability
        # Map 0.2->0.0 and 0.6->1.0
        score = (coating_ratio - 0.2) / (0.6 - 0.2)
        score = np.clip(score, 0.0, 1.0)
        
        return round(score, 4)
    
    def _fuzzy_chikungunya_risk(self, eye_score, tongue_score) -> float:
        """
        Fuzzy Logic System for combining eye and tongue scores for Chikungunya.
        Eye is the primary indicator, tongue is secondary.
        """
        # Define risk levels
        risk_levels = {
            'HEALTHY': 0.1,
            'HYGIENE_ISSUE': 0.35,  # Tongue only (not specific to Chiku)
            'CONCERN': 0.50,         # Eye only (mild)
            'LIKELY': 0.70,          # Combined moderate
            'HIGH': 0.85,            # Strong Eye
            'SEVERE': 0.98           # Strong Combined
        }
        
        # Membership functions
        def membership_low(x):
            """Decreasing Z-shape: 1.0 at 0, 0.0 at 0.4"""
            if x <= 0.0: return 1.0
            if x >= 0.4: return 0.0
            return 1.0 - (x / 0.4)
        
        def membership_mid(x):
            """Gaussian Bell: Peak at 0.5"""
            if x <= 0.2 or x >= 0.8: return 0.0
            if x < 0.5: return (x - 0.2) / 0.3
            return (0.8 - x) / 0.3
        
        def membership_high(x):
            """Increasing S-shape: 0.0 at 0.5, 1.0 at 0.8"""
            if x <= 0.5: return 0.0
            if x >= 0.8: return 1.0
            return (x - 0.5) / 0.3
        
        # Fuzzify inputs
        e_lo = membership_low(eye_score)
        e_mid = membership_mid(eye_score)
        e_hi = membership_high(eye_score)
        
        t_lo = membership_low(tongue_score)
        t_mid = membership_mid(tongue_score)
        t_hi = membership_high(tongue_score)
        
        # Apply fuzzy rules
        rules = []
        
        # RULE BLOCK 1: Eye is LOW (The Filter)
        rules.append((min(e_lo, t_lo), risk_levels['HEALTHY']))
        risk_tongue_only = max(t_mid, t_hi)
        rules.append((min(e_lo, risk_tongue_only), risk_levels['HYGIENE_ISSUE']))
        
        # RULE BLOCK 2: Eye is MID (The Escalator)
        rules.append((min(e_mid, t_lo), risk_levels['CONCERN']))
        rules.append((min(e_mid, t_hi), risk_levels['LIKELY']))
        
        # RULE BLOCK 3: Eye is HIGH (The Driver)
        rules.append((min(e_hi, t_lo), risk_levels['HIGH']))
        rules.append((min(e_hi, t_hi), risk_levels['SEVERE']))
        
        # Defuzzification (Weighted Average)
        numerator = sum(w * r for w, r in rules)
        denominator = sum(w for w, _ in rules)
        
        if denominator == 0:
            return 0.0
        
        return round(numerator / denominator, 4)
    
    # ==================== HELPER METHODS ====================
    
    def _calculate_overall_score(self, results: Dict) -> int:
        """
        Calculate overall health score (0-100, higher = healthier)
        """
        # Weight each condition
        weights = {
            'anemia': 0.20,
            'jaundice': 0.25,           # Higher weight (more serious)
            'dental_health': 0.10,
            'tongue_health': 0.10,
            'conjunctivitis': 0.15,      # Moderate weight (infectious)
            'chikungunya': 0.20         # Higher weight (serious viral infection)
        }
        
        # Convert risk levels to scores (low=100, moderate=50, high=0)
        risk_scores = {
            'low': 100,
            'moderate': 50,
            'high': 0
        }
        
        total_score = 0
        for condition, weight in weights.items():
            if condition in results:
                risk_level = results[condition]['risk_level']
                condition_score = risk_scores[risk_level]
                total_score += condition_score * weight
        
        return int(total_score)
    
    def _identify_urgent_conditions(self, results: Dict) -> List[str]:
        """Identify conditions requiring urgent medical attention"""
        urgent = []
        
        if results['jaundice']['risk_level'] == 'high':
            urgent.append('Jaundice (Scleral Icterus) - Urgent liver evaluation needed')
        
        if results['anemia']['risk_level'] == 'high':
            urgent.append('Severe Anemia (Pallor) - Blood test recommended')
        
        if 'chikungunya' in results and results['chikungunya']['risk_level'] == 'high':
            urgent.append('Chikungunya Symptoms - Immediate medical consultation and blood test required')
        
        if 'conjunctivitis' in results and results['conjunctivitis']['risk_level'] == 'high':
            urgent.append('Conjunctivitis (Pink Eye) - Medical evaluation needed to prevent spread')
        
        return urgent
    
    def _empty_result(self, message: str) -> Dict:
        """Return empty result when image is invalid"""
        return {
            'risk_level': 'unknown',
            'confidence': 0,
            'score': 0,
            'details': message,
            'recommendation': 'Unable to analyze due to image quality.'
        }


# ==================== STANDALONE TESTING FUNCTION ====================

def analyze_images(face_img_path: str, left_eye_path: str, right_eye_path: str, 
                   teeth_path: str, tongue_path: str) -> Dict:
    """
    Standalone function to analyze health from image paths
    
    Args:
        face_img_path: Path to face image
        left_eye_path: Path to extracted left eye image
        right_eye_path: Path to extracted right eye image
        teeth_path: Path to extracted teeth image
        tongue_path: Path to extracted tongue image
    
    Returns:
        Complete health analysis dictionary
    """
    # Load images
    left_eye = cv2.imread(left_eye_path)
    right_eye = cv2.imread(right_eye_path)
    teeth = cv2.imread(teeth_path)
    tongue = cv2.imread(tongue_path)
    
    # Create analyzer
    analyzer = HealthAnalyzer()
    
    # Run analysis
    results = analyzer.analyze_all(left_eye, right_eye, teeth, tongue)
    
    return results


def analyze_from_arrays(left_eye_img, right_eye_img, teeth_img, tongue_img, face_img=None) -> Dict:
    """
    Analyze health from numpy arrays (for API usage)
    
    Args:
        left_eye_img: Numpy array of left eye
        right_eye_img: Numpy array of right eye
        teeth_img: Numpy array of teeth
        tongue_img: Numpy array of tongue
        face_img: Optional numpy array of full face (improves jaundice detection)
    
    Returns:
        Complete health analysis dictionary
    """
    analyzer = HealthAnalyzer()
    results = analyzer.analyze_all(left_eye_img, right_eye_img, teeth_img, tongue_img, face_img)
    return results


# ==================== MAIN (FOR TESTING) ====================

if __name__ == '__main__':
    # Example usage
    print("=" * 60)
    print("Health Analyzer - Disease Probability Calculator")
    print("=" * 60)
    
    # Load test images from test_images folder
    print("\n🔍 Loading test images from test_images/ folder...")
    
    import os
    
    test_images_dir = 'test_images'
    
    # Check if test images exist
    if not os.path.exists(test_images_dir):
        print(f"❌ Error: '{test_images_dir}' folder not found!")
        print("Creating dummy test images instead...\n")
        test_left_eye = np.random.randint(0, 255, (100, 100, 3), dtype=np.uint8)
        test_right_eye = np.random.randint(0, 255, (100, 100, 3), dtype=np.uint8)
        test_teeth = np.random.randint(0, 255, (100, 100, 3), dtype=np.uint8)
        test_tongue = np.random.randint(0, 255, (100, 100, 3), dtype=np.uint8)
    else:
        # Load actual test images
        left_eye_path = os.path.join(test_images_dir, 'left_eye.png')
        right_eye_path = os.path.join(test_images_dir, 'right_eye.png')
        teeth_path = os.path.join(test_images_dir, 'teeth.png')
        tongue_path = os.path.join(test_images_dir, 'tongue.png')
        
        # Load images
        test_left_eye = cv2.imread(left_eye_path)
        test_right_eye = cv2.imread(right_eye_path)
        test_teeth = cv2.imread(teeth_path)
        test_tongue = cv2.imread(tongue_path)
        
        # Verify all images loaded successfully
        if test_left_eye is None:
            print(f"⚠️  Warning: Could not load {left_eye_path}")
        else:
            print(f"✅ Loaded: {left_eye_path} - Shape: {test_left_eye.shape}")
        
        if test_right_eye is None:
            print(f"⚠️  Warning: Could not load {right_eye_path}")
        else:
            print(f"✅ Loaded: {right_eye_path} - Shape: {test_right_eye.shape}")
        
        if test_teeth is None:
            print(f"⚠️  Warning: Could not load {teeth_path}")
        else:
            print(f"✅ Loaded: {teeth_path} - Shape: {test_teeth.shape}")
        
        if test_tongue is None:
            print(f"⚠️  Warning: Could not load {tongue_path}")
        else:
            print(f"✅ Loaded: {tongue_path} - Shape: {test_tongue.shape}")
        
        print()
    
    # Run analysis
    print("🔬 Analyzing images for health conditions...")
    results = analyze_from_arrays(test_left_eye, test_right_eye, test_teeth, test_tongue)
    
    # Print results
    print("\n📊 HEALTH ANALYSIS RESULTS:")
    print("-" * 60)
    
    for condition in ['anemia', 'jaundice', 'dental_health', 'tongue_health', 'conjunctivitis', 'chikungunya']:
        result = results[condition]
        risk_emoji = '🔴' if result['risk_level'] == 'high' else '🟡' if result['risk_level'] == 'moderate' else '🟢'
        print(f"\n{risk_emoji} {condition.upper().replace('_', ' ')}:")
        print(f"   Risk Level: {result['risk_level'].upper()}")
        print(f"   Confidence: {result['confidence']}%")
        print(f"   Score: {result['score']:.1f}")
        print(f"   Details: {result['details']}")
        print(f"   Recommendation: {result['recommendation']}")
    
    print(f"\n⭐ Overall Health Score: {results['overall_health_score']}/100")
    
    if results['urgent_conditions']:
        print(f"\n⚠️  URGENT CONDITIONS:")
        for condition in results['urgent_conditions']:
            print(f"   - {condition}")
    else:
        print(f"\n✅ No urgent conditions detected")
    
    print("\n" + "=" * 60)


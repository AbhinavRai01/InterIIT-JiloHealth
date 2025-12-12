"""
Test script for the /api/extract endpoint
"""
import requests
import json
import base64
from pathlib import Path

def test_extract_endpoint(face_path, eyes_path, teeth_path, tongue_path, server_url='http://localhost:5000'):
    """
    Test the /api/extract endpoint with 4 images
    
    Args:
        face_path: Path to full face image
        eyes_path: Path to eyes image
        teeth_path: Path to teeth/gum image
        tongue_path: Path to tongue image
        server_url: Base URL of the Flask server
    """
    
    endpoint = f'{server_url}/api/extract'
    
    # Prepare files for upload
    files = {
        'face_image': open(face_path, 'rb'),
        'eyes_image': open(eyes_path, 'rb'),
        'teeth_image': open(teeth_path, 'rb'),
        'tongue_image': open(tongue_path, 'rb')
    }
    
    try:
        print(f"Sending request to {endpoint}...")
        response = requests.post(endpoint, files=files)
        
        # Close all file handles
        for f in files.values():
            f.close()
        
        print(f"Status Code: {response.status_code}")
        
        if response.status_code == 200:
            data = response.json()
            print(f"Status: {data['status']}")
            print(f"Message: {data['message']}")
            print(f"\nExtracted features:")
            
            for feature_name, base64_image in data['data'].items():
                if base64_image:
                    print(f"  - {feature_name}: ✓ (size: {len(base64_image)} chars)")
                else:
                    print(f"  - {feature_name}: ✗ (failed)")
            
            # Optionally save the extracted images
            save_extracted_images(data['data'])
            
        else:
            print(f"Error: {response.text}")
            
    except Exception as e:
        print(f"Error occurred: {str(e)}")
        # Close files in case of error
        for f in files.values():
            if not f.closed:
                f.close()

def save_extracted_images(data, output_dir='extracted_features'):
    """
    Save extracted features as images
    
    Args:
        data: Dictionary with base64 encoded images
        output_dir: Directory to save images
    """
    output_path = Path(output_dir)
    output_path.mkdir(exist_ok=True)
    
    print(f"\nSaving extracted images to {output_dir}/...")
    
    for feature_name, base64_image in data.items():
        if base64_image:
            try:
                # Decode base64 to image bytes
                image_bytes = base64.b64decode(base64_image)
                
                # Save to file
                output_file = output_path / f"{feature_name}.jpg"
                with open(output_file, 'wb') as f:
                    f.write(image_bytes)
                
                print(f"  ✓ Saved: {output_file}")
            except Exception as e:
                print(f"  ✗ Failed to save {feature_name}: {str(e)}")

if __name__ == '__main__':
    # Example usage
    print("=== Testing /api/extract Endpoint ===\n")
    
    # Update these paths with your actual image files
    face_img = 'path/to/face.jpg'
    eyes_img = 'path/to/eyes.jpg'
    teeth_img = 'path/to/teeth.jpg'
    tongue_img = 'path/to/tongue.jpg'
    
    # Check if files exist
    from pathlib import Path
    if not all(Path(p).exists() for p in [face_img, eyes_img, teeth_img, tongue_img]):
        print("Error: Please update the image paths in the script.")
        print("You need to provide paths to 4 images:")
        print("  1. face_img - Full face image")
        print("  2. eyes_img - Eyes image (with lower eyelid visible)")
        print("  3. teeth_img - Teeth/gum image (with smile)")
        print("  4. tongue_img - Tongue image (with mouth open)")
    else:
        test_extract_endpoint(face_img, eyes_img, teeth_img, tongue_img)


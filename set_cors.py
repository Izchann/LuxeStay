#!/usr/bin/env python3
"""Set CORS configuration for Firebase Storage bucket."""

from google.cloud import storage
import json

# Your Firebase bucket name
BUCKET_NAME = "hotel-management-b0b8f.firebasestorage.app"

# CORS configuration
cors_config = [
    {
        "origin": ["http://localhost:*", "https://localhost:*"],
        "method": ["GET", "HEAD", "DELETE", "PUT", "POST", "OPTIONS"],
        "responseHeader": ["Content-Type"],
        "maxAgeSeconds": 3600,
    }
]

def set_cors():
    """Set CORS configuration on the bucket."""
    try:
        # Initialize storage client
        client = storage.Client()
        bucket = client.bucket(BUCKET_NAME)
        
        # Set CORS
        bucket.cors = cors_config
        bucket.patch()
        
        print(f"✓ CORS configuration set successfully for {BUCKET_NAME}")
        print(f"✓ Configuration: {json.dumps(cors_config, indent=2)}")
        
    except Exception as e:
        print(f"✗ Error setting CORS: {e}")
        print("\nTroubleshooting:")
        print("1. Make sure you're logged in: gcloud auth application-default login")
        print("2. Check bucket name is correct: hotel-management-b0b8f.firebasestorage.app")
        print("3. Ensure you have Cloud Storage Admin permissions")

if __name__ == "__main__":
    set_cors()

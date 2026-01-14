import requests

# Get token first
login_response = requests.post(
    "http://localhost:8000/api/v1/auth/login",
    json={"email": "demo@example.com", "password": "password123"}
)
token = login_response.json()["access_token"]

# Try upload
with open('/tmp/test_upload.jpg', 'rb') as f:
    files = {'file': f}
    headers = {'Authorization': f'Bearer {token}'}
    response = requests.post(
        'http://localhost:8000/api/v1/upload/media',
        files=files,
        headers=headers
    )
    print(f"Status: {response.status_code}")
    print(f"Response: {response.text}")

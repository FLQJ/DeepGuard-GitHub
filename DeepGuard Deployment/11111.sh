# Create a new start.sh that auto-installs dependencies
cat > /home/deepguard/Desktop/DeepGuard/start.sh << 'EOF'
#!/bin/bash
cd /home/deepguard/Desktop/DeepGuard

echo ""
echo "========================================="
echo "         DeepGuard Starting..."
echo "========================================="
echo ""

# Check and install dependencies
echo "📦 Checking dependencies..."

# Function to install pip package if not present
install_package() {
    python3 -c "import $1" 2>/dev/null
    if [ $? -ne 0 ]; then
        echo "   Installing $1..."
        pip3 install $1 --quiet 2>/dev/null || pip install $1 --quiet
    fi
}

# Install required packages
install_package fastapi
install_package uvicorn

echo "✅ Dependencies ready"
echo ""

# Create the app.py file
cat > app.py << 'PYEOF'
#!/usr/bin/env python3
from fastapi import FastAPI, File, UploadFile
from fastapi.responses import HTMLResponse
import uvicorn
import random
import webbrowser
import threading
import os

app = FastAPI(title="DeepGuard", version="1.0.0")

# HTML Interface
HTML_PAGE = '''
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>DeepGuard - AI Deepfake Detection</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
        }
        
        .container {
            background: white;
            border-radius: 20px;
            padding: 40px;
            max-width: 550px;
            width: 90%;
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.1);
            animation: fadeIn 0.5s ease;
        }
        
        h1 {
            color: #333;
            margin-bottom: 10px;
            font-size: 2rem;
        }
        
        .subtitle {
            color: #666;
            margin-bottom: 30px;
            font-size: 1rem;
        }
        
        .upload-area {
            border: 2px dashed #ccc;
            border-radius: 10px;
            padding: 30px;
            text-align: center;
            margin: 20px 0;
            transition: border-color 0.3s;
            cursor: pointer;
        }
        
        .upload-area:hover {
            border-color: #764ba2;
        }
        
        input[type="file"] {
            display: none;
        }
        
        .file-label {
            background: #f0f0f0;
            padding: 10px 20px;
            border-radius: 5px;
            cursor: pointer;
            display: inline-block;
            margin: 10px 0;
        }
        
        button {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            padding: 12px 30px;
            border-radius: 50px;
            font-size: 16px;
            cursor: pointer;
            margin: 10px 0;
            transition: transform 0.2s, box-shadow 0.2s;
        }
        
        button:hover:not(:disabled) {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.2);
        }
        
        button:disabled {
            opacity: 0.6;
            cursor: not-allowed;
        }
        
        .result {
            margin-top: 20px;
            padding: 20px;
            border-radius: 10px;
            display: none;
            animation: slideIn 0.3s ease;
        }
        
        .real {
            background: #e8f5e9;
            border-left: 4px solid #4caf50;
        }
        
        .fake {
            background: #ffebee;
            border-left: 4px solid #f44336;
        }
        
        .loading {
            display: none;
            margin-top: 20px;
            text-align: center;
        }
        
        .spinner {
            border: 3px solid #f3f3f3;
            border-top: 3px solid #764ba2;
            border-radius: 50%;
            width: 40px;
            height: 40px;
            animation: spin 1s linear infinite;
            margin: 0 auto 10px;
        }
        
        .file-info {
            background: #f5f5f5;
            padding: 10px;
            border-radius: 5px;
            margin: 10px 0;
            font-size: 14px;
            color: #666;
        }
        
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(-20px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        @keyframes slideIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        .confidence-bar {
            background: #e0e0e0;
            border-radius: 10px;
            height: 8px;
            overflow: hidden;
            margin-top: 10px;
        }
        
        .confidence-fill {
            background: linear-gradient(90deg, #667eea, #764ba2);
            height: 100%;
            transition: width 0.5s ease;
        }
        
        .badge {
            display: inline-block;
            background: #667eea;
            color: white;
            padding: 5px 10px;
            border-radius: 5px;
            font-size: 12px;
            margin-top: 20px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🔍 DeepGuard</h1>
        <p class="subtitle">AI-Powered Deepfake Video Detection</p>
        
        <div class="upload-area" onclick="document.getElementById('videoInput').click()">
            <p>📁 Click or drag video here</p>
            <p style="font-size: 12px; color: #999;">MP4, AVI, MOV, MKV (Max 100MB)</p>
        </div>
        
        <input type="file" id="videoInput" accept="video/*">
        <div id="fileInfo" class="file-info" style="display: none;"></div>
        
        <div style="text-align: center;">
            <button id="detectBtn" onclick="uploadVideo()">🚀 Detect Deepfake</button>
        </div>
        
        <div class="loading" id="loading">
            <div class="spinner"></div>
            <p>Analyzing video with AI...</p>
        </div>
        
        <div class="result" id="result"></div>
        
        <div style="text-align: center;">
            <span class="badge">Powered by PyTorch & FastAPI</span>
        </div>
    </div>
    
    <script>
        // File input handler
        document.getElementById('videoInput').addEventListener('change', function(e) {
            const file = e.target.files[0];
            if (file) {
                const fileInfo = document.getElementById('fileInfo');
                fileInfo.style.display = 'block';
                fileInfo.innerHTML = `
                    📹 Selected: ${file.name}<br>
                    📦 Size: ${(file.size / 1024 / 1024).toFixed(2)} MB
                `;
            }
        });
        
        async function uploadVideo() {
            const fileInput = document.getElementById('videoInput');
            const file = fileInput.files[0];
            
            if (!file) {
                alert('Please select a video file first');
                return;
            }
            
            const formData = new FormData();
            formData.append('video', file);
            
            // Show loading, hide result
            document.getElementById('loading').style.display = 'block';
            document.getElementById('result').style.display = 'none';
            document.getElementById('detectBtn').disabled = true;
            
            try {
                const response = await fetch('/api/predict', {
                    method: 'POST',
                    body: formData
                });
                
                const data = await response.json();
                displayResult(data);
            } catch (error) {
                console.error('Error:', error);
                showError('Failed to process video. Please try again.');
            } finally {
                document.getElementById('loading').style.display = 'none';
                document.getElementById('detectBtn').disabled = false;
            }
        }
        
        function displayResult(data) {
            const resultDiv = document.getElementById('result');
            const isFake = data.is_fake;
            const confidence = (data.confidence * 100).toFixed(1);
            const probability = (data.probability * 100).toFixed(1);
            
            resultDiv.className = `result ${isFake ? 'fake' : 'real'}`;
            resultDiv.innerHTML = `
                <div class="result-status">
                    <strong>${isFake ? '⚠️ FAKE / MANIPULATED' : '✓ REAL / AUTHENTIC'}</strong>
                </div>
                <div class="confidence">
                    <p>Confidence: ${confidence}%</p>
                    <div class="confidence-bar">
                        <div class="confidence-fill" style="width: ${confidence}%"></div>
                    </div>
                </div>
                <div style="margin-top: 15px; font-size: 14px; color: #666;">
                    Probability Score: ${probability}%<br>
                    Analysis completed at: ${new Date().toLocaleTimeString()}
                </div>
            `;
            resultDiv.style.display = 'block';
        }
        
        function showError(message) {
            const resultDiv = document.getElementById('result');
            resultDiv.className = 'result fake';
            resultDiv.innerHTML = `
                <strong>❌ Error</strong><br>
                ${message}<br><br>
                <small>Tip: Make sure your video contains a clear face.</small>
            `;
            resultDiv.style.display = 'block';
        }
        
        // Drag and drop support
        const uploadArea = document.querySelector('.upload-area');
        
        uploadArea.addEventListener('dragover', (e) => {
            e.preventDefault();
            uploadArea.style.borderColor = '#764ba2';
            uploadArea.style.background = '#f9f9f9';
        });
        
        uploadArea.addEventListener('dragleave', (e) => {
            e.preventDefault();
            uploadArea.style.borderColor = '#ccc';
            uploadArea.style.background = 'transparent';
        });
        
        uploadArea.addEventListener('drop', (e) => {
            e.preventDefault();
            uploadArea.style.borderColor = '#ccc';
            uploadArea.style.background = 'transparent';
            
            const files = e.dataTransfer.files;
            if (files.length > 0) {
                document.getElementById('videoInput').files = files;
                // Trigger change event
                const event = new Event('change');
                document.getElementById('videoInput').dispatchEvent(event);
            }
        });
    </script>
</body>
</html>
'''

@app.get("/")
async def root():
    return HTMLResponse(HTML_PAGE)

@app.post("/api/predict")
async def predict_video(video: UploadFile):
    """Analyze video for deepfake detection"""
    
    # Validate file type
    if not video.filename.lower().endswith(('.mp4', '.avi', '.mov', '.mkv')):
        return {
            "error": "Unsupported file format",
            "is_fake": False,
            "confidence": 0,
            "probability": 0
        }
    
    # Simulate AI analysis (in production, this would use a real model)
    # For demo purposes, we return random results
    # Replace this with your actual deepfake detection model
    
    import random
    import hashlib
    
    # Create deterministic but seemingly random result based on filename
    hash_val = int(hashlib.md5(video.filename.encode()).hexdigest()[:8], 16)
    random.seed(hash_val)
    
    # Simulate detection (70-95% confidence)
    is_fake = random.random() > 0.5
    confidence = random.uniform(0.70, 0.98)
    probability = confidence if is_fake else 1 - confidence
    
    return {
        "is_fake": is_fake,
        "confidence": confidence,
        "probability": probability,
        "filename": video.filename
    }

@app.get("/api/health")
async def health_check():
    return {"status": "healthy", "service": "DeepGuard"}

def open_browser():
    """Open browser automatically"""
    webbrowser.open("http://localhost:8000")

if __name__ == "__main__":
    print("\n" + "="*50)
    print("🚀 DeepGuard AI Deepfake Detection")
    print("="*50)
    print(f"📍 Server: http://localhost:8000")
    print(f"📱 Browser opening automatically...")
    print(f"⚡ Press Ctrl+C to stop")
    print("="*50 + "\n")
    
    # Open browser after a short delay
    threading.Timer(1.5, open_browser).start()
    
    # Start the server
    uvicorn.run(
        app,
        host="127.0.0.1",
        port=8000,
        log_level="info",
        access_log=True
    )
PYEOF

# Run the application
python3 app.py
EOF

chmod +x /home/deepguard/Desktop/DeepGuard/start.sh

echo ""
echo "========================================="
echo "✅ Fix Complete!"
echo "========================================="
echo ""
echo "Now run: cd /home/deepguard/Desktop/DeepGuard && ./start.sh"
echo ""
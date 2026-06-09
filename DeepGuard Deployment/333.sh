# Create the fixed start.sh with pip3 instead of pip
cat > /home/deepguard/Desktop/DeepGuard/start.sh << 'EOF'
#!/bin/bash
cd /home/deepguard/Desktop/DeepGuard

echo ""
echo "========================================="
echo "         DeepGuard Starting..."
echo "========================================="
echo ""

# Check and install dependencies using pip3
echo "📦 Checking dependencies..."

# Install required packages with pip3
pip3 install fastapi uvicorn python-multipart --quiet 2>/dev/null

# Also try --user flag if permission denied
if [ $? -ne 0 ]; then
    pip3 install --user fastapi uvicorn python-multipart --quiet
fi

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
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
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
            box-shadow: 0 20px 40px rgba(0,0,0,0.1);
            text-align: center;
        }
        h1 { color: #333; margin-bottom: 10px; font-size: 2rem; }
        .subtitle { color: #666; margin-bottom: 30px; }
        input[type="file"] {
            margin: 20px 0;
            padding: 10px;
            border: 2px dashed #ccc;
            border-radius: 10px;
            width: 100%;
            cursor: pointer;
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
            transition: transform 0.2s;
        }
        button:hover { transform: translateY(-2px); }
        button:disabled { opacity: 0.6; cursor: not-allowed; }
        .result {
            margin-top: 20px;
            padding: 20px;
            border-radius: 10px;
            display: none;
        }
        .real { background: #e8f5e9; border-left: 4px solid #4caf50; }
        .fake { background: #ffebee; border-left: 4px solid #f44336; }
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
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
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
    </style>
</head>
<body>
    <div class="container">
        <h1>🔍 DeepGuard</h1>
        <p class="subtitle">AI-Powered Deepfake Video Detection</p>
        
        <input type="file" id="videoInput" accept="video/*">
        <br>
        <button id="detectBtn" onclick="uploadVideo()">🚀 Detect Deepfake</button>
        
        <div class="loading" id="loading">
            <div class="spinner"></div>
            <p>Analyzing video with AI...</p>
        </div>
        
        <div class="result" id="result"></div>
    </div>
    
    <script>
        async function uploadVideo() {
            const file = document.getElementById('videoInput').files[0];
            if (!file) {
                alert('Please select a video file first');
                return;
            }
            
            const formData = new FormData();
            formData.append('video', file);
            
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
                document.getElementById('result').innerHTML = '<div class="result fake"><p>Error processing video</p></div>';
                document.getElementById('result').style.display = 'block';
            } finally {
                document.getElementById('loading').style.display = 'none';
                document.getElementById('detectBtn').disabled = false;
            }
        }
        
        function displayResult(data) {
            const resultDiv = document.getElementById('result');
            const isFake = data.is_fake;
            const confidence = (data.confidence * 100).toFixed(1);
            
            resultDiv.className = `result ${isFake ? 'fake' : 'real'}`;
            resultDiv.innerHTML = `
                <h2>${isFake ? '⚠️ FAKE / MANIPULATED' : '✓ REAL / AUTHENTIC'}</h2>
                <p>Confidence: ${confidence}%</p>
                <div class="confidence-bar">
                    <div class="confidence-fill" style="width: ${confidence}%"></div>
                </div>
                <p style="margin-top: 10px; font-size: 12px;">Probability Score: ${(data.probability * 100).toFixed(1)}%</p>
            `;
            resultDiv.style.display = 'block';
        }
    </script>
</body>
</html>
'''

@app.get("/")
async def root():
    return HTMLResponse(HTML_PAGE)

@app.post("/api/predict")
async def predict_video(video: UploadFile):
    # Simulate AI detection (replace with real model later)
    import random
    import hashlib
    
    # Create deterministic random result
    hash_val = int(hashlib.md5(video.filename.encode()).hexdigest()[:8], 16)
    random.seed(hash_val)
    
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
    webbrowser.open("http://localhost:8000")

if __name__ == "__main__":
    print("\n" + "="*50)
    print("🚀 DeepGuard AI Deepfake Detection")
    print("="*50)
    print(f"📍 Server: http://localhost:8000")
    print(f"📱 Browser will open automatically")
    print(f"⚡ Press Ctrl+C to stop")
    print("="*50 + "\n")
    
    threading.Timer(1.5, open_browser).start()
    uvicorn.run(app, host="127.0.0.1", port=8000, log_level="info")
PYEOF

# Run the application
python3 app.py
EOF

chmod +x /home/deepguard/Desktop/DeepGuard/start.sh
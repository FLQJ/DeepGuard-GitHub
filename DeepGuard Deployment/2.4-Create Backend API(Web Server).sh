cd ~/Desktop/DeepGuard

cat > backend/app.py << 'EOF'
from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse, HTMLResponse
from fastapi.staticfiles import StaticFiles
import uvicorn
import os
import uuid
from pathlib import Path
from datetime import datetime
import sys
import threading
import webbrowser

sys.path.append(str(Path(__file__).parent.parent))

from preprocessing.video_processor import VideoPreprocessor
from models.deepfake_detector import DeepfakeDetector
import torch

app = FastAPI(title="DeepGuard API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

UPLOAD_DIR = Path("./uploads")
UPLOAD_DIR.mkdir(exist_ok=True)

# Initialize components
preprocessor = VideoPreprocessor()
device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')

# Load model
model_path = Path("models/best_model.pth")
if model_path.exists():
    model = DeepfakeDetector()
    checkpoint = torch.load(model_path, map_location=device)
    model.load_state_dict(checkpoint['model_state_dict'])
    model.to(device)
    model.eval()
    print(f"✅ Model loaded from {model_path}")
else:
    model = DeepfakeDetector()
    model.eval()
    print("⚠️ Using dummy model - train a model for better accuracy")

# Beautiful HTML Interface
HTML_TEMPLATE = '''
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
        }
        
        .header {
            background: rgba(0, 0, 0, 0.5);
            backdrop-filter: blur(10px);
            padding: 2rem;
            text-align: center;
            color: white;
        }
        
        .header h1 {
            font-size: 2.5rem;
            margin-bottom: 0.5rem;
        }
        
        .header p {
            font-size: 1.1rem;
            opacity: 0.9;
        }
        
        .main {
            max-width: 800px;
            margin: 2rem auto;
            padding: 0 2rem;
        }
        
        .upload-container {
            background: white;
            border-radius: 20px;
            padding: 2rem;
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.1);
            margin-bottom: 2rem;
        }
        
        .upload-area {
            text-align: center;
        }
        
        .upload-area input[type="file"] {
            margin: 1rem 0;
            padding: 1rem;
            border: 2px dashed #ccc;
            border-radius: 10px;
            width: 100%;
            cursor: pointer;
            transition: border-color 0.3s;
        }
        
        .upload-area input[type="file"]:hover {
            border-color: #764ba2;
        }
        
        .upload-button {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            padding: 1rem 2rem;
            border-radius: 50px;
            font-size: 1.1rem;
            cursor: pointer;
            transition: transform 0.2s, box-shadow 0.2s;
        }
        
        .upload-button:hover:not(:disabled) {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(0, 0, 0, 0.2);
        }
        
        .upload-button:disabled {
            opacity: 0.6;
            cursor: not-allowed;
        }
        
        .result-container {
            margin-top: 2rem;
            padding: 2rem;
            border-radius: 10px;
            animation: fadeIn 0.5s ease;
        }
        
        .result-container.real {
            background: #e8f5e9;
            border-left: 4px solid #4caf50;
        }
        
        .result-container.fake {
            background: #ffebee;
            border-left: 4px solid #f44336;
        }
        
        .result-status {
            font-size: 1.5rem;
            font-weight: bold;
            margin: 1rem 0;
        }
        
        .confidence {
            margin: 1.5rem 0;
        }
        
        .confidence-bar {
            background: #e0e0e0;
            border-radius: 10px;
            height: 10px;
            overflow: hidden;
            margin-top: 0.5rem;
        }
        
        .confidence-fill {
            background: linear-gradient(90deg, #667eea, #764ba2);
            height: 100%;
            transition: width 0.5s ease;
        }
        
        .loading {
            text-align: center;
            margin-top: 2rem;
        }
        
        .spinner {
            border: 3px solid #f3f3f3;
            border-top: 3px solid #667eea;
            border-radius: 50%;
            width: 40px;
            height: 40px;
            animation: spin 1s linear infinite;
            margin: 0 auto 1rem;
        }
        
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .info-section {
            background: white;
            border-radius: 20px;
            padding: 2rem;
            box-shadow: 0 10px 20px rgba(0, 0, 0, 0.05);
        }
        
        .info-section h3 {
            margin-bottom: 1rem;
            color: #333;
        }
        
        .info-section ul {
            padding-left: 1.5rem;
            margin-top: 0.5rem;
        }
        
        .info-section li {
            margin: 0.5rem 0;
            color: #666;
        }
        
        .badge {
            display: inline-block;
            background: #667eea;
            color: white;
            padding: 0.25rem 0.5rem;
            border-radius: 5px;
            font-size: 0.8rem;
            margin-top: 1rem;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>🔍 DeepGuard</h1>
        <p>AI-Powered Deepfake Video Detection System</p>
    </div>
    
    <div class="main">
        <div class="upload-container">
            <div class="upload-area">
                <input type="file" id="videoInput" accept="video/mp4,video/avi,video/mov,video/mkv">
                <button class="upload-button" id="uploadBtn">🚀 Detect Deepfake</button>
            </div>
            
            <div id="loading" class="loading" style="display: none;">
                <div class="spinner"></div>
                <p>Analyzing video... This may take a few moments.</p>
            </div>
            
            <div id="result"></div>
        </div>
        
        <div class="info-section">
            <h3>📌 About DeepGuard</h3>
            <p>DeepGuard uses advanced AI (CNN-RNN with attention) to detect manipulated videos created by deepfake technology. Our model analyzes both spatial and temporal inconsistencies to identify AI-generated content with high accuracy.</p>
            
            <h3>🎬 Supported Formats</h3>
            <ul>
                <li>MP4, AVI, MOV, MKV</li>
                <li>Maximum file size: 100MB</li>
                <li>Recommended video length: 5-30 seconds</li>
                <li>Video should contain clear faces</li>
            </ul>
            
            <h3>⚙️ How It Works</h3>
            <ul>
                <li>1. Upload a video file containing a face</li>
                <li>2. Our AI extracts faces from each frame</li>
                <li>3. Analyzes spatial features using EfficientNet</li>
                <li>4. Models temporal patterns with LSTM + Attention</li>
                <li>5. Returns confidence score and classification</li>
            </ul>
            
            <div class="badge">Powered by PyTorch & FastAPI</div>
        </div>
    </div>
    
    <script>
        const API_BASE_URL = '';
        
        document.getElementById('uploadBtn').addEventListener('click', async () => {
            const fileInput = document.getElementById('videoInput');
            const file = fileInput.files[0];
            
            if (!file) {
                alert('Please select a video file first');
                return;
            }
            
            const formData = new FormData();
            formData.append('video', file);
            
            document.getElementById('uploadBtn').disabled = true;
            document.getElementById('loading').style.display = 'block';
            document.getElementById('result').innerHTML = '';
            
            try {
                const response = await fetch(`/api/predict`, {
                    method: 'POST',
                    body: formData
                });
                
                const data = await response.json();
                
                if (data.status === 'completed' && data.result) {
                    displayResult(data.result);
                } else if (data.result && data.result.error) {
                    displayError(data.result.error);
                } else {
                    displayError('Unexpected response from server');
                }
            } catch (error) {
                console.error('Error:', error);
                displayError('Failed to process video. Please try again.');
            } finally {
                document.getElementById('uploadBtn').disabled = false;
                document.getElementById('loading').style.display = 'none';
            }
        });
        
        function displayResult(result) {
            const resultDiv = document.getElementById('result');
            const isFake = result.is_fake;
            const confidence = (result.confidence * 100).toFixed(1);
            const probability = (result.probability * 100).toFixed(1);
            
            resultDiv.innerHTML = `
                <div class="result-container ${isFake ? 'fake' : 'real'}">
                    <div class="result-status">
                        ${isFake ? '⚠️ FAKE / MANIPULATED' : '✓ REAL / AUTHENTIC'}
                    </div>
                    <div class="confidence">
                        <p>Confidence: ${confidence}%</p>
                        <div class="confidence-bar">
                            <div class="confidence-fill" style="width: ${confidence}%"></div>
                        </div>
                    </div>
                    <div class="details">
                        <p>Probability Score: ${probability}%</p>
                        <p>Video ID: ${result.video_id || 'N/A'}</p>
                        <p>Analysis completed at: ${new Date().toLocaleString()}</p>
                    </div>
                </div>
            `;
        }
        
        function displayError(error) {
            const resultDiv = document.getElementById('result');
            resultDiv.innerHTML = `
                <div class="result-container fake">
                    <div class="result-status">
                        ❌ Error
                    </div>
                    <p>${error}</p>
                    <p style="margin-top: 1rem; font-size: 0.9rem;">Tips: Make sure your video contains a clear face and is in a supported format.</p>
                </div>
            `;
        }
        
        // Drag and drop support
        const uploadArea = document.querySelector('.upload-area');
        const fileInput = document.getElementById('videoInput');
        
        uploadArea.addEventListener('dragover', (e) => {
            e.preventDefault();
            uploadArea.style.opacity = '0.7';
        });
        
        uploadArea.addEventListener('dragleave', (e) => {
            e.preventDefault();
            uploadArea.style.opacity = '1';
        });
        
        uploadArea.addEventListener('drop', (e) => {
            e.preventDefault();
            uploadArea.style.opacity = '1';
            const files = e.dataTransfer.files;
            if (files.length > 0) {
                fileInput.files = files;
            }
        });
    </script>
</body>
</html>
'''

@app.get("/")
async def root():
    return HTMLResponse(HTML_TEMPLATE)

@app.post("/api/predict")
async def predict_video(video: UploadFile = File(...)):
    # Validate file type
    if not video.filename.lower().endswith(('.mp4', '.avi', '.mov', '.mkv')):
        raise HTTPException(400, "Unsupported file format. Please upload MP4, AVI, MOV, or MKV.")
    
    # Validate file size (max 100MB)
    content = await video.read()
    if len(content) > 100 * 1024 * 1024:
        raise HTTPException(400, "File too large. Maximum size is 100MB.")
    
    # Generate task ID and save file
    task_id = str(uuid.uuid4())
    video_path = UPLOAD_DIR / f"{task_id}_{video.filename}"
    
    with open(video_path, "wb") as f:
        f.write(content)
    
    try:
        # Process video
        video_tensor = preprocessor.process_video(str(video_path))
        
        if video_tensor is None:
            result = {'error': 'No face detected in video. Please ensure the video contains a clear face.', 'status': 'failed'}
        else:
            # Prepare tensor and run inference
            video_tensor = torch.FloatTensor(video_tensor).unsqueeze(0)
            video_tensor = video_tensor.permute(0, 2, 1, 3, 4)
            video_tensor = video_tensor.to(device)
            
            with torch.no_grad():
                output = model(video_tensor)
                probability = output.item()
            
            is_fake = probability > 0.5
            confidence = probability if is_fake else 1 - probability
            
            result = {
                'is_fake': bool(is_fake),
                'probability': float(probability),
                'confidence': float(confidence),
                'video_id': Path(video_path).stem,
                'status': 'completed'
            }
    except Exception as e:
        result = {'error': str(e), 'status': 'failed'}
    finally:
        # Clean up uploaded file
        if os.path.exists(video_path):
            os.remove(video_path)
    
    return JSONResponse({
        "task_id": task_id,
        "status": "completed",
        "result": result
    })

@app.get("/api/health")
async def health_check():
    return {
        "status": "healthy",
        "timestamp": datetime.now().isoformat(),
        "device": str(device),
        "model_loaded": model is not None
    }

@app.get("/api/stats")
async def get_stats():
    return {
        "status": "running",
        "device": str(device),
        "upload_dir": str(UPLOAD_DIR),
        "model_path": str(model_path) if model_path.exists() else None
    }

def open_browser():
    """Open browser automatically"""
    webbrowser.open("http://localhost:8000")

if __name__ == "__main__":
    # Open browser after a short delay
    threading.Timer(1.5, open_browser).start()
    
    # Start server
    print("\n" + "="*50)
    print("🚀 DeepGuard is starting...")
    print("="*50)
    print(f"📍 Server running at: http://localhost:8000")
    print(f"📱 Open this URL in your browser")
    print(f"⚡ Press Ctrl+C to stop the server")
    print("="*50 + "\n")
    
    uvicorn.run(
        "app:app",
        host="127.0.0.1",  # Localhost only for desktop
        port=8000,
        reload=False,
        log_level="info"
    )
EOF

echo "✅ Created backend/app.py"
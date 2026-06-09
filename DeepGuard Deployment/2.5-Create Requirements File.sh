cd ~/Desktop/DeepGuard

cat > requirements.txt << 'EOF'
# Core dependencies
torch>=1.10.0
torchvision>=0.11.0

# Computer Vision
opencv-python>=4.5.5
mtcnn>=0.1.1

# Web Framework
fastapi>=0.85.0
uvicorn[standard]>=0.18.0
python-multipart>=0.0.5

# Utilities
numpy>=1.21.0
pillow>=8.0.0
EOF

echo "✅ Created requirements.txt"
# Fix for username: deepguard
cd /home/deepguard/Desktop/DeepGuard

# Install all required packages
echo "Installing FastAPI and dependencies..."
pip3 install fastapi uvicorn python-multipart

# If pip3 doesn't work, try pip
if [ $? -ne 0 ]; then
    pip install fastapi uvicorn python-multipart
fi

# Also install other useful packages
pip3 install opencv-python pillow numpy 2>/dev/null

echo "✅ Dependencies installed"
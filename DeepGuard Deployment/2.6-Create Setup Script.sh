cd ~/Desktop/DeepGuard

cat > setup.sh << 'EOF'
#!/bin/bash

echo "========================================="
echo "DeepGuard Setup Script"
echo "========================================="

# Create virtual environment
echo "📦 Creating Python virtual environment..."
python3 -m venv venv

# Activate virtual environment
source venv/bin/activate

# Upgrade pip
echo "⬆️ Upgrading pip..."
pip install --upgrade pip

# Install dependencies
echo "📥 Installing dependencies..."
pip install -r requirements.txt

# Create dummy model for testing
echo "🤖 Creating dummy model..."
python3 -c "
import torch
import sys
sys.path.append('.')
from models.deepfake_detector import DeepfakeDetector
model = DeepfakeDetector()
torch.save({'model_state_dict': model.state_dict()}, 'models/best_model.pth')
print('✅ Dummy model created at models/best_model.pth')
"

echo ""
echo "✅ Setup complete!"
echo ""
echo "To start DeepGuard, run:"
echo "  cd ~/Desktop/DeepGuard"
echo "  source venv/bin/activate"
echo "  python3 backend/app.py"
echo ""
echo "Or simply double-click the 'start.sh' script on your Desktop"
EOF

chmod +x setup.sh

echo "✅ Created setup.sh"
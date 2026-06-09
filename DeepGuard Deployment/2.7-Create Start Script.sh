cd ~/Desktop/DeepGuard

cat > start.sh << 'EOF'
#!/bin/bash

cd ~/Desktop/DeepGuard

# Activate virtual environment
source venv/bin/activate

# Start the server
python3 backend/app.py

# Keep terminal open
read -p "Press Enter to exit..."
EOF

chmod +x start.sh

echo "✅ Created start.sh"
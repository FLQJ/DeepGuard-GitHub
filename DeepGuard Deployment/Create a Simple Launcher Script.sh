cd ~/Desktop

# Create a launcher script
cat > Run-DeepGuard.sh << 'EOF'
#!/bin/bash
cd ~/Desktop/DeepGuard
source venv/bin/activate
python3 backend/app.py
EOF

chmod +x Run-DeepGuard.sh

# Create a terminal launcher
cat > DeepGuard-Launcher.desktop << 'EOF'
[Desktop Entry]
Version=1.0
Name=DeepGuard
Comment=Launch DeepGuard Deepfake Detector
Exec=gnome-terminal -- bash -c "cd /home/ubuntu/Desktop/DeepGuard && ./start.sh; exec bash"
Icon=utilities-terminal
Terminal=false
Type=Application
Categories=Application;
EOF

chmod +x DeepGuard-Launcher.desktop

echo "✅ Created 'Run-DeepGuard.sh' - double-click this file"
echo "✅ Created 'DeepGuard-Launcher.desktop' - alternative launcher"
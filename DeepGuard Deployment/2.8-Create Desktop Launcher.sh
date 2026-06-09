cd ~/Desktop

cat > DeepGuard.desktop << 'EOF'
[Desktop Entry]
Name=DeepGuard
Comment=AI-Powered Deepfake Detection System
Exec=/home/ubuntu/Desktop/DeepGuard/start.sh
Icon=/home/ubuntu/Desktop/DeepGuard/icon.png
Terminal=true
Type=Application
Categories=Utility;Application;
EOF

chmod +x DeepGuard.desktop

echo "✅ Created Desktop launcher"
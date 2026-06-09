cat > /home/deepguard/Desktop/DeepGuard-Professional.desktop << 'EOF'
[Desktop Entry]
Name=DeepGuard Pro
Comment=Professional Deepfake Detection
Exec=gnome-terminal -- bash -c "cd /home/deepguard/Desktop/DeepGuard && python3 deepguard_ui.py; exec bash"
Icon=utilities-terminal
Terminal=true
Type=Application
Categories=Application;
EOF

chmod +x /home/deepguard/Desktop/DeepGuard-Professional.desktop

echo "✅ Desktop launcher created"
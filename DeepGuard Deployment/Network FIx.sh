# Check your internet connection
ping -c 4 8.8.8.8

# If that works but Ubuntu repositories don't, fix DNS
sudo bash -c 'cat > /etc/resolv.conf << EOF
nameserver 8.8.8.8
nameserver 8.8.4.4
EOF'

# Test DNS resolution
nslookup us.archive.ubuntu.com
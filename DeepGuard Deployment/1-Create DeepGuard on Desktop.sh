# Navigate to Desktop
cd ~/Desktop

# Create DeepGuard project folder
mkdir -p DeepGuard
cd DeepGuard

# Create all necessary directories
mkdir -p {models,preprocessing,training,configs,backend,tests,uploads,checkpoints,logs,data,frontend}
mkdir -p data/{train,val,test}/{real,fake}

echo "✅ DeepGuard folder created on Desktop at: ~/Desktop/DeepGuard"
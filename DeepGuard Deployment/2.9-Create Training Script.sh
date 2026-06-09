cd ~/Desktop/DeepGuard

cat > train_model.sh << 'EOF'
#!/bin/bash

cd ~/Desktop/DeepGuard
source venv/bin/activate

echo "========================================="
echo "DeepGuard Model Training"
echo "========================================="
echo ""
echo "To train a real model:"
echo "1. Place training videos in:"
echo "   - data/train/real/  (authentic videos)"
echo "   - data/train/fake/  (deepfake videos)"
echo ""
echo "2. Place validation videos in:"
echo "   - data/val/real/"
echo "   - data/val/fake/"
echo ""
echo "3. Run the training script"
echo ""

# Create training script if not exists
if [ ! -f training/train_real.py ]; then
    cat > training/train_real.py << 'TRAINEOF'
import torch
from torch.utils.data import DataLoader
from pathlib import Path
import sys
sys.path.append(str(Path(__file__).parent.parent))

from preprocessing.video_processor import VideoPreprocessor
from preprocessing.process_dataset import DeepfakeDataset, get_augmentations
from training.trainer import DeepfakeTrainer
from models.deepfake_detector import DeepfakeDetector

def train_with_real_data():
    print("Loading datasets...")
    preprocessor = VideoPreprocessor()
    
    # Load datasets
    train_dataset = DeepfakeDataset(
        data_dir="./data/train",
        metadata_file="./data/train_metadata.csv",
        preprocessor=preprocessor,
        transform=get_augmentations(),
        is_train=True
    )
    
    val_dataset = DeepfakeDataset(
        data_dir="./data/val",
        metadata_file="./data/val_metadata.csv",
        preprocessor=preprocessor,
        transform=None,
        is_train=False
    )
    
    train_loader = DataLoader(train_dataset, batch_size=8, shuffle=True)
    val_loader = DataLoader(val_dataset, batch_size=8, shuffle=False)
    
    device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
    model = DeepfakeDetector()
    
    trainer = DeepfakeTrainer(model, device)
    trainer.train(train_loader, val_loader)
    
    print("Training complete!")

if __name__ == "__main__":
    train_with_real_data()
TRAINEOF
fi

echo "To train with real data, first create metadata:"
echo "  python3 -c \"from preprocessing.process_dataset import create_metadata_from_directory; create_metadata_from_directory('./data/train', './data/train_metadata.csv')\""
echo ""
echo "Then run: python3 training/train_real.py"
TRAINEOF

chmod +x train_model.sh

echo "✅ Created train_model.sh"
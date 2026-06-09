cd ~/Desktop/DeepGuard

cat > configs/train_config.yaml << 'EOF'
model:
  name: "EfficientNet-LSTM-Attention"
  num_classes: 1
  dropout: 0.3
  pretrained: true

training:
  batch_size: 8
  num_epochs: 20
  learning_rate: 0.0001
  weight_decay: 0.01
  num_workers: 4
  
data:
  train_split: 0.7
  val_split: 0.15
  test_split: 0.15
  target_frames: 30
  img_size: 224
  
loss:
  lambda_contrastive: 0.1
  temperature: 0.1

optimizer:
  type: "AdamW"
  scheduler: "CosineAnnealingWarmRestarts"
  T_0: 5
  T_mult: 2

logging:
  wandb_project: "deepguard"
  log_interval: 10
  save_dir: "./checkpoints"
EOF

echo "✅ Created configs/train_config.yaml"
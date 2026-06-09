cd ~/Desktop/DeepGuard

cat > models/deepfake_detector.py << 'EOF'
import torch
import torch.nn as nn
import torch.nn.functional as F
from torchvision import models

class SpatialFeatureExtractor(nn.Module):
    def __init__(self, pretrained=True):
        super(SpatialFeatureExtractor, self).__init__()
        self.backbone = models.efficientnet_b0(pretrained=pretrained)
        self.feature_dim = self.backbone.classifier[1].in_features
        self.backbone.classifier = nn.Identity()
        self._freeze_early_layers()
    
    def _freeze_early_layers(self):
        for param in self.backbone.features[:10].parameters():
            param.requires_grad = False
    
    def forward(self, x):
        batch_size, frames, channels, height, width = x.shape
        x = x.view(batch_size * frames, channels, height, width)
        features = self.backbone(x)
        features = features.view(batch_size, frames, self.feature_dim)
        return features

class TemporalModeling(nn.Module):
    def __init__(self, input_dim, hidden_dim=512, num_layers=2, dropout=0.3):
        super(TemporalModeling, self).__init__()
        self.lstm = nn.LSTM(
            input_size=input_dim,
            hidden_size=hidden_dim,
            num_layers=num_layers,
            batch_first=True,
            dropout=dropout,
            bidirectional=True
        )
        self.attention = nn.Sequential(
            nn.Linear(hidden_dim * 2, 128),
            nn.Tanh(),
            nn.Linear(128, 1)
        )
        self.hidden_dim = hidden_dim * 2
    
    def forward(self, x):
        lstm_out, (hidden, cell) = self.lstm(x)
        attention_weights = self.attention(lstm_out)
        attention_weights = F.softmax(attention_weights, dim=1)
        attended_features = torch.sum(attention_weights * lstm_out, dim=1)
        return attended_features, attention_weights

class DeepfakeDetector(nn.Module):
    def __init__(self, num_classes=1, dropout=0.3):
        super(DeepfakeDetector, self).__init__()
        self.spatial_extractor = SpatialFeatureExtractor(pretrained=True)
        self.temporal_model = TemporalModeling(
            input_dim=self.spatial_extractor.feature_dim,
            hidden_dim=512,
            num_layers=2,
            dropout=dropout
        )
        self.classifier = nn.Sequential(
            nn.Linear(self.temporal_model.hidden_dim, 256),
            nn.ReLU(),
            nn.Dropout(dropout),
            nn.Linear(256, 128),
            nn.ReLU(),
            nn.Dropout(dropout),
            nn.Linear(128, num_classes),
            nn.Sigmoid()
        )
    
    def forward(self, x, return_features=False):
        spatial_features = self.spatial_extractor(x)
        temporal_features, attention_weights = self.temporal_model(spatial_features)
        output = self.classifier(temporal_features)
        if return_features:
            return output, temporal_features
        return output

class HybridLoss(nn.Module):
    def __init__(self, lambda_contrastive=0.1, temperature=0.1):
        super(HybridLoss, self).__init__()
        self.bce = nn.BCELoss()
        self.lambda_contrastive = lambda_contrastive
        self.temperature = temperature
    
    def forward(self, predictions, targets, features=None):
        bce_loss = self.bce(predictions, targets)
        if features is not None:
            contrastive_loss = self.compute_contrastive_loss(features, targets)
            total_loss = bce_loss + self.lambda_contrastive * contrastive_loss
            return total_loss, bce_loss, contrastive_loss
        return bce_loss, bce_loss, torch.tensor(0.0)
    
    def compute_contrastive_loss(self, features, targets):
        features = F.normalize(features, dim=1)
        similarity = torch.mm(features, features.t()) / self.temperature
        targets = targets.squeeze()
        positive_mask = torch.eq(targets.unsqueeze(1), targets.unsqueeze(0)).float()
        positive_mask.fill_diagonal_(0)
        exp_sim = torch.exp(similarity)
        positive_sum = torch.sum(positive_mask * exp_sim, dim=1)
        all_sum = torch.sum(exp_sim, dim=1)
        loss = -torch.log(positive_sum / (all_sum + 1e-8))
        loss = loss[positive_mask.sum(dim=1) > 0].mean()
        return loss if not torch.isnan(loss) else torch.tensor(0.0, device=features.device)
EOF

echo "✅ Created models/deepfake_detector.py"
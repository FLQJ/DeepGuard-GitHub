cd ~/Desktop/DeepGuard

cat > preprocessing/video_processor.py << 'EOF'
import cv2
import numpy as np
from mtcnn import MTCNN
from typing import List
import os

class VideoPreprocessor:
    def __init__(self, target_frames=30, target_size=(224, 224)):
        self.target_frames = target_frames
        self.target_size = target_size
        self.face_detector = MTCNN()
    
    def extract_frames(self, video_path: str) -> List[np.ndarray]:
        frames = []
        cap = cv2.VideoCapture(video_path)
        total_frames = int(cap.get(cv2.CAP_PROP_FRAME_COUNT))
        if total_frames == 0:
            cap.release()
            return frames
        frame_interval = max(1, total_frames // self.target_frames)
        frame_count = 0
        
        while True:
            ret, frame = cap.read()
            if not ret:
                break
            if frame_count % frame_interval == 0:
                frames.append(frame)
            frame_count += 1
            if len(frames) >= self.target_frames:
                break
        
        cap.release()
        return frames
    
    def detect_and_align_faces(self, frames: List[np.ndarray]) -> np.ndarray:
        aligned_faces = []
        
        for frame in frames:
            rgb_frame = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
            detections = self.face_detector.detect_faces(rgb_frame)
            
            if not detections:
                continue
            
            largest_face = max(detections, key=lambda x: x['box'][2] * x['box'][3])
            x, y, w, h = largest_face['box']
            
            padding = 20
            x = max(0, x - padding)
            y = max(0, y - padding)
            w = min(frame.shape[1] - x, w + 2*padding)
            h = min(frame.shape[0] - y, h + 2*padding)
            
            face = frame[y:y+h, x:x+w]
            face_resized = cv2.resize(face, self.target_size)
            face_normalized = face_resized / 255.0
            aligned_faces.append(face_normalized)
        
        if len(aligned_faces) == 0:
            return None
        
        while len(aligned_faces) < self.target_frames:
            aligned_faces.append(aligned_faces[-1])
        
        if len(aligned_faces) > self.target_frames:
            aligned_faces = aligned_faces[:self.target_frames]
        
        return np.array(aligned_faces)
    
    def process_video(self, video_path: str) -> np.ndarray:
        if not os.path.exists(video_path):
            return None
        frames = self.extract_frames(video_path)
        if len(frames) == 0:
            return None
        aligned_faces = self.detect_and_align_faces(frames)
        return aligned_faces
EOF

echo "✅ Created preprocessing/video_processor.py"
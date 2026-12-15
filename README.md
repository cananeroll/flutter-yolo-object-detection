# Flutter YOLO Object Detection 

This project is a mobile object detection app built with Flutter that identifies people and vehicles using a custom-trained YOLOv8 model.

## How It Works 
* **Dataset & Training:** I annotated the images using CVAT and trained a custom YOLOv8 model on the dataset , then exported it to TensorFlow Lite ('best.tflite') for mobile use .
* **Image Selection:** Users can pick a photo directly from their phone's gallery.
* **Detection & Counting:** The app runs the TFLite model on the selected image , draws bounding boxes around detected people and vehicles, and displays the total count for each class on the 
screen.

## Tools Used
* Flutter & Dart
* Ultralytics YOLOv8 (TensorFlow Lite)
* CVAT (for data annotation)

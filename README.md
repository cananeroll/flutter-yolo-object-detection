# Flutter YOLO Object Detection 

This project is a mobile object detection app built with Flutter that identifies people and vehicles using a custom-trained YOLO11n model.

## How It Works 
* **Dataset & Training:** I annotated the images using CVAT and trained a custom YOLO11n model on the dataset , then exported it to TensorFlow Lite ('best.tflite') for mobile use .
* **Image Selection:** Users can pick a photo directly from their phone's gallery.
* **Detection & Counting:** The app runs the TFLite model on the selected image , draws bounding boxes around detected people and vehicles, and displays the total count for each class on the 
screen.

## Tools Used
* Flutter & Dart
* Ultralytics YOLO11n (TensorFlow Lite)
* CVAT (for data annotation)

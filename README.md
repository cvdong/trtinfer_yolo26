# New tensorrt package, easy to integrate many tasks

- Easily implement producer-consumer models for various tasks and perform high-performance inference
- No complex packaging, no coupling!

# For the Yolo-Demo

- Currently supports Yolo series 3/4/5/x/7/8/26
- YoloV8-Segment is supported
- YoloV26 is an end-to-end model (no NMS required)
- 🚀 Pre-processing about 1ms
- 🚀 Post-processing about 0.5ms
- 🚀 YOLO26s: 1.736ms (575.9 FPS) with FP16
- 🚀 YOLOv8s: 1.511ms (662.0 FPS) with FP16
  ![](bus.jpg)

# Description

- cpm.hpp Producer-consumer model
  - For direct inference tasks, cpm.hpp can be turned into an automatic multi-batch producer-consumer model
- infer.hpp A repackaging of tensorRT. Simple interface
- yolo.hpp Wrapper for yolo tasks. Based on infer.hpp

### Inference flow of trt

### step1 Compile the model, e.g.

`trtexec --onnx=yolov5s.onnx --saveEngine=yolov5s.engine`

### step2: Use infer inference

```c++
model = trt::load("yolov5s.engine");
... preprocess ...

// Configure the dynamic batch size.
auto dims = model->static_dims();
dims[0] = batch;
model->set_run_dims(dims);
model->forward({input_device, output_device}, stream);

... postprocess ...
```

### step2: Use yolo inference

```c++
cv::Mat image = cv::imread("image.jpg");
auto model = yolo::load("yolov5s.engine");
auto objs = model->forward(yolo::Image(image.data, image.cols, image.rows));
// use objs to draw to image. 
```

### YOLO26 (End-to-End) Example

```c++
cv::Mat image = cv::imread("image.jpg");
auto model = yolo::load("yolo26s.engine", yolo::Type::V26);
auto objs = model->forward(yolo::Image(image.data, image.cols, image.rows));
// YOLO26 is end-to-end, no NMS post-processing needed
```

# Use of CPM (wrapping the inference as producer-consumer)

```c++
cpm::Instance<yolo::BoxArray, yolo::Image, yolo::Infer> cpmi;
cpmi.start([]{
    return yolo::load("yolov5s.engine", yolo::Type::V5);
}, batch);

auto result_futures = cpmi.commits(images);
for(auto& fut : result_futures){
    auto objs = fut.get();
    ... process ...
}
```

# Build & Deployment

## Prerequisites

- CUDA 11.7+
- TensorRT 8.6+
- OpenCV 4.x
- GCC with C++11 support

TRT10 以上版本  yolo26 可能更快，那就需要自己尝试了！

## Build

```bash
make clean && make
```

## Model Preparation

```bash
# Convert ONNX to TensorRT engine
trtexec --onnx=yolov8s.onnx --saveEngine=yolov8s.engine --fp16
trtexec --onnx=yolo26s.onnx --saveEngine=yolo26s.engine --fp16
```

## Run Tests

```bash
cd workspace
../pro
```

# Performance Comparison (3090-FP16)

| Model   | Inference Time | FPS   | Features           |
| ------- | -------------- | ----- | ------------------ |
| YOLOv8s | 1.511 ms       | 662.0 | Requires NMS       |
| YOLO26s | 1.736 ms       | 575.9 | End-to-end, No NMS |


参考：
https://github.com/shouxieai/infer

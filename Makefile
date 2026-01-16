cc        := g++
nvcc      := /usr/local/cuda-11.7/bin/nvcc

# CUDA 11.7
cuda_home := /usr/local/cuda-11.7

# TensorRT (使用本地安装)
tensorrt_home := /home/xxx/env/env

# OpenCV 
opencv_inc := /usr/local/include/opencv4
opencv_lib := /usr/local/lib

include_paths := src \
			$(opencv_inc) \
			$(tensorrt_home)/include/tensorRT \
			$(cuda_home)/include

library_paths := $(opencv_lib) \
			$(tensorrt_home)/lib64 \
			$(cuda_home)/lib64

link_librarys := opencv_core opencv_imgproc opencv_videoio opencv_imgcodecs \
			nvinfer nvinfer_plugin nvonnxparser \
			cuda cublas cudart cudnn \
			stdc++ dl

cppstrict := -Wall -Wextra -Wno-deprecated-declarations -Wno-unused-parameter
custrict  := 
cpp_compile_flags := -std=c++11 -fPIC -g -fopenmp $(cppstrict) -O0
cu_compile_flags  := -std=c++11 $(custrict) -O0 -Xcompiler "$(cpp_compile_flags)"
link_flags        := -pthread -fopenmp -Wl,-rpath='$$ORIGIN'

# 构建目录
build_dir := build

# 源文件
cpp_srcs := $(wildcard src/*.cpp)
cu_srcs  := $(wildcard src/*.cu)

# 目标文件 (放到build目录)
cpp_objs := $(patsubst src/%.cpp,$(build_dir)/%.o,$(cpp_srcs))
cu_objs  := $(patsubst src/%.cu,$(build_dir)/%.o,$(cu_srcs))

# 编译选项
inc_flags := $(addprefix -I, $(include_paths))
lib_flags := $(addprefix -L, $(library_paths))
link_flags += $(addprefix -l, $(link_librarys))

# 目标
TARGET := pro

all: $(TARGET)

$(TARGET): $(cpp_objs) $(cu_objs)
	$(cc) -o $@ $^ $(lib_flags) $(link_flags)

$(build_dir)/%.o: src/%.cpp | $(build_dir)
	$(cc) $(cpp_compile_flags) $(inc_flags) -c $< -o $@

$(build_dir)/%.o: src/%.cu | $(build_dir)
	$(nvcc) $(cu_compile_flags) $(inc_flags) -c $< -o $@

$(build_dir):
	mkdir -p $(build_dir)

clean:
	rm -rf $(build_dir) $(TARGET)

run: $(TARGET)
	./$(TARGET)

.PHONY: all clean run
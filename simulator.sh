#! /bin/bash

docker run --rm -it --name=gz-sim-container -e DISPLAY="$DISPLAY" -v /tmp/.X11-unix:/tmp/.X11-unix --gpus all -e NVIDIA_DRIVER_CAPABILITIES=all gz-sim
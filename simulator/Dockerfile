FROM ubuntu:24.04

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive
ARG GZ_VERSION=harmonic
ARG CMAKE_GENERATOR=Ninja
ARG ARDUPILOT_GAZEBO_SHA=f116b03552d05c8d0b0bed5ed67033a1183121d1
ARG USERNAME=non-root-user

RUN apt-get update && apt-get install -y --no-install-recommends\
        curl \
        ca-certificates \
        lsb-release \
        gnupg \
        sudo \
        adduser \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://packages.osrfoundation.org/gazebo.gpg  \
        --output /usr/share/keyrings/pkgs-osrf-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/pkgs-osrf-archive-keyring.gpg] https://packages.osrfoundation.org/gazebo/ubuntu-stable $(lsb_release -cs) main"  \
        > /etc/apt/sources.list.d/gazebo-stable.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends gz-${GZ_VERSION} \
    && rm -rf /var/lib/apt/lists/*

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    rapidjson-dev \
    libopencv-dev \
    libgstreamer1.0-dev \
    libgstreamer-plugins-base1.0-dev \
    gstreamer1.0-plugins-bad \
    gstreamer1.0-plugins-ugly \
    gstreamer1.0-libav \
    gstreamer1.0-gl \
    gcc \
    g++ \
    libc6-dev \
    cmake \
    ninja-build \
    # Fixed error with CMake where ZeroMQ couldn't build without it
    cppzmq-dev  \
    && rm -rf /var/lib/apt/lists/*

RUN userdel -r ubuntu \
    && adduser --uid 1000 --disabled-password --gecos '' ${USERNAME} \
    && adduser ${USERNAME} sudo \
    && echo '%sudo ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers.d/simulator \
    && echo 'Defaults env_keep += "DEBIAN_FRONTEND"' >> /etc/sudoers.d/simulator

USER ${USERNAME}
ENV USER=${USERNAME}
ENV ARDUPILOT_PLUGIN_HOME=/home/${USERNAME}/opt

WORKDIR ${ARDUPILOT_PLUGIN_HOME}

ENV PLUGIN_DIR_NAME=ardupilot_gazebo

RUN git init ${PLUGIN_DIR_NAME}

WORKDIR ${PLUGIN_DIR_NAME}

RUN git remote add origin https://github.com/ArduPilot/ardupilot_gazebo.git \
    && git fetch --depth 1 origin "${ARDUPILOT_GAZEBO_SHA}" \
    && git checkout FETCH_HEAD

RUN cmake -S . -B build -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    && cmake --build build -j"$(nproc)"

ENV GZ_SIM_SYSTEM_PLUGIN_PATH=${ARDUPILOT_PLUGIN_HOME}/${PLUGIN_DIR_NAME}/build
ENV GZ_SIM_RESOURCE_PATH=${ARDUPILOT_PLUGIN_HOME}/${PLUGIN_DIR_NAME}/models:/${ARDUPILOT_PLUGIN_HOME}/${PLUGIN_DIR_NAME}/worlds

RUN test -f ${GZ_SIM_SYSTEM_PLUGIN_PATH}/libArduPilotPlugin.so \
    || { echo "libArduPilotPlugin.so file does not exist in ${GZ_SIM_SYSTEM_PLUGIN_PATH}"; exit 1; }

RUN sed -i 's|<fdm_addr>127\.0\.0\.1</fdm_addr>|<fdm_addr>0.0.0.0</fdm_addr>|' ${ARDUPILOT_PLUGIN_HOME}/ardupilot_gazebo/models/iris_with_gimbal/model.sdf \
    && sed -i 's|<fdm_addr>127\.0\.0\.1</fdm_addr>|<fdm_addr>0.0.0.0</fdm_addr>|' ${ARDUPILOT_PLUGIN_HOME}/ardupilot_gazebo/models/iris_with_ardupilot/model.sdf

RUN grep -q "<fdm_addr>0\.0\.0\.0</fdm_addr>" ${ARDUPILOT_PLUGIN_HOME}/ardupilot_gazebo/models/iris_with_gimbal/model.sdf \
    || { echo "Pattern not found, file isn't changed ${ARDUPILOT_PLUGIN_HOME}/ardupilot_gazebo/models/iris_with_gimbal/model.sdf"; exit 1; } \
    && grep -q "<fdm_addr>0\.0\.0\.0</fdm_addr>" ${ARDUPILOT_PLUGIN_HOME}/ardupilot_gazebo/models/iris_with_ardupilot/model.sdf \
    || { echo "Pattern not found, file isn't changed ${ARDUPILOT_PLUGIN_HOME}/ardupilot_gazebo/models/iris_with_ardupilot/model.sdf"; exit 1; }

ENTRYPOINT ["gz", "sim", "-s", "-r"]

CMD ["-v4", "iris_runway.sdf"]
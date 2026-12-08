FROM ubuntu:24.04

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive

ARG ARDUPILOT_REV_TAG=Copter-4.7.3

ARG SKIP_AP_GRAPHIC_ENV=1
ARG SKIP_AP_COV_ENV=1
ARG SKIP_AP_EXT_ENV=1
ARG DO_AP_STM_ENV=0
ARG SKIP_AP_GIT_CHECK=1

ARG USERNAME=non-root-user

RUN apt-get update && apt-get install -y --no-install-recommends  \
      curl \
      ca-certificates \
      git \
      lsb-release \
      sudo \
      adduser  \
    && rm -rf /var/lib/apt/lists/*

RUN userdel -r ubuntu \
    && adduser --uid 1000 --disabled-password --gecos '' ${USERNAME} \
    && adduser ${USERNAME} sudo \
    && echo '%sudo ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers.d/ardupilot \
    && echo 'Defaults env_keep += "DEBIAN_FRONTEND"' >> /etc/sudoers.d/ardupilot

USER ${USERNAME}
ENV USER=${USERNAME}
ENV HOME=/home/${USERNAME}
ENV SITL_HOME_DIR=${HOME}/opt
WORKDIR ${SITL_HOME_DIR}

RUN git clone --depth 1 --branch ${ARDUPILOT_REV_TAG} --recurse-submodules --shallow-submodules https://github.com/ArduPilot/ardupilot.git

ENV SITL_DIR=ardupilot

WORKDIR ${SITL_DIR}
RUN Tools/environment_install/install-prereqs-ubuntu.sh -y

ENV PATH=${SITL_HOME_DIR}/${SITL_DIR}/Tools/autotest:$PATH
ENV PATH=/usr/lib/ccache:$PATH
ENV VIRTUAL_ENV=${HOME}/venv-ardupilot
ENV PATH="$VIRTUAL_ENV/bin:$PATH"

RUN test "$(command -v python3)" = "${VIRTUAL_ENV}/bin/python3" \
    || { echo "python3 is not a venv one: $(command -v python3)"; exit 1; } \
    && which mavproxy.py sim_vehicle.py

RUN ./waf configure --board sitl \
    && ./waf copter

CMD ["bash", "-c", "sim_vehicle.py -v ArduCopter -f gazebo-iris --model JSON -N --sim-address=$$(getent hosts simulator | cut -d' ' -f1)"]
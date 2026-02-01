# platform Linux AMD64
FROM --platform=linux/amd64 ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV SEISCOMP_ROOT=/opt/seiscomp

# Install System Dependencies
RUN apt-get update && apt-get install -y \
    wget git build-essential nano curl sudo \
    libxml2-utils mariadb-client \
    libgl1-mesa-glx libglib2.0-0 \
    libsm6 libxrender1 libxext6 \
    libncurses5 libssl-dev \
    # Compiler Fortran
    gfortran \
    # Library Boost
    libboost-program-options1.74.0 libboost-thread1.74.0 \
    libboost-filesystem1.74.0 libboost-system1.74.0 \
    libboost-iostreams1.74.0 libboost-regex1.74.0 \
    libboost-serialization1.74.0 \
    # Library Qt5
    libqt5gui5 libqt5widgets5 libqt5network5 libqt5xml5 \
    libqt5printsupport5 libqt5sql5 libqt5sql5-mysql libqt5svg5 \
    libx11-xcb1 \
    # VNC Tools
    tigervnc-standalone-server fluxbox xterm net-tools \
    && rm -rf /var/lib/apt/lists/* \
    # User sysop
    && useradd -m -s /bin/bash -u 1000 sysop \
    && echo "sysop ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# ==========================================
# SETUP FORTRAN & HYPODD
# ==========================================

# 2. Symlink f77/g77
RUN ln -sf /usr/bin/gfortran /usr/bin/f77 && \
    ln -sf /usr/bin/gfortran /usr/bin/g77

# 3. Download & Compile HypoDD 1.3
WORKDIR /opt
RUN wget -O HYPODD_1.3.tar.gz http://www.ldeo.columbia.edu/~felixw/HYPODD/HYPODD_1.3.tar.gz && \
    tar -xf HYPODD_1.3.tar.gz && \
    rm HYPODD_1.3.tar.gz && \
    # Compile
    make -C /opt/HYPODD/src && \
    # Symlink Binary ke /usr/local/bin 
    ln -sf /opt/HYPODD/src/hypoDD/hypoDD /usr/local/bin/hypoDD && \
    ln -sf /opt/HYPODD/src/ph2dt/ph2dt /usr/local/bin/ph2dt

RUN mkdir -p /opt/seiscomp/var/run /opt/seiscomp/var/log /data /opt/smartworkflow && \
    chown -R sysop:sysop /opt/seiscomp /data /opt/smartworkflow /opt

# ==========================================
# USER SYSOP
# ==========================================
USER sysop
WORKDIR /home/sysop

# 5. Install Miniforge
ENV PATH="/home/sysop/miniforge3/bin:${PATH}"
ARG PATH="/home/sysop/miniforge3/bin:${PATH}"
COPY --chown=sysop:sysop install/miniforge.sh /tmp/miniforge.sh
RUN chmod +x /tmp/miniforge.sh && bash /tmp/miniforge.sh -b -p /home/sysop/miniforge3 && rm /tmp/miniforge.sh

# ==========================================
# USER ROOT: FIX PYTHON SYMLINK
# ==========================================
USER root
RUN ln -sf /home/sysop/miniforge3/bin/python /usr/bin/python3

USER sysop

# mamba pygmt
RUN mamba install -y python=3.10 "numpy<2" pygmt obspy pandas jupyterlab scipy mysql-connector-python && mamba clean -afy

# Clone & Install SmartWorkflow
WORKDIR /opt
RUN git clone https://github.com/hakimbmkg/smartworkflow.git
WORKDIR /opt/smartworkflow
RUN chmod +x install.sh && ./install.sh

# Install SeisComP
COPY --chown=sysop:sysop install/seiscomp-7.0.3-ubuntu22.04-x86_64.tar.gz /tmp/seiscomp.tar.gz
RUN tar -xzf /tmp/seiscomp.tar.gz -C /opt/ && \
    rm /tmp/seiscomp.tar.gz && \
    if [ -d "/opt/seiscomp3" ]; then mv /opt/seiscomp3 /opt/seiscomp; fi

# Setup VNC Password
RUN mkdir -p /home/sysop/.vnc && \
    echo "seiscomp" | vncpasswd -f > /home/sysop/.vnc/passwd && \
    chmod 600 /home/sysop/.vnc/passwd

# Environment Variables
ENV PATH="$SEISCOMP_ROOT/bin:$PATH"
ENV LD_LIBRARY_PATH="$SEISCOMP_ROOT/lib:$LD_LIBRARY_PATH"
ENV PYTHONPATH="$SEISCOMP_ROOT/lib/python:/opt/smartworkflow:$PYTHONPATH"
ENV QT_QPA_PLATFORM=xcb 

WORKDIR /data
CMD ["/bin/bash"]
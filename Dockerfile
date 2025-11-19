FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update && \
    apt install -y tzdata && \
    ln -fs /usr/share/zoneinfo/Asia/Kolkata /etc/localtime && \
    dpkg-reconfigure --frontend noninteractive tzdata

RUN apt update && \
    apt install -y python3 python3-pip sshpass openssh-client && \
    apt install -y ansible && \
    apt clean

WORKDIR /ansible

CMD ["bash"]
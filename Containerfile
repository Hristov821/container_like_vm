# Use openSUSE Leap as the base
FROM registry.opensuse.org/opensuse/leap:latest

# 1. Install systemd, SSH, sudo, and basic networking tools
RUN zypper -n in \
    systemd \
    openssh \
    sudo \
    iproute2 \
    vim && \
    zypper clean -a

# 2. Configure systemd to run inside a container
# (Removes unnecessary units that might fail in a container environment)
RUN (cd /lib/systemd/system/sysinit.target.wants/; for i in *; do [ $i == \
    systemd-tmpfiles-setup.service ] || rm -f $i; done); \
    rm -f /lib/systemd/system/multi-user.target.wants/*;\
    rm -f /etc/systemd/system/*.wants/*;\
    rm -f /lib/systemd/system/local-fs.target.wants/*; \
    rm -f /lib/systemd/system/sockets.target.wants/*udev*; \
    rm -f /lib/systemd/system/sockets.target.wants/*initctl*; \
    rm -f /lib/systemd/system/basic.target.wants/*;\
    rm -f /lib/systemd/system/anaconda.target.wants/*;

# 3. Create a 'vmuser' with sudo privileges
# 3. Create the group, then the user
RUN groupadd -r wheel && \
    useradd -m -G wheel -s /bin/bash vmuser && \
    echo "vmuser:linux" | chpasswd && \
    echo "%wheel ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers

RUN echo "root:abcd1234" | chpasswd
# 4. Enable SSH service
RUN systemctl enable sshd

# Set the init process as the entry point
CMD ["/usr/lib/systemd/systemd"]

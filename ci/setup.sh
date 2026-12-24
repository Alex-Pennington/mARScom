#!/bin/bash
# Temporary: a non-root bench user with a user systemd manager, and the assembled new pair in /home/bench/w/s.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update -qq >/dev/null
sudo apt-get install -y -qq cmake g++ make git libsqlite3-dev libssl-dev zlib1g-dev libexpat1-dev pkg-config \
    shellcheck rsync openssh-server openssh-client iproute2 procps gpgv dbus-user-session lsof flac libsndfile1 \
    acl cloud-init python3-numpy python3-scipy python3-serial python3-jsonschema >/dev/null
sudo ip route replace 239.192.85.0/24 dev lo
for t in node npm npx; do sudo ln -sfn "$(command -v $t)" /usr/local/bin/$t; done
sudo useradd -m -U -s /bin/bash bench
sudo loginctl enable-linger bench
U=$(id -u bench)
sudo systemctl start "user@$U.service"
sudo tee /usr/local/bin/as-bench >/dev/null <<SH
#!/bin/bash
exec sudo runuser -u bench -- env -i HOME=/home/bench USER=bench LOGNAME=bench SHELL=/bin/bash LANG=C.UTF-8 \\
  PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin XDG_RUNTIME_DIR=/run/user/$U \\
  DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$U/bus "\$@"
SH
sudo chmod 755 /usr/local/bin/as-bench
sudo mkdir -p /home/bench/w/logs /home/bench/w/units
sudo cp -a "$GITHUB_WORKSPACE" /home/bench/w/idx
sudo cp -a "$GITHUB_WORKSPACE/ci" /home/bench/w/ci
sudo chown -R bench:bench /home/bench/w
echo "--- ACLs before"; getfacl -p /home /home/bench /home/bench/w 2>&1 || true
sudo setfacl -b -k /home
sudo setfacl -R -b -k /home/bench
sudo chmod 755 /home/bench
echo "--- ACLs after"; getfacl -p /home /home/bench /home/bench/w 2>&1 || true
cd /home/bench
as-bench systemd-run --user --collect --quiet --wait true

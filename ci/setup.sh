#!/bin/bash
# Temporary: a non-root bench user with a user systemd manager, and the assembled new pair in /home/work/w/s.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update -qq >/dev/null
sudo apt-get install -y -qq cmake g++ make git libsqlite3-dev libssl-dev zlib1g-dev libexpat1-dev pkg-config \
    shellcheck rsync openssh-server openssh-client iproute2 procps gpgv dbus-user-session lsof flac libsndfile1 \
    acl cloud-init python3-numpy python3-scipy python3-serial python3-jsonschema >/dev/null
sudo ip route replace 239.192.85.0/24 dev lo
for t in node npm npx; do sudo ln -sfn "$(command -v $t)" /usr/local/bin/$t; done
# The runner image sets XDG_RUNTIME_DIR to the runner's own directory for every login and user manager.
echo '--- /etc/environment XDG and DBUS lines'; grep -E '^(XDG|DBUS)' /etc/environment || true
sudo sed -i '/^XDG_RUNTIME_DIR=/d;/^DBUS_SESSION_BUS_ADDRESS=/d' /etc/environment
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
sudo mkdir -p /home/work/w/logs /home/work/w/units
sudo chmod 755 /home/work
sudo cp -a "$GITHUB_WORKSPACE" /home/work/w/idx
sudo cp -a "$GITHUB_WORKSPACE/ci" /home/work/w/ci
sudo chown -R bench:bench /home/work/w
echo "--- ACLs before"; getfacl -p /home /home/bench /home/work/w 2>&1 || true
sudo setfacl -b -k /home
sudo setfacl -R -b -k /home/bench /home/work
sudo chmod 755 /home/work /home/work/w
sudo chmod 755 /home/bench
echo "--- ACLs after"; getfacl -p /home /home/bench /home/work/w 2>&1 || true
cd /home/bench
as-bench systemd-run --user --collect --quiet --wait true
# A real login session for the cases, as on a host one logs in to.
sudo systemctl start ssh
ssh-keygen -q -t ed25519 -N '' -f "$HOME/bench_key"
sudo install -d -m 700 -o bench -g bench /home/bench/.ssh
sudo install -m 600 -o bench -g bench "$HOME/bench_key.pub" /home/bench/.ssh/authorized_keys
ssh -i "$HOME/bench_key" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null bench@localhost \
    'id; echo XDG=$XDG_RUNTIME_DIR DBUS=$DBUS_SESSION_BUS_ADDRESS; cat /proc/self/cgroup; umask; systemctl --user show-environment | grep -E "^(XDG_RUNTIME_DIR|DBUS)"'

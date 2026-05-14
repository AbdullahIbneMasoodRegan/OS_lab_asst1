#!/usr/bin/env bash
set -e
set -u
set -o pipefail

ASSIGNMENT=ASST0

mkdir --parents /root/cs350-os161/root
cp --update /root/sys161/share/examples/sys161/sys161.conf.sample /root/cs350-os161/root/sys161.conf

cd /root/cs350-os161/os161-1.99
./configure --ostree=/root/cs350-os161/root --toolprefix=cs350-

cd /root/cs350-os161/os161-1.99/kern/conf
./config $ASSIGNMENT

cd /root/cs350-os161/os161-1.99/kern/compile/$ASSIGNMENT
bmake depend
bmake
bmake install

cd /root/cs350-os161/os161-1.99
bmake
bmake install

cd ~/cs350-os161/root
apt-get install --yes -qq tmux

tmux kill-session -t os161 || true
tmux new-session -d -s os161
tmux split-window -h -t os161:0
tmux send-keys -t os161:0.0 'sys161 -w kernel' C-m
tmux send-keys -t os161:0.1 'cs350-gdb kernel' C-m
sleep 0.5
tmux send-keys -t os161:0.1 "dir ~/cs350-os161/os161-1.99/kern/compile/$ASSIGNMENT" C-m
tmux send-keys -t os161:0.1 'target remote unix:.sockets/gdb' C-m
tmux send-keys -t os161:0.1 'c'
tmux attach-session -t os161

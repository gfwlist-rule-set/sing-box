#!/bin/bash

VER=1.12.14

export PATH=$PATH:$PWD:$PWD/sing-box-$VER-linux-amd64

sudo apt -qq update
sudo apt -qq install fish

wget -q \
    https://github.com/gfwlist/gfwlist/raw/refs/heads/master/gfwlist.txt \
    https://github.com/SagerNet/sing-box/releases/download/v$VER/sing-box-$VER-linux-amd64.tar.gz

tar xf sing-box-$VER-linux-amd64.tar.gz

echo '||google.com' >> gfwlist.txt

autoproxy2srs.fish gfwlist.txt gfwlist

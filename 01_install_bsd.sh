#!/bin/bash

wget -c https://cdn.netbsd.org/pub/NetBSD/images/10.0/NetBSD-10.0-amd64.iso

qemu-img create -f qcow2 netbsd-wcc.qcow2 25G

kvm \
	-machine q35,smm=off,vmport=off \
	-nodefaults \
	-no-user-config \
	-parallel none \
	-serial none \
	-cpu host,kvm=on \
	-m 1024M \
	-vga none \
	-device qxl-vga \
	-display gtk \
	-monitor vc \
	-drive file=./netbsd-wcc.qcow2,if=virtio,discard=unmap,cache-size=16M,cache=writethrough \
	-device virtio-net-pci,netdev=diktyo0 \
	-netdev user,id=diktyo0,hostfwd=tcp:127.0.0.1:2222-:22 \
	-name "NetBSD 10" \
	-daemonize \
	-cdrom NetBSD-10.0-amd64.iso


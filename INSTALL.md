=========================================================
==                                                     ==
==      Experimental port of WCC v0.0.11 to NetBSD     ==
==                                                     ==
==       endrazine@gmail.com / Jonathan Brossard       ==
=========================================================

Last update: Tue Sep 16 08:59:10 CEST 2025

--[ Synopsis:

This document details how to compile WCC v0.0.11 from
a Linux host, to a NetBSD guest running on Qemu.

This port is experimental, your mileage may vary.


--[ Installation of WCC v0.0.11 on NetBSD 10.0 via Qemu:

You may run:
	./01_install_bsd.sh

to kickstart the installation of NetBSD, which is then manual.

--[ Running NetBSD in Qemu:

You may then run:
	./02_run.sh

to start NetBSD within Qemu.

--[ Configuring remote sshd access:

From within the Qemu VM, login, then configure sshd:

* Use vi to edit /etc/sshd/sshd_config
Add the following line to allow remote root login:

	PermitRootLogin yes

* Then start sshd using:

	/etc/rc.d/sshd oneretsart

* At this point, you should be able to connect to the Qemu VM from the host using:

	ssh root@localhost -p 2222


--[ Installing WCC:

1) Copy installation script:

jonathan@blackbox:~/netbsd$ scp -P 2222 ./scripts/install_wcc.sh root@localhost:/root/ 
(root@localhost) Password for root@test:
install_wcc.sh
jonathan@blackbox:~/netbsd$ 

also copy the netbsd.patch:

jonathan@blackbox:~/netbsd$ scp -P 2222 ./scripts/netbsd.patch root@localhost:/root/
(root@localhost) Password for root@test:
netbsd.path
jonathan@blackbox:~/netbsd$

2) Login via ssh and run the script:

	cd /root
	./install_wcc.sh

--[ Installing test environment:


1) Copy the test environment archive to the VM:

jonathan@blackbox:~/netbsd$ scp -P 2222 ./scripts/testenv.tgz root@localhost:/
(root@localhost) Password for root@test:
testenv.tgz
jonathan@blackbox:~/netbsd$

2) From within the VM:

	cd /
	tar -xvzf testenv.tgz

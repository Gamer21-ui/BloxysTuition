## Virtual machines

A **hypervisor** runs several complete operating systems on one machine, each in a **virtual machine (VM)** that thinks it has its own hardware.

- **Type 1** (bare metal): runs directly on the hardware (Xen, VMware ESXi, Hyper-V, KVM inside Linux).
- **Type 2** (hosted): runs as a program on a normal OS (VirtualBox, VMware Workstation).
- CPUs help with special instructions (Intel VT-x, AMD-V), so guest code runs at nearly full speed.

## Containers

A **container** is not a VM. It's an ordinary Linux process that the kernel **isolates**:

| Kernel feature | Isolates |
|---|---|
| **namespaces** | what the process can see: its own PIDs, network, mount points, hostname, users |
| **cgroups** | what it can use: CPU, memory, I/O limits |
| **union / overlay file systems** | layered images, so many containers share the same base files |

All containers share the **host's kernel**, so they start in milliseconds and use little memory, but a Linux container can't run a Windows program, and a kernel bug can affect them all.

## See it yourself (on your Bazzite PC)

Bazzite already uses containers for its tools (Distrobox, Podman):

~~~
podman run --rm -it alpine sh
# inside: ps aux   (you'll see almost nothing: a separate PID namespace)
# inside: hostname (a different hostname: the UTS namespace)
~~~

Then on the host, `ps aux | grep sh` shows the same process from outside, with a normal PID. It really is just a process.

## VMs vs containers

| | VM | Container |
|---|---|---|
| Boots | a whole OS | a process |
| Start time | seconds to minutes | milliseconds |
| Isolation | stronger (separate kernel) | weaker (shared kernel) |
| Size | GBs | MBs |

## Check yourself

1. Which kernel feature limits a container's memory?
2. Why can't a Linux container run a Windows program?
3. Why does `ps` inside a container show so few processes?

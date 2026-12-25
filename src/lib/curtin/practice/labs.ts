import type { Lab } from "./types";

// Red Hat (RHCSA-style) practice labs. The areas follow the public EX200 objectives on redhat.com as read on
// 25 Dec 2026 (exam based on RHEL 10). Red Hat changes them; check the current list before you book.
// These are original practice tasks, not exam content. Do them in a virtual machine you can break and rebuild.

export const RHCSA_SOURCE = "https://www.redhat.com/en/services/training/ex200-red-hat-certified-system-administrator-rhcsa-exam";
export const RHCSA_CHECKED = "25 Dec 2026";

const L = (l: Lab) => l;

export const LABS_RHCSA: Lab[] = [
  L({ key: "rh-setup", area: "Before you start", title: "Build a lab you can break", xp: 40,
    tasks: `1. In VirtualBox, GNOME Boxes or virt-manager on your PC, install **RHEL 10** (a free Red Hat Developer subscription
   gives you real RHEL) or a compatible rebuild like AlmaLinux or Rocky Linux. 2 CPUs, 2 GB RAM, a 20 GB disk.
2. Add **two extra empty disks** of 5 GB each (you'll need them for the storage labs).
3. Take a **snapshot** called \`clean\`, so you can go back after every lab.
4. Practise without a GUI from now on: everything through the terminal and \`man\`.`,
    check: ["cat /etc/os-release", "lsblk", "nproc; free -h"] }),
  L({ key: "rh-tools", area: "Understand and use essential tools", title: "Find, filter, link and archive", xp: 50,
    tasks: `1. Find every file under \`/etc\` bigger than 10 KB that was changed in the last 30 days, and save the list to \`/root/big-etc.txt\`.
2. From \`/etc/passwd\`, use \`grep\` with a regular expression to list users whose shell ends in \`sh\`, sorted, into \`/root/shell-users.txt\`.
3. Make \`/srv/data\` with three files, then a **hard link** and a **soft link** to one of them in \`/root\`. Delete the original: show which link still works.
4. Make a compressed archive \`/root/etc-backup.tar.gz\` of \`/etc\`, then list its contents without extracting it.
5. Copy the archive to another machine (or back to your PC) with \`scp\` over SSH.`,
    check: ["wc -l /root/big-etc.txt /root/shell-users.txt", "ls -li /root /srv/data", "tar -tzf /root/etc-backup.tar.gz | head"] }),
  L({ key: "rh-software", area: "Manage software", title: "Repositories and packages", xp: 50,
    tasks: `1. List the enabled repositories. Add a local repository from the installation ISO (mount it, write a \`.repo\` file in \`/etc/yum.repos.d/\`).
2. Install \`httpd\` and \`tmux\` from it with \`dnf\`; find which package provides the file \`/usr/sbin/semanage\` and install that too.
3. Remove \`tmux\`, then look at the transaction history and undo the removal.
4. Install the Flatpak tooling, add the Flathub remote and list what's installed.`,
    check: ["dnf repolist", "rpm -q httpd tmux policycoreutils-python-utils", "dnf history | head", "flatpak remotes"] }),
  L({ key: "rh-scripts", area: "Create simple shell scripts", title: "A useful admin script", xp: 60,
    tasks: `Write \`/usr/local/bin/userreport\`:

1. With no arguments it prints usage and exits with status 1.
2. \`userreport NAME...\`: for each name, prints whether the user exists, their UID, home directory and shell, and how
   many files under \`/home\` they own (\`find -user\`).
3. A loop over the arguments, an \`if\` for "exists or not", and the exit status 2 if any user was missing.
4. It must pass \`bash -n\` and run without errors under \`set -u\`.`,
    check: ["userreport; echo \"exit $?\"", "userreport root nobody nosuchuser; echo \"exit $?\"", "bash -n /usr/local/bin/userreport && echo syntax ok"] }),
  L({ key: "rh-running", area: "Operate running systems", title: "Targets, processes and logs", xp: 60,
    tasks: `1. Boot into the \`multi-user\` target once from the boot menu, then make it the **default** target.
2. **Reset the root password** using the boot menu (interrupt the boot, the rd.break or init=/bin/bash method, and remember SELinux relabelling). Do this on a snapshot!
3. Start a CPU-hungry process (\`yes > /dev/null &\`), find it with \`ps\` and \`top\`, lower its priority with \`renice\`, then kill it.
4. Make the journal **persistent** across reboots and show the logs of the previous boot.
5. Set the tuning profile recommended for a virtual guest.`,
    check: ["systemctl get-default", "journalctl --list-boots | tail -3", "tuned-adm active"] }),
  L({ key: "rh-storage", area: "Configure local storage", title: "Partitions, LVM and mounting by UUID", xp: 70,
    tasks: `Using the first extra disk:

1. Make a **GPT** partition table with two partitions: 1 GB and the rest.
2. On the second partition: a physical volume, a volume group \`vgdata\` with 8 MB extents, and a logical volume \`lvweb\` of 600 MB.
3. Make a **swap** partition from the 1 GB partition and enable it permanently.
4. Mount \`lvweb\` (after the next lab gives it a file system) at \`/srv/web\` **by UUID** in \`/etc/fstab\`.
5. Reboot. Everything must still be there.`,
    check: ["lsblk -f", "vgs; lvs", "swapon --show", "grep -E 'UUID|swap' /etc/fstab"] }),
  L({ key: "rh-fs", area: "Create and configure file systems", title: "XFS, ext4, VFAT, NFS and growing a volume", xp: 70,
    tasks: `1. Put **XFS** on \`lvweb\`, **ext4** on a new 300 MB LV \`lvlogs\` mounted at \`/srv/logs\`, and **VFAT** on a small partition of the second extra disk.
2. Grow \`lvweb\` by 200 MB **and its file system** without unmounting it.
3. On the same VM (or a second one), export \`/srv/share\` over **NFS**, then mount it at \`/mnt/share\` permanently.
4. Set up **autofs** so \`/remote/share\` mounts on demand and unmounts when idle.`,
    check: ["df -hT /srv/web /srv/logs", "lvs vgdata", "mount | grep -E 'nfs|autofs'", "ls /remote/share"] }),
  L({ key: "rh-deploy", area: "Deploy, configure, and maintain systems", title: "Services, schedules, time and boot", xp: 60,
    tasks: `1. Enable and start \`httpd\` so it survives a reboot; serve a page saying \`hello from my lab\`.
2. Schedule: a **cron** job for user \`student\` that writes the date to \`~/cron.log\` every 15 minutes on weekdays, a one-off **at** job in 5 minutes, and a **systemd timer** that runs a small service once an hour.
3. Point the time client (chronyd) at a public NTP server and check it's synchronised.
4. Add a kernel argument permanently with \`grubby\` and check it after a reboot.`,
    check: ["systemctl is-enabled httpd; curl -s localhost", "crontab -l -u student; atq", "systemctl list-timers | head", "chronyc sources", "cat /proc/cmdline"] }),
  L({ key: "rh-network", area: "Manage basic networking", title: "Addresses, names and the firewall", xp: 60,
    tasks: `1. With \`nmcli\`, give the main connection a **static IPv4** address, gateway and DNS server that suit your VM network, plus an IPv6 address. It must survive a reboot.
2. Set the hostname to \`lab1.example.test\` and make another machine's name resolve through \`/etc/hosts\`.
3. With \`firewall-cmd\`, allow \`http\` and port \`8080/tcp\` **permanently**, and remove \`cockpit\` if it's open.
4. From your PC, show the web page loads and that port 22 still works.`,
    check: ["nmcli con show --active; ip -br addr", "hostnamectl", "firewall-cmd --list-all"] }),
  L({ key: "rh-users", area: "Manage users and groups", title: "Users, groups, ageing and sudo", xp: 60,
    tasks: `1. Make a group \`devs\` (GID 3000) and users \`amina\`, \`ravi\` (in \`devs\`) and \`guest\` with a shell that can't log in.
2. Passwords: \`amina\`'s must be changed at next login; \`ravi\`'s expires after 60 days with a 7-day warning; new users from now on get a 90-day maximum by default.
3. Give the \`devs\` group permission to run \`systemctl restart httpd\` with sudo, and nothing else, using a file in \`/etc/sudoers.d/\`.
4. Make \`/srv/devs\` a shared folder: group \`devs\`, the **setgid** bit so new files belong to \`devs\`, and others have no access.`,
    check: ["id amina ravi guest", "chage -l ravi", "sudo -l -U ravi", "ls -ld /srv/devs"] }),
  L({ key: "rh-security", area: "Manage security", title: "SSH keys, umask and SELinux", xp: 70,
    tasks: `1. Log in to the VM from your PC with an **SSH key** only; turn off password logins for SSH.
2. Make the default **umask** for user \`ravi\` 027 and show what permissions a new file and folder get.
3. Make \`httpd\` serve files from \`/srv/web\`: the page shows **403** until you give the folder the right **SELinux context** (\`semanage fcontext\` + \`restorecon\`). Explain why \`chcon\` alone isn't enough.
4. Run \`httpd\` on port **8089** as well: SELinux blocks it until you add the **port label**.
5. Turn on the SELinux **Boolean** that lets httpd serve users' home directories, permanently.
6. Never switch SELinux to disabled; check it's still **enforcing**.`,
    check: ["getenforce", "ls -Zd /srv/web", "semanage port -l | grep http_port_t", "getsebool httpd_enable_homedirs", "grep -i ^passwordauth /etc/ssh/sshd_config"] }),
  L({ key: "rh-mock", area: "Put it together", title: "Timed mock practical (your own)", xp: 100,
    tasks: `Restore the \`clean\` snapshot. Give yourself **2 h 30 min** with no notes and no internet, only \`man\` and \`/usr/share/doc\`:

1. Reset the root password from the boot menu.
2. Static networking and hostname; firewall allowing http.
3. A local repository and three packages.
4. LVM: a 500 MB LV with XFS mounted by UUID, then grow it to 800 MB.
5. Users and groups with ageing rules and a shared setgid folder.
6. httpd serving from a custom folder with correct SELinux contexts on a custom port.
7. A cron job and a systemd timer.
8. Reboot at the end: **everything must still work after the reboot**. Anything broken by the reboot counts as not done.

Write down what you finished and how long each part took.`,
    check: ["systemctl --failed", "df -hT; lvs", "firewall-cmd --list-all; getenforce", "curl -s localhost:8089 | head -1"] }),
];

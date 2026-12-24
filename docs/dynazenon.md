# Dynazenon — Kubernetes host handover

**Host** `dynasoldier` · **Initial build** 19 December 2026 · **Last verified** 19 December 2026 at 23:25 CET

This is a record of the installation and a checklist for future administrators and agents. The observations come from the server's command output during setup. Check live state before changing anything. **The first controlled reboot passed the checks recorded below.**

## Read this first

- This NUC is the only control plane, etcd member and worker. Restarting it interrupts every workload. Additional nodes are planned. There is no failover.
- Administer the cluster over SSH. Keep the Kubernetes API, etcd, kubelet and Flannel private. No public ingress or router forwarding was verified.
- Traefik's pending external IP is intentional. MetalLB has no address pool yet. Wait for the VLAN decision before assigning addresses.
- All storage and snapshots share one SSD. There is no verified off-machine backup. The default storage class deletes backing data when a claim is deleted.
- Never paste the server token, admin kubeconfig, private keys or Secret contents into reports, tickets or agent conversations. Avoid commands that print raw credentials.
- Keep this document outside watched deployment directories, especially `/var/lib/rancher/k3s/server/manifests/`. It is documentation, not installation input.

## First check after a reboot

Reconnect by SSH. The Wi-Fi address was leased by DHCP and can change. Run the following as a sudo-capable user. It inspects the host and waits for readiness without modifying cluster resources. It uses absolute paths so it also works without the interactive Bash function.

```bash
sudo bash <<'CHECK'
set -u
k3s=/usr/local/bin/k3s
hostname
uptime
systemctl is-enabled k3s
systemctl is-active k3s firewalld
for path in / /var/lib/rancher/k3s /srv/kubernetes; do
    findmnt --mountpoint "$path" -o TARGET,SOURCE,FSTYPE || echo "MISSING MOUNT $path"
done
df -h / /var/lib/rancher/k3s /srv/kubernetes
getenforce
ls -Zd /srv/kubernetes /var/lib/rancher/k3s
swapon --show
lsmod | grep -E '^(overlay|br_netfilter)'
sysctl net.ipv4.ip_forward net.bridge.bridge-nf-call-iptables net.bridge.bridge-nf-call-ip6tables
timedatectl show -p NTPSynchronized
firewall-cmd --get-active-zones
firewall-cmd --zone=trusted --list-sources
firewall-cmd --permanent --zone=trusted --list-sources
"$k3s" kubectl wait --for=condition=Ready node/dynasoldier --timeout=180s
"$k3s" kubectl get nodes -o wide
"$k3s" kubectl get --raw='/readyz'
"$k3s" kubectl get pods -A
"$k3s" kubectl get svc -n kube-system traefik
"$k3s" secrets-encrypt status
"$k3s" etcd-snapshot ls
CHECK
```

**Pass criteria.** Both dedicated XFS mounts must resolve to the expected logical volumes below. K3s should be enabled and active, SELinux enforcing, swap empty, both modules loaded, all three sysctls set to 1 and time synchronized. Check the trusted sources against the networking section. Expect one Ready node, API response `ok`, encryption enabled and the baseline snapshot listed. CoreDNS, Metrics Server, local-path provisioner, Traefik and both MetalLB components should become Ready. Completed Helm installation jobs are normal.

**If a check fails.** A first-start `NotFound` occurred before the node registered. Recheck after startup settles. For persistent failures, inspect `sudo journalctl -b -u k3s -n 100 --no-pager` and `sudo /usr/local/bin/k3s kubectl get events -A --sort-by=.metadata.creationTimestamp` locally. Redact sensitive details before sharing. If a mount is missing, pause deployments and investigate the device and fstab before writing to that path. Mounting over a populated directory hides its existing contents. Do not reformat volumes or reset etcd to troubleshoot startup.

### Reboot log — 19 December 2026, 23:25 CET

Five minutes after boot, K3s and firewalld were active. All three expected filesystems were mounted. SELinux was enforcing with the expected storage labels, swap was inactive, both kernel modules were loaded, all three sysctls were 1 and the runtime trusted sources matched the two cluster networks.

The SSH session used `192.168.1.159` because the desktop could not resolve `dynasoldier`. The `dynazenon` context worked, the node was Ready and the API returned `ok`. All six long-running system and MetalLB Pods were Ready with one restart each around boot. Encryption was enabled with matching hashes. Traefik still awaited an address as planned.

The reboot check did not recheck time synchronization, permanent firewall sources or snapshot availability. Scheduled snapshot creation and recovery from backup remain unverified.

## Host and storage

Fedora Server 45 on an Intel Core i3-7100T, two physical cores, four logical CPUs and about 7.6 GiB usable RAM. The original kernel was `7.3.9-300.fc45.x86_64`. The 119.2 GiB disk contains EFI, boot and the `fedora` LVM volume group. All sizes below are from setup.

| Mount | Logical volume | Size | What lives here |
|---|---|---:|---|
| `/` | `fedora/root` | 25 GiB | Fedora, host logs and other system files. Expanded from 15 GiB with XFS online growth |
| `/var/lib/rancher/k3s` | `fedora/k3s` | 35 GiB | K3s state, containerd images and layers, embedded etcd and snapshots |
| `/srv/kubernetes` | `fedora/k8s-data` | 40 GiB | Locally provisioned persistent application data |

The two new filesystems use UUID entries in `/etc/fstab`. Validation passed and both mounted successfully before reboot. The volume group had **16.65 GiB free** for future growth. The separate filesystems limit the impact of running out of space but share the same disk failure risk.

SELinux modules `container` and `k3s` were loaded. Installed packages were `container-selinux-2.251.0-1.fc45` and `k3s-selinux-1.6-1.el8`. A persistent SELinux equivalence maps `/srv/kubernetes` to the labelling rules for `/var/lib/rancher/k3s/storage`. The parent directory was root-owned, mode 0700, type `container_file_t`. Individual volume labels can change when a Pod is replaced. Avoid recursive relabelling of live volumes or loosening parent permissions.

### Storage behaviour verified

The default `local-path` class uses `rancher.io/local-path`, `WaitForFirstConsumer` and reclaim policy `Delete`. Expansion was disabled. A 100 MiB test claim provisioned a directory on the 40 GiB mount. A BusyBox Pod wrote a file, and a replacement Pod read the same contents after SELinux categories changed. Deleting the temporary `storage-test` namespace removed the claim, PV and directory. No test resources remained.

**Deleting a namespace can destroy its application data.** Check claims, reclaim policies and backups first. A requested size is not a verified filesystem quota. A separate `Retain` class was discussed and deferred. Local data stays on this node even if the cluster grows. NAS storage over NFS is planned.

## K3s and administration

The official stable installer installed `v1.37.4+k3s1` with containerd `2.3.8-k3s1`. The systemd unit was enabled with startup initially paused for SELinux checks, then started. The API readiness checks, including etcd, passed. Record the current version before upgrades. The stable channel can change.

| Path | Purpose |
|---|---|
| `/etc/rancher/k3s/config.yaml` | Server settings, root-owned mode 0600 |
| `/etc/systemd/system/k3s.service` | Installed systemd service |
| `/etc/rancher/k3s/k3s.yaml` | K3s-managed admin credentials. K3s refreshes certificates here |
| `/etc/rancher/k3s/contexts.yaml` | Root-only context overlay, no copied credentials |
| `/home/malum/.bashrc` | Interactive Bash function for kubectl over SSH |
| `/home/malum/.local/share/bash-completion/completions/kubectl` | Generated Bash completion, tested interactively |

In an interactive Bash session as `malum`, `kubectl config current-context` should return `dynazenon`. This is a local context alias. The underlying cluster and user keys remain `default`. The function runs kubectl as root via sudo with `contexts.yaml` first and `k3s.yaml` second in KUBECONFIG. Review files and plugins before using them with this privileged function. Scripts can use `sudo /usr/local/bin/k3s kubectl` directly for the same cluster via its default context.

### Server configuration at installation

This is a reference copy. Compare with the live file before editing. Do not copy the bootstrap settings blindly onto joining nodes.

```yaml
cluster-init: true
disable:
  - servicelb
secrets-encryption: true
selinux: true
etcd-snapshot-schedule-cron: "0 */6 * * *"
etcd-snapshot-retention: 28
etcd-snapshot-compress: true
default-local-storage-path: /srv/kubernetes
kubelet-arg:
  - "system-reserved=cpu=250m,memory=768Mi"
  - "kube-reserved=cpu=500m,memory=1Gi"
```

Embedded etcd allows native snapshots and future control-plane expansion. ServiceLB is disabled so MetalLB can manage LoadBalancer services. Secrets encryption reported enabled with matching hashes. This protects Secrets in the datastore and does not encrypt application volumes. Reservations reduced schedulable capacity to 3250m CPU and 6161032 KiB memory, about 5.88 GiB before Pod requests. These figures describe scheduling capacity, not free memory.

## Networking and ingress

| Network | Observed state or plan |
|---|---|
| Wi-Fi `wlp2s0` | DHCP address `192.168.1.159/24`, gateway `192.168.1.1` at setup |
| Future server VLAN | `10.83.30.0/24`, likely Ethernet. Address and DHCP reservation undecided |
| Pod network | `10.42.0.0/16`, default Flannel configuration |
| Service network | `10.43.0.0/16`, cluster DNS `10.43.0.10` |

The host loaded `overlay` and `br_netfilter`. IPv4 forwarding and both bridge netfilter sysctls were enabled. The original `FedoraServer` zone allowed SSH, Cockpit and DHCPv6 client. Both runtime and permanent trusted sources were verified as **only** `10.42.0.0/16` and `10.43.0.0/16`. An accidental `/1` entry was removed. These trusted sources grant broad host access. Review actual reachability from a separate machine before publishing services. Kubernetes forwarding and NodePort rules require independent checks.

- **Traefik 3.8.1** runs in `kube-system` under the K3s Helm Controller. The standalone Helm CLI was absent. Use a `HelmChartConfig` for packaged chart overrides. No overrides were present. Avoid installing a second controller for the same ingress class.
- The Kubernetes Ingress and CRD providers were enabled. `IngressRoute` and `Middleware` use `traefik.io/v1alpha1`. Gateway API CRDs were installed but the provider was disabled. The dashboard flag was enabled. No public dashboard route was verified.
- Traefik's LoadBalancer Service was `10.43.92.198`, with ports 80 and 443 and allocated NodePorts 30852 and 30665. Recheck these values after any Service recreation. TLS was enabled on `websecure`. Public certificates, DNS and global redirects were deferred.
- **MetalLB v0.16.2** was installed from the native manifest. Controller and speaker were Ready in `metallb-system`. No address pool or L2 advertisement was configured. Before using Layer 2, confirm the final subnet, reserve an unused address outside DHCP allocation and verify reachability. One Traefik address can serve multiple hostnames.

## Recovery and remaining work

K3s is configured for compressed etcd snapshots every six hours, retaining 28 scheduled snapshots locally. A manual baseline was saved and listed as `dynazenon-baseline-dynasoldier-1797711152.zip` at 21:12 CET on 19 December 2026. **That baseline predates MetalLB installation.** Verify scheduled snapshots appear after the next interval. No restore was tested.

| Protect separately | Reason |
|---|---|
| `/var/lib/rancher/k3s/server/db/snapshots/` | Kubernetes datastore state, excluding application volume contents |
| `/var/lib/rancher/k3s/server/token` | Matching server token required to recover bootstrap data. Root-only mode 0600 was verified |
| Server config, context overlay and host configuration | Rebuild settings, mounts, SELinux equivalence and networking |
| `/srv/kubernetes` and database-native exports | Application data needs its own consistent backup |

The snapshot CLI warned about server-only flags while reading the shared configuration. The manual save and listing succeeded. Check actual snapshot timestamps before assuming the scheduler works. Do not remove server settings to silence those CLI warnings.

**Deferred by the owner.** Arrange encrypted off-machine backups and an isolated restore test when the NAS is available. Finalize the VLAN and DHCP plan before advertising a MetalLB address. Public DNS, certificates and ingress exposure await a separate decision. No need to install additional tooling to complete the reboot check.

## Operator references

[K3s configuration](https://docs.k3s.io/installation/configuration) · [Cluster access](https://docs.k3s.io/cluster-access) · [Backup and restore](https://docs.k3s.io/datastore/backup-restore) · [Snapshot CLI](https://docs.k3s.io/cli/etcd-snapshot) · [Networking requirements](https://docs.k3s.io/installation/requirements) · [Packaged Helm charts](https://docs.k3s.io/add-ons/helm) · [MetalLB configuration](https://metallb.io/configuration/)

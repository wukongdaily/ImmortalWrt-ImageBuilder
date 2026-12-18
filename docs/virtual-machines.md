# ESXi / PVE 镜像使用说明

24.10.x 和 25.12.x 的 x86-64 工作流默认在原有固件构建成功后生成两种虚拟磁盘，并上传到同一次 Release：

| 文件 | 用途 |
| --- | --- |
| `*squashfs-combined-efi.img.gz` | 原有压缩 RAW 固件 |
| `*squashfs-combined-efi-pve.qcow2` | PVE 导入用磁盘 |
| `*squashfs-combined-efi-esxi.vmdk` | ESXi 导入用 streamOptimized VMDK |
| `vm-images.sha256` | 上述文件的 SHA-256 校验值 |

磁盘保留所选固件版本、插件、分区大小和管理地址。工作流通过 `qemu-img compare` 检查两种磁盘的逻辑内容与 RAW 固件一致；转换失败会阻止该次发布。这是磁盘镜像，不是 ISO 安装盘，也不包含 VM 配置或 OVF/OVA。

## 构建

在 GitHub Actions 选择 `Build 24.10.x x86-64` 或 `Build 25.12.x x86-64`，正常选择版本和分区大小后运行。无需额外开关，两种虚拟机磁盘均默认生成。下载文件时核对文件名中的固件版本；这两套工作流沿用上游的共享 `Autobuild-x86-64` Release 标签。

## PVE

1. 新建一台 x86-64 虚拟机，建议 2 vCPU、1 GB 内存；BIOS 选 OVMF (UEFI)。添加 EFI Disk 时关闭 Pre-Enroll keys，以关闭 Secure Boot。先不创建系统磁盘。
2. 将 QCOW2 文件上传到 PVE 主机。按实际空闲 VMID、文件名和存储名替换下面示例：

```sh
qm disk import 100 /path/to/immortalwrt-版本-x86-64-generic-squashfs-combined-efi-pve.qcow2 local-lvm
```

3. 在 VM 的“硬件”页面找到导入后的“未使用的磁盘”，将它添加为 SATA 磁盘；在“选项 → 引导顺序”启用该磁盘并置于首位。先选 E1000 网卡，确保能启动并识别网络后，再按驱动情况改为 VirtIO。
4. 开机，按构建时指定的管理地址访问 LuCI。镜像文件格式是 QCOW2；导入后存储可以按其能力使用 RAW 或 QCOW2，不必强制指定 QCOW2。

## ESXi

1. 新建 Linux 64 位虚拟机，建议 2 vCPU、1 GB 内存；固件选 EFI，关闭 Secure Boot，先不创建系统磁盘。准备 SATA 控制器和 E1000/E1000e 网卡。
2. 把 `*-esxi.vmdk` 上传至 datastore。该文件为传输用 streamOptimized 磁盘，先在 ESXi 主机上导入为可运行的 VMFS 磁盘：

```sh
vmkfstools -i /vmfs/volumes/datastore1/upload/固件-esxi.vmdk \
  /vmfs/volumes/datastore1/ImmortalWrt/ImmortalWrt.vmdk -d thin
```

3. 输出目录应已存在，目标文件名应未占用。在虚拟机中选择“添加现有硬盘”，指向新生成的 `ImmortalWrt.vmdk` 描述文件，挂到 SATA 控制器；不要选择 `-flat.vmdk`，也不要直接挂原始上传文件。
4. 设置从该磁盘启动。需要 VMXNET3 时，先确认所选固件已包含相应驱动，再修改网卡类型。

## 网络与验证范围

网卡数量、连接顺序和桥接网络会影响 LAN/WAN 分配；初次启动请用虚拟机控制台核对接口。构建输入的自定义管理 IP 沿用原项目开机脚本，单网口情况下请以控制台实际配置为准。

本改动的自动校验覆盖镜像转换及磁盘内容一致性，不能替代 ESXi/PVE 的实际启动与网络测试。

参考：[QEMU 磁盘格式文档](https://www.qemu.org/docs/master/system/images.html)、[Proxmox qm 命令](https://pve.proxmox.com/pve-docs/qm.1.html)、[Broadcom 导入磁盘说明](https://knowledge.broadcom.com/external/article/405798)。

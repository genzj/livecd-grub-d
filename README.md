# livecd-grub-d

`livecd-grub-d` is an automated GRUB 2 helper script that generates a **"Local LiveCD"** submenu in your GRUB boot menu. It automatically scans a designated directory (e.g., `/livecd`) on a specified partition for bootable Linux Live ISO files and generates entries to boot them directly without unpacking or modifying the ISOs.

## Features

- **Native ISO Booting**: Loads each ISO's internal GRUB menu (`loopback.cfg` / `grub.cfg`) via GRUB's `configfile` command, preserving all original kernel choices, accessibility options, and boot flags.
- **Environment Block Loading**: Probes and loads internal ISO environment variables (`grubenv`) via `load_env -f`.
- **Single Source of Truth**: Configured via a single partition filesystem UUID.
- **Safe & Non-Intrusive**: Mounts the target partition read-only under a temporary directory during `grub-mkconfig` execution and automatically cleans up afterwards.
- **Terminal Progress Feedback**: Displays status reports to `stderr` during `grub-mkconfig` detailing discovered ISO files or mount errors.

---

## Tested ISOs

### Confirmed Working
- **Arch Linux**: `archlinux-2026.08.01-x86_64.iso`

### Unsupported / Non-Working ISOs
- `gparted-live-1.8.1-3-amd64.iso`
- `lfslivecd-x86_64-6.3-r2145.iso`

---

## Directory Structure & Configuration Example

Below is a simple guide showing how your partition and ISO files should be organized on your drive.

### 1. File & Partition Layout

Suppose you have a dedicated partition (e.g. `/dev/nvme0n1p6` or `/dev/sda3`) with filesystem UUID `a1b2c3d4-e5f6-7890-abcd-ef1234567890`.

Create a folder named `livecd` at the top level (root) of that partition and place your bootable `.iso` files inside:

```text
Target Partition (UUID: a1b2c3d4-e5f6-7890-abcd-ef1234567890)
└── / (root level of partition)
    └── livecd/                              <-- LIVECD_REL_DIR=/livecd
        ├── archlinux-2026.08.01-x86_64.iso  <-- Live ISO
        ├── ubuntu-24.04-desktop-amd64.iso   <-- Live ISO
        └── fedora-workstation-Live-x86.iso  <-- Live ISO
```

### 2. Setting `.env` Variables

Based on the layout above, configure `.env`:

* **`PART_UUID`**: The unique filesystem UUID of the partition containing your ISO folder.
  * You can find your partition's UUID by opening a terminal and running `lsblk -f` or `blkid`. Look for the partition holding your `livecd` folder.
* **`LIVECD_REL_DIR`**: The path to the folder containing your ISO files **relative to the root of that partition**.
  * If the folder is named `livecd` at the top of the partition, set `LIVECD_REL_DIR=/livecd`.

Your `.env` file should look like this:

```env
# Configuration for livecd-grub-d

PART_UUID=a1b2c3d4-e5f6-7890-abcd-ef1234567890
LIVECD_REL_DIR=/livecd
```

---

## Prerequisites

- **GRUB 2** (supports UEFI and BIOS systems)
- **Linux utilities**: `make`, `sed`, `findmnt` (or `blkid` / `findfs`)

---

## Installation & Setup

### 1. Clone the Repository

```bash
git clone https://github.com/your-username/livecd-grub-d.git
cd livecd-grub-d
```

### 2. Configuration

Copy the sample environment file to `.env`:

```bash
cp .env.sample .env
```

Edit `.env` and set your `PART_UUID` and `LIVECD_REL_DIR` as shown in the example above.

> **Note**: `.env` is ignored by `.gitignore` to protect your private system partition information when publishing to GitHub.

### 3. Build

Generate the executable `42_livecd` script using your `.env` configuration:

```bash
make
```

### 4. Install

Install `42_livecd` into `/etc/grub.d/`:

```bash
sudo make install
```

### 5. Update GRUB Configuration

Regenerate your GRUB boot config:

- **Arch Linux / Fedora / RHEL**:
  ```bash
  sudo grub-mkconfig -o /boot/grub/grub.cfg
  ```

- **Ubuntu / Debian**:
  ```bash
  sudo update-grub
  ```

---

## Uninstallation

To remove `42_livecd` from `/etc/grub.d/`:

```bash
sudo make uninstall
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

---

## License

[MIT License](LICENSE)

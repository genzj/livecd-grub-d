# livecd-grub-d

`livecd-grub-d` is an automated GRUB 2 helper script that generates a **"Local LiveCD"** submenu in your GRUB boot menu. It automatically scans a designated directory (e.g., `/livecd`) on a specified partition for bootable Linux Live ISO files and generates entries to boot them directly without unpacking or modifying the ISOs.

## Features

- **Native ISO Booting**: Loads each ISO's internal GRUB menu (`loopback.cfg` / `grub.cfg`) via GRUB's `configfile` command, preserving all original kernel choices, accessibility options, and boot flags.
- **Environment Block Loading**: Probes and loads internal ISO environment variables (`grubenv`) via `load_env -f`.
- **Single Source of Truth**: Configured via a single partition filesystem UUID.
- **Safe & Non-Intrusive**: Mounts the target partition read-only under a temporary directory during `grub-mkconfig` execution and automatically cleans up afterwards.
- **Terminal Progress Feedback**: Displays status reports to `stderr` during `grub-mkconfig` detailing discovered ISO files or mount errors.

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

Find the filesystem UUID of the partition containing your `/livecd` folder:

```bash
lsblk -f
# or
blkid
```

Edit `.env` and set your partition UUID:

```env
PART_UUID=a1b2c3d4-e5f6-7890-abcd-ef1234567890
LIVECD_REL_DIR=/livecd
```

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

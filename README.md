# LiveInjection
Inject files to Linux Live OS. Worked with Ventoy injection plugin.  
Please refer https://ventoy.net/en/doc_live_injection.html for details.

## Live Directory Mode

In addition to the classic mode (packing sysroot into the archive), this fork supports **live directory mode** where the sysroot directory lives directly on the Ventoy USB partition. Files are copied from the USB at boot time — no repacking needed after edits.

### Usage

1. Create a sysroot directory on the Ventoy USB, mirroring the root filesystem:
   ```
   /sysroot/artix/
     etc/profile.d/my-script.sh
     usr/local/bin/my-tool.sh
     root/.zshrc
   ```

2. Generate the hooks archive into the sysroot directory (one-time):
   ```sh
   sh pack.sh --live /sysroot/artix /mnt/ventoy/sysroot/artix
   ```
   - First argument: absolute path on the USB (baked into the archive)
   - Second argument: host path to write the archive to (default: current directory)

3. Configure `ventoy.json` — the archive lives inside the sysroot directory:
   ```json
   {
       "injection": [
           {
               "image": "/ISO/artix-base-openrc.iso",
               "archive": "/sysroot/artix/.live_injection.tar.gz"
           }
       ]
   }
   ```

4. Edit files directly in the sysroot directory — changes take effect on next boot.

### Multiple ISOs

Each ISO can have its own sysroot, or share one:

```json
{
    "injection": [
        {
            "image": "/ISO/artix.iso",
            "archive": "/sysroot/artix/.live_injection.tar.gz"
        },
        {
            "image": "/ISO/archlinux.iso",
            "archive": "/sysroot/artix/.live_injection.tar.gz"
        }
    ]
}
```

Or use `parent` to match all ISOs in a directory:

```json
{
    "injection": [
        {
            "parent": "/ISO/linux",
            "archive": "/sysroot/linux/.live_injection.tar.gz"
        }
    ]
}
```

### How it works

- `pack.sh --live` creates a minimal archive (~2KB) containing only hook scripts and a `sysroot_path` file
- At boot, hooks mount the Ventoy USB partition via device mapper and copy files from the sysroot directory into the live OS root
- Supports exFAT, vfat, ext4, and ext2 partitions (explicit filesystem probing for busybox compatibility)

### Classic mode

The original behavior is unchanged. Running `sh pack.sh` without `--live` packs the `sysroot/` directory into the archive as before.

# LiveInjection
Inject files to Linux Live OS. Worked with Ventoy injection plugin.  
Please refer https://ventoy.net/en/doc_live_injection.html for details.

## Live Directory Mode

In addition to the classic mode (packing sysroot into the archive), this fork supports **live directory mode** where the sysroot directory lives directly on the Ventoy USB partition. Files are copied from the USB at boot time — no repacking needed after edits.

### Usage

1. Place your files in a `sysroot/` directory on the Ventoy USB (e.g. `/sysroot/etc/profile.d/my-script.sh`)

2. Pack hooks only (one-time):
   ```sh
   sh pack.sh --live /sysroot
   ```
   The argument is the path to the sysroot directory on the Ventoy USB partition (default: `/sysroot`).

3. Place `live_injection.tar.gz` on the USB and configure `ventoy.json` as usual:
   ```json
   {
       "injection": [
           {
               "image": "/ISO/your-distro.iso",
               "archive": "/live_injection.tar.gz"
           }
       ]
   }
   ```

4. Edit files directly in the `sysroot/` directory on the USB — changes take effect on next boot without repacking.

### How it works

- `pack.sh --live <path>` creates a minimal archive containing only the hook scripts and a `sysroot_path` file (no `sysroot.tar.gz`)
- At boot, the hooks detect live directory mode, mount the Ventoy USB partition, and copy files from the specified path into the live OS root
- Falls back gracefully: if the directory isn't found on any partition, an error is logged

### Classic mode

The original behavior is unchanged. Running `sh pack.sh` without `--live` packs the `sysroot/` directory into the archive as before.

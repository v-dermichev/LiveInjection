#!/bin/sh

if [ ! -d ./internal ]; then
    echo "Please run under the correct directory!"
    exit 1
fi

tmpdir=__tmp__
workdir=live_injection_7ed136ec_7a61_4b54_adc3_ae494d5106ea

[ -d ./$tmpdir ] && rm -rf ./$tmpdir

mkdir -p ./$tmpdir/$workdir

if [ "$1" = "--live" ]; then
    # Usage: sh pack.sh --live <usb_path> [host_dir]
    #   usb_path: absolute path on USB (e.g. /sysroot/artix)
    #   host_dir: where to write the archive (e.g. /mnt/ventoy/sysroot/artix)
    #             defaults to current directory
    usb_path="${2:-/sysroot}"
    host_dir="${3:-.}"
    host_dir=$(cd "$host_dir" 2>/dev/null && pwd || echo "$host_dir")

    echo "live directory mode: sysroot at '$usb_path' on Ventoy USB"
    echo "$usb_path" > $tmpdir/$workdir/sysroot_path
else
    host_dir="$(pwd)"
    echo "packing sysroot ..."
    tar czf $tmpdir/$workdir/sysroot.tar.gz sysroot
fi

cd ./$tmpdir

cp -a ../internal/distro  ./$workdir/
cp -a ../internal/hook.sh ./$workdir/
sed -i 's/\r$//' ./$workdir/hook.sh

if [ "$1" = "--live" ]; then
    outfile="$host_dir/.live_injection.tar.gz"
else
    outfile="$host_dir/live_injection.tar.gz"
fi

echo "packing archive ..."
tar czf "$outfile" $workdir

cd ..

rm -rf ./$tmpdir

if [ -f "$outfile" ]; then
    echo ""
    echo "========== SUCCESS ============"
    echo "Archive: $outfile"
    if [ "$1" = "--live" ]; then
        echo ""
        echo "ventoy.json:"
        echo "  \"archive\": \"$usb_path/.live_injection.tar.gz\""
    fi
    echo ""
else
    echo ""
    echo "========== FAILED ============"
    echo ""
fi

#!/bin/sh

get_live_uid_gid() {
    vnewroot=$1

    if [ ! -f $vnewroot/etc/passwd ]; then
        echo ""; return
    fi

    vusercnt=$(ls -1 $vnewroot/home/ | wc -l)
    if [ $vusercnt -ne 1 ]; then
        echo ""; return
    fi

    vlive=$(ls -1 $vnewroot/home/)
    grep "^$vlive" $vnewroot/etc/passwd | awk -F: '{print $3":"$4}'
}

chown_for_live() {
    vdir=$1
    vnewsys=$2

    vid=$(get_live_uid_gid $vnewsys)
    if [ -z "$vid" ]; then
        return
    fi

    volddir=$(pwd)
    cd $vdir
    find . | while read line; do
        if [ "$line" = "." ]; then
            continue
        fi

        if [ -f "$line" ]; then
            chown $vid "$line"
        elif [ -d "$line" ]; then
            vpath=${line#*/}
            if [ ! -d "$vnewsys/$vpath" ]; then
                chown $vid "$line"
            fi
        fi
    done
    cd $volddir
}

copy_sysroot_to() {
    vroot=$1
    datadir=$(ls -1 / | grep live_injection_)

    [ -d $vroot/etc ] || return 0

    if [ -d /$datadir/sysroot ]; then
        chown_for_live "/$datadir/sysroot" $vroot
        cp -a /$datadir/sysroot/* $vroot/
        return 0
    fi

    [ -f /$datadir/sysroot_path ] || return 0

    vtpath=$(cat /$datadir/sysroot_path | tr -d '\r\n ')
    vtmnt=""

    for mnt in $(awk '{print $2}' /proc/mounts 2>/dev/null); do
        if [ -d "$mnt/$vtpath" ]; then
            vtmnt=$mnt
            break
        fi
    done

    if [ -z "$vtmnt" ]; then
        vtmnt=/ventoy_live_mnt
        mkdir -p $vtmnt
        mounted=0

        for dev in \
            $(ls /dev/mapper/ 2>/dev/null | grep -v control | sed 's|^|/dev/mapper/|') \
            /dev/vda1 /dev/vda2 /dev/sda1 /dev/sda2 /dev/sdb1 /dev/sdb2 \
            /dev/sdc1 /dev/sdc2 /dev/nvme0n1p1 /dev/nvme0n1p2; do
            [ -b "$dev" ] || continue
            umount $vtmnt 2>/dev/null
            for fstype in exfat vfat ext4 ext2; do
                mount -t $fstype -o ro $dev $vtmnt 2>/dev/null && break
                mount -t $fstype $dev $vtmnt 2>/dev/null && break
            done
            if mount | grep -q " $vtmnt "; then
                if [ -d "$vtmnt/$vtpath" ]; then
                    mounted=1
                    break
                fi
                umount $vtmnt 2>/dev/null
            fi
        done

        if [ "$mounted" != "1" ]; then
            return 1
        fi
    fi

    chown_for_live "$vtmnt/$vtpath" $vroot
    cp -a $vtmnt/$vtpath/* $vroot/

    if [ "$vtmnt" = "/ventoy_live_mnt" ]; then
        umount $vtmnt 2>/dev/null
    fi
}

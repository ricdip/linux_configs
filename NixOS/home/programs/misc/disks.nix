{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # partitioning
    e2fsprogs # utilities for ext2/ext3/ext4 filesystems
    btrfs-progs # utilities for the btrfs filesystem
    exfatprogs # utilities for exFAT filesystem
    dosfstools # utilities for FAT and VFAT filesystems
    ntfs3g # FUSE-based NTFS driver with full write support
    parted # create, destroy, resize, check, and copy partitions
    gparted # graphical disk partitioning tool
    gptfdisk # partitioning tools for Globally Unique Identifier (GUID) Partition Table (GPT) disks
    mdadm # managing RAID arrays under Linux
    zfs # ZFS Filesystem Linux Userspace Tools
    # crypt
    cryptsetup # LUKS
    veracrypt # free open source filesystem on-the-fly encryption
    # recovery
    testdisk # data recovery utilities (`testdisk` and `photorec` commands)
    ddrescue # GNU ddrescue, a data recovery tool
    ddrescueview # tool to graphically examine ddrescue mapfiles
    extundelete # utility that can recover deleted files from an ext3 or ext4 partition
    fsarchiver # file system archiver for linux
    sleuthkit # forensic/data recovery tool
    # monitoring
    smartmontools # tools for monitoring the health of hard drives
    gsmartcontrol # hard disk drive health inspection tool
    ncdu # disk usage analyzer
    gnome-disk-utility # udisks graphical front-end
    # misc
    # ventoy-full # a new bootable USB solution (removed because is marked as insecure)
    nwipe # securely erase disks (HDDs)
    hdparm # tool to get/set ATA/SATA drive parameters under Linux
    grub2_efi # GNU GRUB EFI
  ];
}

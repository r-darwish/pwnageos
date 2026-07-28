#!/bin/bash

set -e

rm -f bin/boot.img
mkfs.msdos -C bin/boot.img -F12 1440
mcopy -i bin/boot.img bin/*.bin ::
dd conv=notrunc if=bin/bootloader of=bin/boot.img bs=512 count=1

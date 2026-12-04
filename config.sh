#!/usr/bin/env bash

# Kernel name
KERNEL_NAME="ZoyaKernel"
# Kernel Build variables
USER="KanaWesleyYamada"
HOST="ZoyaBorisovnaBelova"
TIMEZONE="Asia/Jakarta"
# AnyKernel
ANYKERNEL_REPO="https://github.com/LoggingNewMemory/ZoyaKernel-anykernel"
ANYKERNEL_BRANCH="gki"
# Kernel Source
KERNEL_REPO="https://github.com/LoggingNewMemory/ZoyaKernel-android12-5.10"
KERNEL_BRANCH="${KERNEL_BRANCH_ENV:-zoyakernel-stable}"
KERNEL_DEFCONFIG="gki_defconfig"
# Release repository
GKI_RELEASES_REPO="https://github.com/LoggingNewMemory/ZoyaKernel-Release"
# Clang
CLANG_URL="https://github.com/LineageOS/android_prebuilts_clang_kernel_linux-x86_clang-r416183b/archive/refs/heads/lineage-20.0.tar.gz"
CLANG_BRANCH=""
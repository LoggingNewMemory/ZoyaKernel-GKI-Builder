#!/usr/bin/env bash
# selinux.sh
# SELinux rule injections for ZoyaKernel modules
# Sourced by build.sh — must be called from inside $KSRC
# Author: Kana Wesley Yamada

if [[ -f "drivers/kernelsu/selinux/rules.c" ]]; then
    SELINUX_RULES_C="drivers/kernelsu/selinux/rules.c"
elif [[ -f "drivers/KanaKSUCore/selinux/rules.c" ]]; then
    SELINUX_RULES_C="drivers/KanaKSUCore/selinux/rules.c"
elif [[ -f "drivers/YamadaKSUCore/selinux/rules.c" ]]; then
    SELINUX_RULES_C="drivers/YamadaKSUCore/selinux/rules.c"
else
    error "selinux.sh: KernelSU or YamadaKSUCore not found!"
    exit 1
fi

inject_selinux() {
    local label="$1"
    local rules="$2"

    log "Injecting ${label} SELinux rules..."
    if grep -q 'ksu_policydb_fixup_len(db, "apply_kernelsu_rules");' "$SELINUX_RULES_C"; then
        sed -i -e "0,/ksu_policydb_fixup_len(db, \"apply_kernelsu_rules\");/ {
            /ksu_policydb_fixup_len(db, \"apply_kernelsu_rules\");/i ${rules}
        }" "$SELINUX_RULES_C"
    else
        sed -i -e "0,/rcu_assign_pointer(selinux_state.policy, pol);/ {
            /rcu_assign_pointer(selinux_state.policy, pol);/i ${rules}
        }" "$SELINUX_RULES_C"
    fi
}

# ---------------------------------------------------------------------------
# Zoya Sleep — allow kernel to read screen and backlight state
# ---------------------------------------------------------------------------
inject_selinux "Zoya Sleep" \
    '    ksu_allow(db, "kernel", "sysfs_leds", "dir", "search");\n\
    ksu_allow(db, "kernel", "sysfs_leds", "file", "read");\n\
    ksu_allow(db, "kernel", "sysfs_leds", "file", "open");\n\
    ksu_allow(db, "kernel", "sysfs_leds", "file", "getattr");\n\
    ksu_allow(db, "kernel", "sysfs_backlight", "dir", "search");\n\
    ksu_allow(db, "kernel", "sysfs_backlight", "file", "read");\n\
    ksu_allow(db, "kernel", "sysfs_backlight", "file", "open");\n\
    ksu_allow(db, "kernel", "sysfs_backlight", "file", "getattr");\n\
    ksu_allow(db, "kernel", "sysfs_drm", "dir", "search");\n\
    ksu_allow(db, "kernel", "sysfs_drm", "file", "read");\n\
    ksu_allow(db, "kernel", "sysfs_drm", "file", "open");\n\
    ksu_allow(db, "kernel", "sysfs_drm", "file", "getattr");\n\
    ksu_allow(db, "kernel", "sysfs", "dir", "search");\n\
    ksu_allow(db, "kernel", "sysfs", "file", "read");\n\
    ksu_allow(db, "kernel", "sysfs", "file", "open");\n\
    ksu_allow(db, "kernel", "sysfs", "file", "getattr");\n'

# ---------------------------------------------------------------------------
# NTSYNC — Allow kernel worker to relabel device node
# ---------------------------------------------------------------------------
inject_selinux "NTSYNC" \
    '    ksu_allow(db, "kernel", "device", "chr_file", "setattr");\n\
    ksu_allow(db, "kernel", "device", "chr_file", "relabelfrom");\n\
    ksu_allow(db, "kernel", "gpu_device", "chr_file", "relabelto");\n\
    ksu_allow(db, "kernel", "gpu_device", "chr_file", "setattr");\n'

# ---------------------------------------------------------------------------
# Zoya CPUSet — cpuset read/write
# ---------------------------------------------------------------------------
inject_selinux "Zoya CPUSet" \
    '    ksu_allow(db, "kernel", "cgroup", "dir", "search");\n\
    ksu_allow(db, "kernel", "cgroup", "dir", "write");\n\
    ksu_allow(db, "kernel", "cgroup", "dir", "getattr");\n\
    ksu_allow(db, "kernel", "cgroup", "file", "getattr");\n\
    ksu_allow(db, "kernel", "cgroup", "file", "read");\n\
    ksu_allow(db, "kernel", "cgroup", "file", "write");\n\
    ksu_allow(db, "kernel", "cgroup", "file", "open");\n'

# ---------------------------------------------------------------------------
# Governor Enforcer — allow kernel to write to cpufreq policy nodes
# ---------------------------------------------------------------------------
inject_selinux "Governor Enforcer" \
    '    ksu_allow(db, "kernel", "sysfs_devices_system_cpu", "dir", "search");\n\
    ksu_allow(db, "kernel", "sysfs_devices_system_cpu", "dir", "getattr");\n\
    ksu_allow(db, "kernel", "sysfs_devices_system_cpu", "file", "read");\n\
    ksu_allow(db, "kernel", "sysfs_devices_system_cpu", "file", "write");\n\
    ksu_allow(db, "kernel", "sysfs_devices_system_cpu", "file", "open");\n\
    ksu_allow(db, "kernel", "sysfs_devices_system_cpu", "file", "getattr");\n'

# ---------------------------------------------------------------------------
# Zoya ZRAM — allow kernel to write vma_ra_enabled
# ---------------------------------------------------------------------------
inject_selinux "Zoya ZRAM" \
    '    ksu_allow(db, "kernel", "sysfs", "file", "write");\n'

# ---------------------------------------------------------------------------
# ZoyaKernel Manager Config Storage (kernel config reader)
# ---------------------------------------------------------------------------
inject_selinux "ZoyaKernel Manager Storage" \
    '    ksu_allow(db, "kernel", "kernel", "capability", "dac_read_search");\n\
    ksu_allow(db, "kernel", "kernel", "capability", "dac_override");\n\
    ksu_allow(db, "kernel", "system_data_root_file", "dir", "search");\n\
    ksu_allow(db, "kernel", "system_data_file", "dir", "search");\n\
    ksu_allow(db, "kernel", "system_data_file", "file", "read");\n\
    ksu_allow(db, "kernel", "system_data_file", "file", "open");\n\
    ksu_allow(db, "kernel", "system_data_file", "file", "getattr");\n\
    ksu_allow(db, "kernel", "packages_list_file", "file", "read");\n\
    ksu_allow(db, "kernel", "packages_list_file", "file", "open");\n\
    ksu_allow(db, "kernel", "packages_list_file", "file", "getattr");\n\
    ksu_allow(db, "kernel", "app_data_file", "dir", "search");\n\
    ksu_allow(db, "kernel", "app_data_file", "dir", "getattr");\n'

log "All SELinux rules injected successfully"
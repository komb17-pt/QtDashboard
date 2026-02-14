#include "memoryprovider.h"
#include <mach/mach.h>
#include <sys/sysctl.h>
#include <array>
#include <QLoggingCategory>

Q_LOGGING_CATEGORY(lcMemoryProvider, "dashboard.memory")

MemoryProvider::MemoryProvider(QObject *parent)
    : QObject(parent)
{
    // Total physical memory (constant)
    std::array<int, 2> mib = { CTL_HW, HW_MEMSIZE };
    uint64_t memSize = 0;
    size_t len = sizeof(memSize);
    if (sysctl(mib.data(), static_cast<u_int>(mib.size()), &memSize, &len, nullptr, 0) == 0) {
        m_totalGb = static_cast<double>(memSize) / (1024.0 * 1024.0 * 1024.0);
    } else {
        qCWarning(lcMemoryProvider) << "sysctl failed to get memory size";
    }

    sample();
    connect(&m_timer, &QTimer::timeout, this, &MemoryProvider::sample);
    m_timer.start(2000);
}

void MemoryProvider::sample()
{
    vm_statistics64_data_t vmStat;
    mach_msg_type_number_t count = HOST_VM_INFO64_COUNT;

    kern_return_t kr = host_statistics64(mach_host_self(),
                                         HOST_VM_INFO64,
                                         reinterpret_cast<host_info64_t>(&vmStat),
                                         &count);
    if (kr != KERN_SUCCESS) {
        qCWarning(lcMemoryProvider) << "host_statistics64 failed:" << kr;
        return;
    }

    const auto pageSize = static_cast<double>(vm_page_size);
    const double toGb = 1.0 / (1024.0 * 1024.0 * 1024.0);

    double active     = vmStat.active_count * pageSize * toGb;
    double wired      = vmStat.wire_count * pageSize * toGb;
    double compressed = vmStat.compressor_page_count * pageSize * toGb;
    double inactive   = vmStat.inactive_count * pageSize * toGb;
    double free_mem   = vmStat.free_count * pageSize * toGb;

    // "Used" matches Activity Monitor: total - free - inactive (approximately)
    m_usedGb = m_totalGb - free_mem - inactive;
    m_wiredGb = wired;
    m_compressedGb = compressed;

    // Clamp to valid range
    if (m_usedGb < 0) {
        m_usedGb = 0;
    }
    if (m_usedGb > m_totalGb) {
        m_usedGb = m_totalGb;
    }

    Q_UNUSED(active)

    emit memoryChanged();
}

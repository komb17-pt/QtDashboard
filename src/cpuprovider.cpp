#include "cpuprovider.h"
#include <QLoggingCategory>

Q_LOGGING_CATEGORY(lcCpuProvider, "dashboard.cpu")

CpuProvider::CpuProvider(QObject *parent)
    : QObject(parent)
{
    sample();
    connect(&m_timer, &QTimer::timeout, this, &CpuProvider::sample);
    m_timer.start(1000);
}

QList<CpuProvider::CoreTicks> CpuProvider::fetchCoreTicks() const
{
    natural_t cpuCount = 0;
    processor_info_array_t cpuInfo = nullptr;
    mach_msg_type_number_t infoCount = 0;

    kern_return_t kr = host_processor_info(mach_host_self(),
                                           PROCESSOR_CPU_LOAD_INFO,
                                           &cpuCount,
                                           &cpuInfo,
                                           &infoCount);
    if (kr != KERN_SUCCESS) {
        qCWarning(lcCpuProvider) << "host_processor_info failed:" << kr;
        if (cpuInfo != nullptr) {
            vm_deallocate(mach_task_self(),
                          reinterpret_cast<vm_address_t>(cpuInfo),
                          infoCount * sizeof(integer_t));
        }
        return {};
    }

    QList<CoreTicks> result;
    result.reserve(static_cast<int>(cpuCount));

    for (natural_t i = 0; i < cpuCount; ++i) {
        // reinterpret_cast required — Mach API returns integer_t* for structured data
        auto *ticks = reinterpret_cast<processor_cpu_load_info_data_t *>(cpuInfo) + i;

        uint64_t idle  = ticks->cpu_ticks[CPU_STATE_IDLE];
        uint64_t total = idle
                       + ticks->cpu_ticks[CPU_STATE_USER]
                       + ticks->cpu_ticks[CPU_STATE_SYSTEM]
                       + ticks->cpu_ticks[CPU_STATE_NICE];

        result.append({ idle, total });
    }

    vm_deallocate(mach_task_self(),
                  reinterpret_cast<vm_address_t>(cpuInfo),
                  infoCount * sizeof(integer_t));

    return result;
}

double CpuProvider::computeCoreUsage(natural_t coreIndex, const CoreTicks &ticks) const
{
    if (m_firstSample || coreIndex >= static_cast<natural_t>(m_prevIdle.size())) {
        return 0.0;
    }

    // Guard against counter wrap (suspend/resume or overflow)
    if (ticks.idle < m_prevIdle[coreIndex] || ticks.total < m_prevTotal[coreIndex]) {
        return 0.0;
    }

    uint64_t dIdle  = ticks.idle  - m_prevIdle[coreIndex];
    uint64_t dTotal = ticks.total - m_prevTotal[coreIndex];

    if (dTotal == 0) {
        return 0.0;
    }

    return 100.0 * (1.0 - static_cast<double>(dIdle) / static_cast<double>(dTotal));
}

void CpuProvider::storePrevTicks(natural_t coreIndex, const CoreTicks &ticks)
{
    if (coreIndex >= static_cast<natural_t>(m_prevIdle.size())) {
        m_prevIdle.append(ticks.idle);
        m_prevTotal.append(ticks.total);
    } else {
        m_prevIdle[coreIndex] = ticks.idle;
        m_prevTotal[coreIndex] = ticks.total;
    }
}

void CpuProvider::sample()
{
    QList<CoreTicks> coreTicks = fetchCoreTicks();
    if (coreTicks.isEmpty()) {
        return;
    }

    m_coreCount = static_cast<int>(coreTicks.size());
    double totalUsage = 0.0;
    QVariantList cores;
    cores.reserve(coreTicks.size());

    for (natural_t i = 0; i < static_cast<natural_t>(coreTicks.size()); ++i) {
        double coreUsage = computeCoreUsage(i, coreTicks[i]);
        cores.append(coreUsage);
        totalUsage += coreUsage;
        storePrevTicks(i, coreTicks[i]);
    }

    m_firstSample = false;
    m_usage = m_coreCount > 0 ? totalUsage / m_coreCount : 0.0;
    m_coreUsages = cores;
    emit usageChanged();
}

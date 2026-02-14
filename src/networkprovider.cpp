#include "networkprovider.h"
#include <ifaddrs.h>
#include <net/if.h>
#include <net/if_dl.h>
#include <cstring>
#include <QLoggingCategory>

Q_LOGGING_CATEGORY(lcNetworkProvider, "dashboard.network")

NetworkProvider::NetworkProvider(QObject *parent)
    : QObject(parent)
{
    m_elapsed.start();
    sample();
    connect(&m_timer, &QTimer::timeout, this, &NetworkProvider::sample);
    m_timer.start(1000);
}

NetworkProvider::ByteCounts NetworkProvider::fetchByteCounts() const
{
    struct ifaddrs *ifList = nullptr;
    if (getifaddrs(&ifList) != 0) {
        qCWarning(lcNetworkProvider) << "getifaddrs failed";
        return {};
    }

    ByteCounts counts;

    for (struct ifaddrs *ifa = ifList; ifa != nullptr; ifa = ifa->ifa_next) {
        if (ifa->ifa_addr == nullptr) {
            continue;
        }
        if (ifa->ifa_addr->sa_family != AF_LINK) {
            continue;
        }
        if (std::strcmp(ifa->ifa_name, "lo0") == 0) {
            continue;
        }

        auto *ifData = static_cast<struct if_data *>(ifa->ifa_data);
        if (ifData) {
            counts.bytesIn  += ifData->ifi_ibytes;
            counts.bytesOut += ifData->ifi_obytes;
        }
    }

    freeifaddrs(ifList);
    return counts;
}

void NetworkProvider::computeSpeeds(const ByteCounts &counts)
{
    if (!m_firstSample) {
        // Guard against counter wrap (interface restart or overflow)
        if (counts.bytesIn < m_prevBytesIn || counts.bytesOut < m_prevBytesOut) {
            m_downloadSpeed = 0.0;
            m_uploadSpeed = 0.0;
        } else {
            double elapsed = static_cast<double>(m_elapsed.elapsed()) / 1000.0;
            if (elapsed > 0) {
                m_downloadSpeed = static_cast<double>(counts.bytesIn  - m_prevBytesIn)  / elapsed;
                m_uploadSpeed   = static_cast<double>(counts.bytesOut - m_prevBytesOut) / elapsed;
            }
        }
    }

    m_prevBytesIn  = counts.bytesIn;
    m_prevBytesOut = counts.bytesOut;
    m_firstSample  = false;
    m_elapsed.restart();
}

void NetworkProvider::sample()
{
    ByteCounts counts = fetchByteCounts();
    computeSpeeds(counts);
    emit speedChanged();
}

QString NetworkProvider::formatSpeed(double bytesPerSec)
{
    if (bytesPerSec < 1024.0) {
        return QString::number(static_cast<int>(bytesPerSec)) + " B/s";
    }
    if (bytesPerSec < 1024.0 * 1024.0) {
        return QString::number(bytesPerSec / 1024.0, 'f', 1) + " KB/s";
    }
    if (bytesPerSec < 1024.0 * 1024.0 * 1024.0) {
        return QString::number(bytesPerSec / (1024.0 * 1024.0), 'f', 1) + " MB/s";
    }
    return QString::number(bytesPerSec / (1024.0 * 1024.0 * 1024.0), 'f', 2) + " GB/s";
}

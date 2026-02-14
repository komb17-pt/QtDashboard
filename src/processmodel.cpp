#include "processmodel.h"
#include <libproc.h>
#include <sys/sysctl.h>
#include <QLoggingCategory>
#include <algorithm>
#include <array>

Q_LOGGING_CATEGORY(lcProcessModel, "dashboard.processes")

ProcessModel::ProcessModel(QObject *parent)
    : QAbstractListModel(parent)
{
    m_elapsed.start();
    refresh();
    connect(&m_timer, &QTimer::timeout, this, &ProcessModel::refresh);
    m_timer.start(3000);
}

int ProcessModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : static_cast<int>(m_processes.size());
}

QVariant ProcessModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() >= m_processes.size()) {
        return {};
    }

    const auto &proc = m_processes[index.row()];
    switch (role) {
    case PidRole:        return proc.pid;
    case NameRole:       return proc.name;
    case CpuPercentRole: return proc.cpuPercent;
    case MemoryMbRole:   return proc.memoryMb;
    default:             return {};
    }
}

QHash<int, QByteArray> ProcessModel::roleNames() const
{
    return {
        { PidRole,        "pid" },
        { NameRole,       "name" },
        { CpuPercentRole, "cpuPercent" },
        { MemoryMbRole,   "memoryMb" }
    };
}

QList<pid_t> ProcessModel::fetchPids() const
{
    int pidCount = proc_listallpids(nullptr, 0);
    if (pidCount <= 0) {
        qCWarning(lcProcessModel) << "proc_listallpids failed";
        return {};
    }

    QList<pid_t> pids(pidCount);
    pidCount = proc_listallpids(pids.data(), pidCount * static_cast<int>(sizeof(pid_t)));
    if (pidCount <= 0) {
        qCWarning(lcProcessModel) << "proc_listallpids returned no processes";
        return {};
    }

    pids.resize(pidCount);
    return pids;
}

QList<ProcessInfo> ProcessModel::collectProcesses(const QList<pid_t> &pids,
                                                   double elapsedSec,
                                                   QHash<int, PrevTimes> &newPrevTimes) const
{
    QList<ProcessInfo> result;

    for (pid_t pid : pids) {
        struct proc_taskinfo taskInfo{};
        int size = proc_pidinfo(pid, PROC_PIDTASKINFO, 0,
                                &taskInfo, sizeof(taskInfo));
        if (size != static_cast<int>(sizeof(taskInfo))) {
            continue;
        }

        std::array<char, 256> nameBuffer{};
        proc_name(pid, nameBuffer.data(), nameBuffer.size());

        uint64_t userTime   = taskInfo.pti_total_user;
        uint64_t systemTime = taskInfo.pti_total_system;
        double cpuPercent = 0.0;

        if (m_prevTimes.contains(pid)) {
            const auto &prev = m_prevTimes[pid];
            uint64_t dUser = userTime - prev.userTime;
            uint64_t dSys  = systemTime - prev.systemTime;
            double elapsedNs = elapsedSec * 1.0e9;
            if (elapsedNs > 1.0e6) {
                cpuPercent = 100.0 * static_cast<double>(dUser + dSys) / elapsedNs;
            }
        }

        newPrevTimes[pid] = { userTime, systemTime };

        double memMb = static_cast<double>(taskInfo.pti_resident_size) / (1024.0 * 1024.0);

        if (cpuPercent > 0.1 || memMb > 10.0) {
            result.append({ pid, QString::fromUtf8(nameBuffer.data()), cpuPercent, memMb });
        }
    }

    return result;
}

void ProcessModel::updateModel(QList<ProcessInfo> &&newList)
{
    // If same size and same PIDs in same order, just update values in place
    bool sameStructure = (newList.size() == m_processes.size());
    if (sameStructure) {
        for (int i = 0; i < newList.size(); ++i) {
            if (newList[i].pid != m_processes[i].pid) {
                sameStructure = false;
                break;
            }
        }
    }

    if (sameStructure) {
        m_processes = std::move(newList);
        if (!m_processes.isEmpty()) {
            emit dataChanged(index(0), index(static_cast<int>(m_processes.size()) - 1));
        }
    } else {
        beginResetModel();
        m_processes = std::move(newList);
        endResetModel();
        emit countChanged();
    }
}

void ProcessModel::sortAndTruncate(QList<ProcessInfo> &list, int maxCount)
{
    std::sort(list.begin(), list.end(),
              [](const ProcessInfo &a, const ProcessInfo &b) {
                  return a.cpuPercent > b.cpuPercent;
              });

    if (list.size() > maxCount) {
        list.resize(maxCount);
    }
}

void ProcessModel::refresh()
{
    qint64 now = m_elapsed.elapsed();
    double elapsedSec = static_cast<double>(now - m_lastRefreshMs) / 1000.0;
    if (elapsedSec < 0.1) {
        elapsedSec = 3.0;
    }

    QList<pid_t> pids = fetchPids();
    if (pids.isEmpty()) {
        return;
    }

    QHash<int, PrevTimes> newPrevTimes;
    QList<ProcessInfo> newList = collectProcesses(pids, elapsedSec, newPrevTimes);
    sortAndTruncate(newList, 20);

    m_prevTimes = std::move(newPrevTimes);
    updateModel(std::move(newList));

    m_lastRefreshMs = now;
}

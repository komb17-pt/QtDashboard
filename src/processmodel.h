#pragma once

#include <QAbstractListModel>
#include <QTimer>
#include <QElapsedTimer>
#include <QHash>
#include <QList>
#include <QtQml/qqml.h>

struct ProcessInfo {
    int pid = 0;
    QString name;
    double cpuPercent = 0.0;
    double memoryMb = 0.0;
};

class ProcessModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(int count READ count NOTIFY countChanged)

public:
    enum Roles {
        PidRole = Qt::UserRole + 1,
        NameRole,
        CpuPercentRole,
        MemoryMbRole
    };

    explicit ProcessModel(QObject *parent = nullptr);

    [[nodiscard]] int rowCount(const QModelIndex &parent = {}) const override;
    [[nodiscard]] QVariant data(const QModelIndex &index, int role) const override;
    [[nodiscard]] QHash<int, QByteArray> roleNames() const override;

    [[nodiscard]] int count() const { return static_cast<int>(m_processes.size()); }

signals:
    void countChanged();

private:
    struct PrevTimes {
        uint64_t userTime = 0;
        uint64_t systemTime = 0;
    };

    void refresh();
    void updateModel(QList<ProcessInfo> &&newList);
    [[nodiscard]] QList<pid_t> fetchPids() const;
    [[nodiscard]] QList<ProcessInfo> collectProcesses(const QList<pid_t> &pids,
                                                      double elapsedSec,
                                                      QHash<int, PrevTimes> &newPrevTimes) const;
    static void sortAndTruncate(QList<ProcessInfo> &list, int maxCount);

    QTimer m_timer;
    QList<ProcessInfo> m_processes;
    QHash<int, PrevTimes> m_prevTimes;
    QElapsedTimer m_elapsed;
    qint64 m_lastRefreshMs = 0;
};

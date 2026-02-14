#pragma once

#include <QObject>
#include <QTimer>
#include <QList>
#include <QVariantList>
#include <QtQml/qqml.h>
#include <mach/mach.h>

class CpuProvider : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(double usage READ usage NOTIFY usageChanged)
    Q_PROPERTY(int coreCount READ coreCount CONSTANT)
    Q_PROPERTY(QVariantList coreUsages READ coreUsages NOTIFY usageChanged)

public:
    explicit CpuProvider(QObject *parent = nullptr);

    [[nodiscard]] double usage() const { return m_usage; }
    [[nodiscard]] int coreCount() const { return m_coreCount; }
    [[nodiscard]] QVariantList coreUsages() const { return m_coreUsages; }

signals:
    void usageChanged();

private:
    struct CoreTicks {
        uint64_t idle = 0;
        uint64_t total = 0;
    };

    void sample();
    [[nodiscard]] QList<CoreTicks> fetchCoreTicks() const;
    [[nodiscard]] double computeCoreUsage(natural_t coreIndex, const CoreTicks &ticks) const;
    void storePrevTicks(natural_t coreIndex, const CoreTicks &ticks);

    QTimer m_timer;
    double m_usage = 0.0;
    int m_coreCount = 0;
    QVariantList m_coreUsages;

    QList<uint64_t> m_prevIdle;
    QList<uint64_t> m_prevTotal;
    bool m_firstSample = true;
};

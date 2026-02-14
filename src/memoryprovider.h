#pragma once

#include <QObject>
#include <QTimer>
#include <QtQml/qqml.h>

class MemoryProvider : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(double usedGb READ usedGb NOTIFY memoryChanged)
    Q_PROPERTY(double totalGb READ totalGb CONSTANT)
    Q_PROPERTY(double usagePercent READ usagePercent NOTIFY memoryChanged)
    Q_PROPERTY(double wiredGb READ wiredGb NOTIFY memoryChanged)
    Q_PROPERTY(double compressedGb READ compressedGb NOTIFY memoryChanged)

public:
    explicit MemoryProvider(QObject *parent = nullptr);

    [[nodiscard]] double usedGb() const { return m_usedGb; }
    [[nodiscard]] double totalGb() const { return m_totalGb; }
    [[nodiscard]] double usagePercent() const { return m_totalGb > 0 ? (m_usedGb / m_totalGb) * 100.0 : 0.0; }
    [[nodiscard]] double wiredGb() const { return m_wiredGb; }
    [[nodiscard]] double compressedGb() const { return m_compressedGb; }

signals:
    void memoryChanged();

private:
    void sample();

    QTimer m_timer;
    double m_totalGb = 0.0;
    double m_usedGb = 0.0;
    double m_wiredGb = 0.0;
    double m_compressedGb = 0.0;
};

#pragma once

#include <QObject>
#include <QTimer>
#include <QElapsedTimer>
#include <QString>
#include <QtQml/qqml.h>

class NetworkProvider : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(double downloadSpeed READ downloadSpeed NOTIFY speedChanged)
    Q_PROPERTY(double uploadSpeed READ uploadSpeed NOTIFY speedChanged)
    Q_PROPERTY(QString downloadFormatted READ downloadFormatted NOTIFY speedChanged)
    Q_PROPERTY(QString uploadFormatted READ uploadFormatted NOTIFY speedChanged)

public:
    explicit NetworkProvider(QObject *parent = nullptr);

    [[nodiscard]] double downloadSpeed() const { return m_downloadSpeed; }
    [[nodiscard]] double uploadSpeed() const { return m_uploadSpeed; }
    [[nodiscard]] QString downloadFormatted() const { return formatSpeed(m_downloadSpeed); }
    [[nodiscard]] QString uploadFormatted() const { return formatSpeed(m_uploadSpeed); }

signals:
    void speedChanged();

private:
    struct ByteCounts {
        uint64_t bytesIn = 0;
        uint64_t bytesOut = 0;
    };

    void sample();
    [[nodiscard]] ByteCounts fetchByteCounts() const;
    void computeSpeeds(const ByteCounts &counts);

    [[nodiscard]] static QString formatSpeed(double bytesPerSec);

    QTimer m_timer;
    QElapsedTimer m_elapsed;

    uint64_t m_prevBytesIn = 0;
    uint64_t m_prevBytesOut = 0;
    double m_downloadSpeed = 0.0;
    double m_uploadSpeed = 0.0;
    bool m_firstSample = true;
};

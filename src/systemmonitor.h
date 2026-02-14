#pragma once

#include <QObject>
#include <QtQml/qqml.h>
#include "cpuprovider.h"
#include "memoryprovider.h"
#include "networkprovider.h"
#include "processmodel.h"

class SystemMonitor : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(CpuProvider* cpu READ cpu CONSTANT)
    Q_PROPERTY(MemoryProvider* memory READ memory CONSTANT)
    Q_PROPERTY(NetworkProvider* network READ network CONSTANT)
    Q_PROPERTY(ProcessModel* processes READ processes CONSTANT)

public:
    explicit SystemMonitor(QObject *parent = nullptr)
        : QObject(parent) {}

    [[nodiscard]] CpuProvider *cpu() { return &m_cpu; }
    [[nodiscard]] MemoryProvider *memory() { return &m_memory; }
    [[nodiscard]] NetworkProvider *network() { return &m_network; }
    [[nodiscard]] ProcessModel *processes() { return &m_processes; }

private:
    CpuProvider m_cpu{this};
    MemoryProvider m_memory{this};
    NetworkProvider m_network{this};
    ProcessModel m_processes{this};
};

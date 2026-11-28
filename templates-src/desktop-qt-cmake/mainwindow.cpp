#include "mainwindow.h"

#include <QPushButton>
#include <QVBoxLayout>

MainWindow::MainWindow(QWidget *parent) : QMainWindow(parent)
{
    setWindowTitle("__TITLE__");

    auto *central = new QWidget(this);
    auto *layout = new QVBoxLayout(central);
    label_ = new QLabel("Count: 0", central);
    auto *button = new QPushButton("Increment", central);
    layout->addWidget(label_);
    layout->addWidget(button);
    setCentralWidget(central);

    connect(button, &QPushButton::clicked, this, [this] {
        ++count_;
        label_->setText(QString("Count: %1").arg(count_));
    });
}

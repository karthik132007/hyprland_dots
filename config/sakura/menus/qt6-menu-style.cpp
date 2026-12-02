// A standard Qt style plugin, scoped to the themed application wrapper.
// Only QMenu gains an alpha surface; other widget behavior stays with Fusion.
#include <QStylePlugin>
#include <QProxyStyle>
#include <QMenu>

class SakuraMenuStyle final : public QProxyStyle {
public:
    SakuraMenuStyle() : QProxyStyle(QStringLiteral("Fusion")) {}
    void polish(QWidget *widget) override {
        QProxyStyle::polish(widget);
        if (qobject_cast<QMenu *>(widget)) {
            widget->setAttribute(Qt::WA_TranslucentBackground, true);
            widget->setAutoFillBackground(false);
        }
    }
};

class SakuraMenuPlugin final : public QStylePlugin {
    Q_OBJECT
    Q_PLUGIN_METADATA(IID "org.qt-project.Qt.QStyleFactoryInterface" FILE "qt6-menu-style.json")
public:
    QStyle *create(const QString &key) override {
        if (key.compare(QStringLiteral("SakuraGlass"), Qt::CaseInsensitive) == 0)
            return new SakuraMenuStyle;
        return nullptr;
    }
};

#include "qt6-menu-style.moc"

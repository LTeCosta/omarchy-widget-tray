import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Model.js" as Model

// A tray drawer for bar widgets alone. The bar draws the widgets of its
// layout's `tray` list into sectionHost; this widget shows them in a drawer
// that slides out of a chevron while the pointer is over it, the way the
// system tray's drawer does, without any app icons. Only one widget on a bar
// hosts the tray section, so the system tray on the same bar must not.
BarWidget {
  id: root
  moduleName: "io.github.ltecosta.widget-tray"

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  // The tray section's place in the drawer; the bar reads these three.
  property Item sectionHost: null
  // The edge the section's widgets grow from: the chevron's, at the widget's
  // fixed edge, so the drawer opens away from it.
  readonly property string sectionEdge: fixedAtStart ? "start" : "end"
  // The part of the section the drawer shows, in this widget ({ x, y, width,
  // height }), or null while it shows none of it, for the bar's outline.
  readonly property var sectionShown: trayContent.item ? trayContent.item.sectionShown : null

  readonly property bool fixedAtStart: fixedEdge === "start"
  readonly property int sectionCount: Model.sectionCount(bar ? bar.layoutConfig : null)
  readonly property real drawerExtent: sectionHost ? (vertical ? sectionHost.implicitHeight : sectionHost.implicitWidth) : 0
  readonly property bool barDragging: !!bar && bar.traySectionDragActive === true
  readonly property bool hasDrawer: sectionCount > 0 || barDragging
  readonly property bool showWhileActive: setting("showWhileActive", true) !== false
  readonly property bool sectionActive: sectionHasActiveWidget(sectionHost)

  property bool hovered: false
  property bool keptOpen: false
  readonly property bool drawerOpen: Model.drawerOpen({
    hovered: hovered,
    keptOpen: keptOpen,
    dragging: barDragging,
    popoutOpen: !!bar && bar.traySectionPopoutOpen === true,
    showWhileActive: showWhileActive,
    sectionActive: sectionActive
  })

  // Open briskly and close slightly faster, as the system tray's drawer does.
  readonly property int expandDuration: 200
  readonly property int collapseDuration: 135
  property real revealProgress: 0
  readonly property real revealExtent: drawerExtent * revealProgress

  visible: hasDrawer
  clip: false
  implicitWidth: !hasDrawer ? 0 : vertical ? barSize : trayContent.implicitWidth
  implicitHeight: !hasDrawer ? 0 : vertical ? trayContent.implicitHeight : barSize

  Component.onCompleted: revealProgress = drawerOpen ? 1 : 0

  onDrawerOpenChanged: {
    revealAnimation.stop()
    var target = drawerOpen ? 1 : 0
    var duration = Style.duration(drawerOpen ? expandDuration : collapseDuration)
    if (duration <= 0) {
      revealProgress = target
      return
    }
    revealAnimation.to = target
    revealAnimation.duration = duration
    revealAnimation.start()
  }

  NumberAnimation {
    id: revealAnimation
    target: root
    property: "revealProgress"
    easing.type: Easing.Bezier
    easing.bezierCurve: Style.easeOut
  }

  // Whether a widget in the section reports itself active, through an
  // `active` property on its root, as a recorder that is recording. The bar
  // parents the section's module slots under sectionHost, and each slot
  // exposes the widget it shows as activeItem. Read inside a binding, the
  // walk re-evaluates when a slot comes or goes or a widget's `active`
  // changes.
  function sectionHasActiveWidget(item) {
    if (!item) return false
    var kids = item.children
    for (var i = 0; i < kids.length; i++) {
      var kid = kids[i]
      if (kid.activeItem !== undefined) {
        var widget = kid.activeItem
        if (widget && widget.visible && widget.active === true) return true
        continue
      }
      if (sectionHasActiveWidget(kid)) return true
    }
    return false
  }

  function shownSection(clipStart, clipLength, start, length) {
    var span = Model.shownSpan(clipStart, clipLength, start, length)
    if (!span) return null
    return vertical
      ? { x: 0, y: span.start, width: barSize, height: span.length }
      : { x: span.start, y: 0, width: span.length, height: barSize }
  }

  function toggleKeptOpen(button) {
    if (button === Qt.LeftButton) keptOpen = !keptOpen
  }

  readonly property string chevronTooltip: keptOpen ? strings.t("tooltip.autoHide") : strings.t("tooltip.keepOpen")

  Loader {
    id: trayContent
    anchors.fill: parent
    active: root.hasDrawer
    sourceComponent: root.vertical ? verticalTray : horizontalTray
  }

  Component {
    id: horizontalTray

    Item {
      id: horizontalRoot

      readonly property var sectionShown: root.shownSection(clipArea.x, clipArea.width, clipArea.x + drawerContent.x + section.x, section.width)

      implicitWidth: chevron.implicitWidth + root.revealExtent
      implicitHeight: root.barSize

      HoverHandler {
        onHoveredChanged: root.hovered = hovered
      }

      BarIconButton {
        id: chevron
        bar: root.bar
        width: implicitWidth
        height: implicitHeight
        x: root.fixedAtStart ? 0 : root.revealExtent
        text: root.fixedAtStart ? "" : ""
        tooltipText: root.chevronTooltip
        onPressed: function(button) { root.toggleKeptOpen(button) }
      }

      // The section slides out from under the chevron as the drawer opens.
      Item {
        id: clipArea
        x: root.fixedAtStart ? chevron.width : 0
        anchors.verticalCenter: parent.verticalCenter
        width: root.revealExtent
        height: root.barSize
        clip: true

        Item {
          id: drawerContent
          x: root.fixedAtStart ? root.revealExtent - root.drawerExtent : 0
          width: root.drawerExtent
          height: root.barSize

          SectionArea {
            id: section
            anchors.verticalCenter: parent.verticalCenter
          }
        }
      }
    }
  }

  Component {
    id: verticalTray

    Item {
      id: verticalRoot

      readonly property var sectionShown: root.shownSection(clipArea.y, clipArea.height, clipArea.y + drawerContent.y + section.y, section.height)

      implicitWidth: root.barSize
      implicitHeight: chevron.implicitHeight + root.revealExtent

      HoverHandler {
        onHoveredChanged: root.hovered = hovered
      }

      BarIconButton {
        id: chevron
        bar: root.bar
        width: implicitWidth
        height: implicitHeight
        y: root.fixedAtStart ? 0 : root.revealExtent
        text: root.fixedAtStart ? "" : ""
        textRotation: 90
        tooltipText: root.chevronTooltip
        onPressed: function(button) { root.toggleKeptOpen(button) }
      }

      Item {
        id: clipArea
        y: root.fixedAtStart ? chevron.height : 0
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.barSize
        height: root.revealExtent
        clip: true

        Item {
          id: drawerContent
          y: root.fixedAtStart ? root.revealExtent - root.drawerExtent : 0
          width: root.barSize
          height: root.drawerExtent

          SectionArea {
            id: section
            anchors.horizontalCenter: parent.horizontalCenter
          }
        }
      }
    }
  }

  // The tray section's place: the bar parents its widgets here. Empty, it
  // takes no room.
  component SectionArea: Item {
    id: sectionArea
    implicitWidth: childrenRect.width
    implicitHeight: childrenRect.height

    Component.onCompleted: root.sectionHost = sectionArea
    // The bar can tear this area down after the widget itself is gone, so
    // unregister only while the widget is still there to unregister from.
    Component.onDestruction: if (root && root.sectionHost === sectionArea) root.sectionHost = null
  }
}

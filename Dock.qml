import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Shapes
import QtQuick.Layouts
import "widgets"
import "widgets/time" as TM
import "widgets/controlPanel" as CC
import "widgets/systemTray" as ST
import "util/compositor" as Compositor

Scope {
    id: root

    component RectRegion: Region {
        property rect g
        x: g.x
        y: g.y
        width: g.width
        height: g.height
    }

    component BarSection: GridLayout {
        required property bool vertical
        property real main: 0   // position along the dock axis, set by contentArea
        property real spacingMul: 1

        readonly property real mainImplicit: vertical ? implicitHeight : implicitWidth
        readonly property real mainSize: vertical ? height : width
        readonly property bool present: mainImplicit > 0   // false when there are no children

        flow: vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
        rowSpacing: Properties.dockPadding * spacingMul
        columnSpacing: Properties.dockPadding * spacingMul

        x: vertical ? Math.round((parent.width - width) / 2) : Math.round(main)
        y: vertical ? Math.round(main) : Math.round((parent.height - height) / 2)
    }

    Variants {
        model: Quickshell.screens
        delegate: Component {
            PanelWindow {
                id: win
                required property var modelData

                readonly property var cfg: Properties.config
                readonly property string side: ["top", "bottom", "left", "right"].includes(cfg.dock.side)
                    ? cfg.dock.side : "bottom"
                readonly property bool vertical: cfg.dock.vertical

                readonly property bool floating: cfg.dock.floatDistance != 0
                readonly property bool inverted: cfg.borderRadius < 0
                readonly property bool tab: inverted && (floating || !cfg.dock.expandToEdge) // browser-tab flares
                readonly property bool corner: inverted && !(floating || !cfg.dock.expandToEdge) // fillets above the bar ends
                readonly property real barHeight: cfg.dock.height
                readonly property real bw: cfg.borderWidth
                readonly property real r: tab
                    ? Math.min(cfg.absBorderRadius, barHeight / 2)
                    : cfg.absBorderRadius

                readonly property real topRadius: floating ? (inverted ? r : cfg.borderRadius) : 0
                readonly property real bottomRadius: floating && !inverted ? cfg.borderRadius : 0
                readonly property real thickness: barHeight + (corner ? r : 0)
                readonly property real span: vertical ? height : width   // along the dock
                readonly property real depth: vertical ? width : height  // across the dock

                readonly property real edgeGap: inverted ? 0 : cfg.dock.floatDistance
                readonly property real endGap: cfg.dock.floatDistance

                readonly property real tabInset: tab ? r : 0
                readonly property real fr: inverted ? r : 0
                readonly property real fy: tab ? depth - fr : 0
                readonly property real fcxL: tab ? 0 : fr
                readonly property real fcxR: tab ? span : span - fr

                function mapRect(x, y, w, h) {
                    let a;
                    switch (side) {
                    case "top":   a = [x, depth - y - h, w, h]; break;
                    case "left":  a = [depth - y - h, x, h, w]; break;
                    case "right": a = [y, span - x - w, h, w]; break;
                    default:      a = [x, y, w, h];
                    }
                    return Qt.rect(Math.round(a[0]), Math.round(a[1]), Math.round(a[2]), Math.round(a[3]));
                }

                readonly property real naturalSpan: contentArea.wanted + tabInset * 2

                screen: modelData
                implicitWidth: vertical ? thickness : (cfg.dock.expandToEdge ? 0 : naturalSpan)
                implicitHeight: vertical ? (cfg.dock.expandToEdge ? 0 : naturalSpan) : thickness
                exclusiveZone: barHeight
                anchors {
                    top: side === "top" || (vertical && cfg.dock.expandToEdge)
                    bottom: side === "bottom" || (vertical && cfg.dock.expandToEdge)
                    left: side === "left" || (!vertical && cfg.dock.expandToEdge)
                    right: side === "right" || (!vertical && cfg.dock.expandToEdge)
                }
                margins {
                    top: vertical ? endGap : (side === "top" ? edgeGap : 0)
                    bottom: vertical ? endGap : (side === "bottom" ? edgeGap : 0)
                    left: vertical ? (side === "left" ? edgeGap : 0) : endGap
                    right: vertical ? (side === "right" ? edgeGap : 0) : endGap
                }
                color: '#00000000'

                Item {
                    id: bar
                    z: 1
                    readonly property rect g: win.mapRect(
                        win.tabInset, win.depth - win.barHeight,
                        win.span - win.tabInset * 2, win.barHeight)
                    x: g.x
                    y: g.y
                    width: g.width
                    height: g.height

                    Item {
                        id: contentArea
                        anchors.fill: parent

                        readonly property real pad: Properties.dockPadding / 2
                        readonly property bool expand: win.cfg.dock.expandToEdge
                        readonly property real mainLength: win.vertical ? height : width

                        // Natural length: an edge pad, then (section + pad) for each non-empty section.
                        // Empty sections add nothing, so a center-only bar is just center + 2 * pad.
                        readonly property real wanted: {
                            let total = pad;
                            for (const s of [startSection, centerSection, endSection])
                                if (s.present) total += s.mainImplicit + pad;
                            return total;
                        }

                        // Non-expanded: the three groups sit in sequence, centered in the available length
                        // (naturalSpan adds absBorderRadius on top of `wanted`, so there is a little slack)
                        readonly property real seq: (mainLength - wanted) / 2 + pad
                        readonly property real afterStart: seq + (startSection.present ? startSection.mainSize + pad : 0)
                        readonly property real afterCenter: afterStart + (centerSection.present ? centerSection.mainSize + pad : 0)

                        BarSection {
                            id: startSection
                            vertical: win.vertical
                            main: contentArea.expand ? contentArea.pad : contentArea.seq
                        }

                        BarSection {
                            id: centerSection
                            vertical: win.vertical
                            main: contentArea.expand
                                ? (contentArea.mainLength - centerSection.mainSize) / 2
                                : contentArea.afterStart
                            // Launcher { }
                            Repeater {
                                model: ["helium"]

                                Application {
                                    required property var modelData
                                    iconName: modelData// + " — " + modelData.title
                                    onClicked: {
                                        Compositor.General.launchApp(modelData)
                                    }
                                }
                            }
                            Repeater {
                                model: Compositor.General.windows

                                Application {
                                    required property var modelData
                                    iconName: modelData.app_id// + " — " + modelData.title
                                    active: 1
                                    onClicked: {
                                        Compositor.General.focusWindowRequested(modelData.id)
                                    }
                                    onRightClicked: {
                                        Compositor.General.launchApp(modelData.app_id)
                                    }
                                    onMiddleClicked: {
                                        Compositor.General.closeApp(modelData.id)
                                    }
                                }
                            }
                            Item { }
                        }

                        BarSection {
                            id: endSection
                            vertical: win.vertical
                            main: contentArea.expand
                                ? contentArea.mainLength - endSection.mainSize - contentArea.pad
                                : contentArea.afterCenter
                            spacingMul: 0.5
                            ST.SysTray { }
                            CC.Options { }
                            TM.Clock { }
                        }
                    }
                }

                mask: Region { item: bar }

                BackgroundEffect.blurRegion: Region {
                    item: bar
                    radius: win.tab ? win.r : (win.floating ? win.cfg.borderRadius : 0)
                    RectRegion {
                        g: win.mapRect(win.tabInset, win.depth - win.r,
                                       win.span - win.tabInset * 2, win.tab ? win.r : 0)
                    }
                    RectRegion { g: win.mapRect(0, win.fy, win.fr, win.fr) }
                    RectRegion {
                        intersection: Intersection.Subtract
                        shape: RegionShape.Ellipse
                        g: win.mapRect(win.fcxL - win.fr, win.fy - win.fr, win.fr * 2, win.fr * 2)
                    }
                    RectRegion { g: win.mapRect(win.span - win.fr, win.fy, win.fr, win.fr) }
                    RectRegion {
                        intersection: Intersection.Subtract
                        shape: RegionShape.Ellipse
                        g: win.mapRect(win.fcxR - win.fr, win.fy - win.fr, win.fr * 2, win.fr * 2)
                    }
                }

                Item {
                    id: frame
                    anchors.centerIn: parent
                    width: win.vertical ? win.height : win.width
                    height: win.vertical ? win.width : win.height
                    rotation: win.side === "left" ? 90 : win.side === "right" ? -90 : 0
                    transform: Scale {
                        yScale: win.side === "top" ? -1 : 1
                        origin.y: frame.height / 2
                    }

                    // Curve down
                    Shape {
                        id: tabShape
                        visible: win.tab
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer

                        ShapePath {
                            fillColor: win.cfg.backgroundColor
                            strokeColor: win.cfg.borderColor
                            strokeWidth: win.bw
                            startX: 0; startY: tabShape.height

                            PathArc {
                                x: win.r; y: tabShape.height - win.r
                                radiusX: win.r; radiusY: win.r
                                direction: PathArc.Counterclockwise
                            }
                            PathLine { x: win.r; y: win.r }
                            PathArc {
                                x: win.r * 2; y: 0
                                radiusX: win.r; radiusY: win.r
                                direction: PathArc.Clockwise
                            }
                            PathLine { x: tabShape.width - win.r * 2; y: 0 }
                            PathArc {
                                x: tabShape.width - win.r; y: win.r
                                radiusX: win.r; radiusY: win.r
                                direction: PathArc.Clockwise
                            }
                            PathLine { x: tabShape.width - win.r; y: tabShape.height - win.r }
                            PathArc {
                                x: tabShape.width; y: tabShape.height
                                radiusX: win.r; radiusY: win.r
                                direction: PathArc.Counterclockwise
                            }
                        }
                    }

                    // Curve up
                    Shape {
                        id: cornerShape
                        visible: win.corner
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer

                        ShapePath {
                            fillColor: win.cfg.backgroundColor
                            strokeColor: "transparent"
                            startX: 0; startY: 0

                            PathArc {
                                x: win.r; y: win.r
                                radiusX: win.r; radiusY: win.r
                                direction: PathArc.Counterclockwise
                            }
                            PathLine { x: cornerShape.width - win.r; y: win.r }
                            PathArc {
                                x: cornerShape.width; y: 0
                                radiusX: win.r; radiusY: win.r
                                direction: PathArc.Counterclockwise
                            }
                            PathLine { x: cornerShape.width; y: cornerShape.height }
                            PathLine { x: 0; y: cornerShape.height }
                        }

                        ShapePath {
                            fillColor: "transparent"
                            strokeColor: win.cfg.borderColor
                            strokeWidth: win.bw
                            startX: 0; startY: 0

                            PathArc {
                                x: win.r; y: win.r
                                radiusX: win.r; radiusY: win.r
                                direction: PathArc.Counterclockwise
                            }
                            PathLine { x: cornerShape.width - win.r; y: win.r }
                            PathArc {
                                x: cornerShape.width; y: 0
                                radiusX: win.r; radiusY: win.r
                                direction: PathArc.Counterclockwise
                            }
                        }
                    }

                    Item {
                        id: content
                        anchors {
                            left: parent.left
                            right: parent.right
                            bottom: parent.bottom
                            leftMargin: win.tab ? win.r : 0   // leave room for the flares
                            rightMargin: win.tab ? win.r : 0
                        }
                        height: win.barHeight

                        // Normal curve
                        Rectangle {
                            visible: !win.inverted
                            anchors.fill: parent
                            color: win.cfg.backgroundColor
                            border {
                                color: win.cfg.borderColor
                                width: win.floating ? win.bw : 0
                            }
                            radius: win.floating ? win.cfg.borderRadius : 0
                        }
                        Rectangle {
                            visible: !win.inverted && !win.floating
                            anchors {
                                left: parent.left
                                right: parent.right
                                top: parent.top
                            }
                            height: win.bw
                            color: win.cfg.borderColor
                        }
                    }
                }
            }
        }
    }
}
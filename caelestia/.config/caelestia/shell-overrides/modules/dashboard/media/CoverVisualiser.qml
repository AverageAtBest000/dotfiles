pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import M3Shapes
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.components.widgets
import qs.services

// Dotfiles override of caelestia's dashboard media visualiser ("Horizon").
// Matches the wallpaper: the cover hangs like a moon above a horizon line,
// bars rise behind it and reflect faintly in the "water" below. Bars blend
// from primary to tertiary, the same gradient as the Hyprland window borders.
// Low frequencies sit in the middle, highs fan out to the edges.
Item {
    id: root

    readonly property int count: Math.max(2, GlobalConfig.services.visualiserBars)
    readonly property real spacing: Tokens.spacing.medium
    readonly property real coverSize: Math.min(Tokens.sizes.dashboard.mediaCoverArtSize, height * 0.5, width * 0.75)
    readonly property real horizonY: Math.round(height * 0.72)
    // Tallest a bar may rise above the horizon; Infinity = up to the top edge.
    property real barCap: Infinity
    readonly property real maxRise: Math.min(horizonY - spacing, barCap)
    readonly property real maxReflect: (height - horizonY - spacing) * 0.9
    readonly property real slot: width / count
    readonly property real barWidth: Math.max(2, slot * 0.55)

    readonly property color skyColour: Colours.palette.m3tertiary
    readonly property color glowColour: Colours.palette.m3primary

    function level(index: int): real {
        const half = (count - 1) / 2;
        const band = Math.min(count - 1, Math.round(Math.abs(index - half) * 2));
        const value = Audio.cava.values[band] ?? 0;
        return Math.max(0, Math.min(1, value));
    }

    ServiceRef {
        service: Audio.cava
    }

    Repeater {
        model: root.count

        Item {
            id: bar

            required property int index
            readonly property real value: root.level(index)

            x: index * root.slot + (root.slot - root.barWidth) / 2
            width: root.barWidth
            height: root.height

            // Above the horizon
            Rectangle {
                width: parent.width
                height: Math.max(width, bar.value * root.maxRise)
                y: root.horizonY - height - 1
                radius: width / 2

                gradient: Gradient {
                    GradientStop {
                        position: 0
                        color: root.skyColour
                    }
                    GradientStop {
                        position: 1
                        color: root.glowColour
                    }
                }
            }

            // Reflection below the horizon
            Rectangle {
                width: parent.width
                height: Math.max(width, bar.value * root.maxReflect)
                y: root.horizonY + 2
                radius: width / 2
                opacity: 0.35

                gradient: Gradient {
                    GradientStop {
                        position: 0
                        color: root.glowColour
                    }
                    GradientStop {
                        position: 1
                        color: Qt.alpha(root.glowColour, 0)
                    }
                }
            }
        }
    }

    // Horizon line, fading out at both ends
    Rectangle {
        y: root.horizonY
        width: root.width
        height: 1

        gradient: Gradient {
            orientation: Gradient.Horizontal

            GradientStop {
                position: 0
                color: Qt.alpha(root.glowColour, 0)
            }
            GradientStop {
                position: 0.5
                color: Qt.alpha(root.glowColour, 0.7)
            }
            GradientStop {
                position: 1
                color: Qt.alpha(root.glowColour, 0)
            }
        }
    }

    CoverArt {
        id: cover

        x: (root.width - width) / 2
        y: root.horizonY - height - root.spacing * 1.5
        width: root.coverSize
        height: root.coverSize
        shape.shape: MaterialShape.Circle
    }
}

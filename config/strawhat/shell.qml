import Quickshell
import "theme-switcher" as ThemeSwitch
import "wallpaper" as Wallpaper

ShellRoot {
    ThemeSwitch.ThemeSwitcher {
        id: themeSwitcher
    }

    Wallpaper.WallpaperManager {
        theme: themeSwitcher.theme
    }

    Variants {
        model: Config.layoutMode === "horizontal" ? Quickshell.screens : []
        Bar {}
    }

    Variants {
        model: Config.layoutMode === "vertical" ? Quickshell.screens : []
        VerticalBar {}
    }
}

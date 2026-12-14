# /// script
# requires-python = ">=3.8"
# dependencies = [
#   # Type stubs for development. Kodi provides the real `xbmc*` modules.
#   "kodistubs==21.*",
# ]
# ///

"""`chezmoi` bootstrap service for Kodi 21 (Omega)."""

from __future__ import annotations

import json
import os
import sqlite3
from contextlib import closing
from io import BytesIO
from pathlib import Path
from time import monotonic
from typing import TYPE_CHECKING, Any, Literal
from urllib.request import urlopen
from zipfile import ZipFile

from xbmc import (
    LOGDEBUG,
    LOGERROR,
    LOGINFO,
    LOGWARNING,
    Monitor,
    executebuiltin,
    executeJSONRPC,
    getSkinDir,
    log,
)
from xbmcaddon import Addon
from xbmcvfs import translatePath

if TYPE_CHECKING:
    KodiSettingsValue = list[str] | str | int | bool


ADDON = Addon()
ADDON_ID = ADDON.getAddonInfo("id")
ELEMENTUM_REPO_ID = "repository.elementumorg"
MONITOR = Monitor()


def main() -> None:
    """Configure Kodi, install the missing addons and configure them."""
    kodi_log("Starting bootstrap ...")

    settings = get_settings()

    kodi_log("Configuring Kodi ...")

    for key, setting in settings["kodi"].items():
        kodi_log(f"{setting['description']}: {setting['value']}")
        kodi_set(key, setting["value"])

    configure_video_library()

    if not install_missing_addons():
        kodi_log("Aborting bootstrap because of missing addons.")
        return

    for addon_id, addon_settings in settings["addons"].items():
        configure_addon(addon_id, addon_settings)

    kodi_log("Finished bootstrap.")


def configure_addon(addon_id: str, settings: dict[str, dict[str, str]]) -> None:
    """Change the settings of an installed addon."""
    addon = Addon(addon_id)
    is_skin = addon.getAddonInfo("type") == "xbmc.gui.skin"

    if is_skin and addon_id != getSkinDir():
        kodi_log(f"{addon_id}: Skipped, not the active skin.", LOGWARNING)
        return

    if (
        # Set before `download_storage`.
        addon_id == "plugin.video.elementum"
        # Empty by default, `/` after a reset in Elementum's settings.
        and addon.getSetting("download_path") in {"", "/"}
    ):
        download_path = Path.home() / "Videos/Kodi"
        kodi_log(f"{addon_id}: Download path: {download_path}")

        try:
            download_path.mkdir(parents=True, exist_ok=True)
        except OSError as error:
            kodi_log(f"{addon_id}: Cannot create download path: {error}", LOGERROR)

        addon.setSetting("download_path", f"{download_path}{os.sep}")

    for key, setting in settings.items():
        value = setting["value"]
        kodi_log(f"{addon_id}: {setting['description']}: {value}")

        if not is_skin:
            addon.setSetting(key, value)
            continue

        value_type = "Bool" if value in {"true", "false"} else "String"

        executebuiltin(f"Skin.Set{value_type}({key},{value})")


def configure_video_library() -> None:
    """Add Elementum's Movies and TV Shows to the video library."""
    kodi_log("Configuring video library ...")

    my_videos_db = max(
        Path(translatePath("special://database")).glob("MyVideos*.db"),
        key=lambda path: int(path.stem.replace("MyVideos", "")),
        default=None,
    )

    if my_videos_db is None:
        kodi_log("No MyVideos*.db file found.", LOGWARNING)
        return

    kodi_log(f"Detected video database: '{my_videos_db}'.")

    INT_MAX = 2**31 - 1
    """Makes Kodi scan subfolders at any depth when set as a path's `scanRecursive`."""

    sources = (
        {
            "strPath": "special://temp/elementum_library/Movies/",
            "strContent": "movies",
            "strScraper": "metadata.themoviedb.org.python",
            "scanRecursive": INT_MAX,
        },
        {
            "strPath": "special://temp/elementum_library/Shows/",
            "strContent": "tvshows",
            "strScraper": "metadata.tvshows.themoviedb.org.python",
            "scanRecursive": 0,  # Kodi ignores it for TV shows.
        },
    )

    with closing(sqlite3.connect(my_videos_db)) as connection:
        for source in sources:
            kodi_log(f"Configuring '{source['strPath']}' ...")
            connection.execute(
                """--sql
                INSERT INTO path (strPath, strContent, strScraper, scanRecursive)
                SELECT :strPath, :strContent, :strScraper, :scanRecursive
                WHERE NOT EXISTS (SELECT 1 FROM path WHERE strPath == :strPath);""",
                source,
            )

        connection.commit()

    kodi_log("Video library configured.")


def get_settings() -> dict[str, dict[str, Any]]:
    """Return the settings rendered by `chezmoi`."""
    settings_file = Path(ADDON.getAddonInfo("path")) / "settings.json"
    return json.loads(settings_file.read_text(encoding="utf-8"))


def install_elementum_repo() -> bool:
    """Download the latest Elementum repository and wait until Kodi finds it."""
    repo = f"ElementumOrg/{ELEMENTUM_REPO_ID}"
    version_url = f"https://data.jsdelivr.com/v1/packages/gh/{repo}/resolved"

    try:
        with urlopen(version_url, timeout=10) as response:
            version = json.loads(response.read())["version"]

        zip_url = (
            f"https://github.com/{repo}/releases/download/"
            f"v{version}/{ELEMENTUM_REPO_ID}-{version}.zip"
        )

        with urlopen(zip_url, timeout=10) as response:
            zip_data = BytesIO(response.read())

        with ZipFile(zip_data) as zip_file:
            zip_file.extractall(translatePath("special://home/addons"))

    except OSError as error:
        kodi_log(f"Cannot download the Elementum repository: {error}", LOGERROR)
        return False

    executebuiltin("UpdateLocalAddons")
    return kodi_wait_for_addons({ELEMENTUM_REPO_ID}, timeout=10)


def install_missing_addons() -> bool:
    """Install the missing addon dependencies."""
    kodi_log("Installing missing addons ...")

    missing_addons = kodi_get_addon_dependencies() - kodi_get_addons()

    if not missing_addons:
        kodi_log("All addon dependencies are already installed.")
        return True

    if ELEMENTUM_REPO_ID in missing_addons:
        kodi_log("Downloading the Elementum repository ...")

        if not install_elementum_repo():
            return False

        missing_addons.remove(ELEMENTUM_REPO_ID)

    kodi_log("Enabling the Elementum repository.")
    kodi_rpc(
        method="Addons.SetAddonEnabled",
        params={"addonid": ELEMENTUM_REPO_ID, "enabled": True},
    )

    if not kodi_update_addon_repos(missing_addons):
        return False

    for addon in sorted(missing_addons):
        kodi_log(f"Installing '{addon}' ...")

        if not kodi_install_addon(addon):
            return False

    return True


def kodi_get_addon_dependencies(addon_id: str = ADDON_ID) -> set[str]:
    """Return the IDs of the addons that `addon_id` depends on."""
    response = kodi_rpc(
        method="Addons.GetAddonDetails",
        params={"addonid": addon_id, "properties": ["dependencies"]},
    )
    response_dict = json.loads(response)

    return {
        dependency["addonid"]
        for dependency in response_dict["result"]["addon"]["dependencies"]
        # `xbmc.*` addons are built into Kodi, so they are never missing.
        if not dependency["addonid"].startswith("xbmc.")
    }


def kodi_get_addons(installed: bool | Literal["all"] = True) -> set[str]:
    """Return the IDs of the installed addons."""
    response = kodi_rpc("Addons.GetAddons", {"installed": installed})
    kodi_log(f"Addons.GetAddons(installed={installed})='{response}'", LOGDEBUG)

    response_dict = json.loads(response)
    # `addons` is missing if there are no addons.
    response_addons = response_dict["result"].get("addons", [])

    return {addon["addonid"] for addon in response_addons}


def kodi_install_addon(addon_id: str) -> bool:
    """Install an addon and wait until it is installed."""
    executebuiltin(f"InstallAddon({addon_id})")

    while addon_id not in kodi_get_addons():
        if MONITOR.waitForAbort(1):
            return False

    return True


def kodi_log(message: str, level: int = LOGINFO) -> None:
    """Write a message to Kodi's log."""
    log(f"[{ADDON_ID}] {message}", level)


def kodi_rpc(method: str, params: dict[str, KodiSettingsValue]) -> str:
    """Call a Kodi JSON-RPC method and return its raw response."""
    payload = json.dumps(
        {
            "jsonrpc": "2.0",
            "id": 1,
            "method": method,
            "params": params,
        }
    )

    return executeJSONRPC(payload)


def kodi_set(key: str, value: KodiSettingsValue) -> None:
    """Change a Kodi setting and log any failure."""
    call = f"Settings.SetSettingValue({key}={value})"
    response = kodi_rpc("Settings.SetSettingValue", {"setting": key, "value": value})

    kodi_log(f"{call}='{response}'", LOGDEBUG)

    response_dict = json.loads(response)

    if not isinstance(response_dict, dict):
        kodi_log(f"{call}: unexpected RPC response", LOGERROR)
        return

    error = response_dict.get("error")

    if error is not None:
        kodi_log(f"{call}: {error}", LOGERROR)
        return

    result = response_dict.get("result")

    if result is True:
        return

    if result is False:
        kodi_log(f"{call}: failed", LOGWARNING)
        return

    kodi_log(f"{call}: unexpected RPC response", LOGERROR)


def kodi_update_addon_repos(expected_addons: set[str], timeout: int = 60) -> bool:
    """Update the addon repositories and wait until they offer `expected_addons`."""
    deadline = monotonic() + timeout

    # Retry in case a repository does not respond.
    while monotonic() < deadline:
        executebuiltin("UpdateAddonRepos")

        if kodi_wait_for_addons(expected_addons, installed="all", timeout=10):
            return True

        if MONITOR.abortRequested():
            return False

    kodi_log("Some addons are not available in the repositories.", LOGERROR)
    return False


def kodi_wait_for_addons(
    expected_addons: set[str],
    timeout: int,
    installed: bool | Literal["all"] = True,
) -> bool:
    """Wait until `kodi_get_addons(installed)` contains `expected_addons`."""
    deadline = monotonic() + timeout

    while monotonic() < deadline:
        if expected_addons <= kodi_get_addons(installed):
            return True

        if MONITOR.waitForAbort(1):
            return False

    return False


if __name__ == "__main__":
    main()

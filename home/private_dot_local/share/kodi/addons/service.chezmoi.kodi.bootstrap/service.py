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
from socket import gethostname
from time import monotonic
from typing import TYPE_CHECKING, Literal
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

    chezmoi_data = get_chezmoi_data()
    is_personal = chezmoi_data.get("isPersonal")
    distro = chezmoi_data.get("distro", "unknown")

    if is_personal is True:
        kodi_log("Changing locale.")
        kodi_set_setting("locale.country", "Central Europe")

        kodi_log("Setting subtitles languages.")
        kodi_set_setting("subtitles.languages", ["Bulgarian", "English"])

    kodi_log("Allowing installing addons from unknown sources.")
    kodi_set_setting("addons.unknownsources", True)

    kodi_log("Allow file deletion in file lists.")
    kodi_set_setting("filelists.allowfiledeletion", True)

    kodi_log("Setting device name.")
    kodi_set_setting("services.devicename", f"{distro}-{gethostname()}")

    kodi_log("Disabling browsing of SMB network folders.")
    kodi_set_setting("services.wsdiscovery", False)

    kodi_log("Setting subtitles font size.")
    kodi_set_setting("subtitles.fontsize", 32)

    kodi_log("Hiding plot and episode's thumbnail for unwatched items.")
    kodi_set_setting("videolibrary.showunwatchedplots", [])

    kodi_log("Autoselecting the first unwatched item for TV shows.")
    kodi_set_setting("videolibrary.tvshowsselectfirstunwatcheditem", 2)

    kodi_log("Enabling video library update on startup.")
    kodi_set_setting("videolibrary.updateonstartup", True)

    configure_video_library()

    if not install_missing_addons():
        kodi_log("Aborting bootstrap because of missing addons.")
        return

    configure_addon_elementum()
    configure_addon_unpause_jumpback()

    kodi_log("Finished bootstrap.")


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

    kodi_configure_db_myvideos(
        db=my_videos_db,
        path="special://temp/elementum_library/Movies/",
        content="movies",
        scraper="metadata.themoviedb.org.python",
    )

    kodi_configure_db_myvideos(
        db=my_videos_db,
        path="special://temp/elementum_library/Shows/",
        content="tvshows",
        scraper="metadata.tvshows.themoviedb.org.python",
    )

    kodi_log("Video library configured.")


def configure_addon_elementum() -> None:
    """Configure the Elementum addon."""
    kodi_log("Configuring Elementum ...")
    elementum = Addon("plugin.video.elementum")

    kodi_log("Configuring download strategy to `All Files`.")
    elementum.setSetting("download_file_strategy", "2")

    # Empty by default, `/` after a reset in Elementum's settings.
    if elementum.getSetting("download_path") in {"", "/"}:
        elementum_download_path = Path.home() / "Videos/Kodi"
        kodi_log(f"Creating download path: '{elementum_download_path}'.")

        try:
            elementum_download_path.mkdir(parents=True, exist_ok=True)
        except OSError as error:
            kodi_log(f"Cannot create download path: {error}", LOGERROR)

        kodi_log("Setting download path.")
        elementum.setSetting("download_path", f"{elementum_download_path}{os.sep}")

    kodi_log("Setting storage type to files.")
    elementum.setSetting("download_storage", "0")

    kodi_log("Disabling Elementum's overlay.")
    elementum.setSetting("enable_overlay_status", "false")

    kodi_log("Disabling Elementum greeting notification.")
    elementum.setSetting("greeting_enabled", "false")

    kodi_log("Keeping downloaded files after playback.")
    # 0 - Keep; 1 - Ask; 2 - Delete.
    elementum.setSetting("keep_downloading", "0")
    elementum.setSetting("keep_files_playing", "0")
    elementum.setSetting("keep_files_finished", "0")

    kodi_log("Enabling seeding forever.")
    elementum.setSetting("seed_forever", "true")

    kodi_log("Disabling Elementum's own Burst check.")
    elementum.setSetting("skip_burst_search", "true")

    kodi_log("Do not remove items from Trakt.")
    elementum.setSetting("trakt_sync_removed_movies", "false")
    elementum.setSetting("trakt_sync_removed_shows", "false")

    kodi_log("Elementum configured.")


def configure_addon_unpause_jumpback() -> None:
    """Configure the Unpause Jumpback addon."""
    kodi_log("Configuring Unpause Jumpback ...")
    unpause_jumpback = Addon("script.xbmc.unpausejumpback")

    kodi_log("Setting jump back seconds.")
    unpause_jumpback.setSetting("jumpbacksecs", "2")

    kodi_log("Setting minimum pause duration for jump back.")
    unpause_jumpback.setSetting("waitforjumpback", "0")

    kodi_log("Unpause Jumpback configured.")


def get_chezmoi_data() -> dict[str, object]:
    """Return the `chezmoi` data rendered into `data.json`, or `{}` if unavailable."""
    data_file = Path(ADDON.getAddonInfo("path")) / "data.json"

    try:
        data = json.loads(data_file.read_text(encoding="utf-8"))
    except (OSError, ValueError) as error:
        kodi_log(f"Cannot read `chezmoi` data from '{data_file}': {error}", LOGERROR)
        return {}

    if not isinstance(data, dict):
        kodi_log(f"'{data_file}' does not contain a JSON object.", LOGERROR)
        return {}

    return data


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


def kodi_configure_db_myvideos(
    db: Path,
    path: str,
    content: Literal["movies", "tvshows"],
    scraper: str,
) -> None:
    """Ensure `path` is in the video library."""
    parameters = {
        "strPath": path,
        "strContent": content,
        "strScraper": scraper,
        "scanRecursive": 2**31 - 1,  # Kodi sets this value by default.
    }

    kodi_log(f"Configuring '{path}' ...")

    with closing(sqlite3.connect(db)) as my_videos_db:
        my_videos_db.execute(
            """--SQL
            INSERT INTO path (strPath, strContent, strScraper, scanRecursive)
            SELECT :strPath, :strContent, :strScraper, :scanRecursive
            WHERE NOT EXISTS (SELECT 1 FROM path WHERE strPath == :strPath);""",
            parameters,
        )
        my_videos_db.commit()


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


def kodi_set_setting(key: str, value: KodiSettingsValue) -> None:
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

"""Helper functions."""

import shlex
import subprocess
import sys
import tomllib
import traceback
from os import environ as env
from os import pathsep
from pathlib import Path
from subprocess import DEVNULL, CompletedProcess, Popen
from subprocess import PIPE as PIPE  # Re-exported.
from typing import TYPE_CHECKING, Literal, TypedDict

if TYPE_CHECKING:
    from types import TracebackType


CSI = "\N{ESCAPE}["
"""Control Sequence Introducer, the prefix of ANSI escape codes."""
STYLES = {
    "B": ("1", "22"),
    "DIM": ("2", "22"),
    "I": ("3", "23"),
    "STRIKE": ("9", "29"),
    "FAIL": ("91", "39"),  # Bright red.
    "GOOD": ("92", "39"),  # Bright green.
    "WARN": ("93", "39"),  # Bright yellow.
    "INFO": ("94", "39"),  # Bright blue.
}
"""Select Graphic Rendition (SGR) parameters to turn on and off `fmt` markup tags."""


def escape(text: object) -> str:
    """Escape `text`, so `fmt` prints it as is instead of styling its markup."""
    return str(text).replace("[", "\N{SUBSTITUTE}")


def fmt(message: str, end: str = "\n") -> None:
    """Print `message`, styling `[style]text[/style]` markup with ANSI codes."""
    reset = f"{CSI}0m"
    """Reset all styles."""

    for style, (on, off) in STYLES.items():
        message = message.replace(f"[{style}]", f"{CSI}{on}m")
        message = message.replace(f"[/{style}]", f"{CSI}{off}m")

    # Restore escaped brackets from the `escape` function.
    message = message.replace("\N{SUBSTITUTE}", "[")

    print(message, reset, sep="", end=end, flush=True)


def link(url: str | Path, text: object = None) -> str:
    """Make `text` a hyperlink to `url`, in terminals that support it.

    `text` defaults to `url`. A `Path` is resolved and turned into a `file://` URL.
    """
    osc8 = "\N{ESCAPE}]8;;"
    """Operating System Command 8, the prefix of hyperlinks."""
    st = "\N{ESCAPE}\\"
    """String Terminator, the suffix of OSC codes."""

    if text is None:
        text = url

    if isinstance(url, Path):
        url = url.resolve().as_uri()

    return f"{osc8}{url}{st}{text}{osc8}{st}"


def log_uncaught_exception(
    exc_type: type[BaseException],
    exc_value: BaseException,
    exc_traceback: TracebackType | None,
) -> None:
    """Print uncaught exceptions; the full traceback only with `chezmoi --verbose`."""
    if issubclass(exc_type, KeyboardInterrupt):
        fmt("[FAIL]Received uncaught [B]SIGINT[/B], exiting ...")
        return

    if env.get("CHEZMOI_VERBOSE") == "1":
        sys.__excepthook__(exc_type, exc_value, exc_traceback)
        return

    exception = "".join(traceback.format_exception_only(exc_value)).rstrip()
    fmt(f"[FAIL]Uncaught {escape(exception)}")
    fmt("[INFO]Run [I]chezmoi[/I] with [I]--verbose[/I] to see the traceback.")


sys.excepthook = log_uncaught_exception


def path_add(*paths: Path, mode: Literal["append", "prepend"] = "prepend") -> None:
    """Add `paths` to `PATH`, skipping the ones already in it."""
    old_paths = env["PATH"].strip(pathsep).split(pathsep)
    new_paths = (str(path) for path in paths if str(path) not in old_paths)

    if mode == "prepend":
        all_paths: tuple[str, ...] = (*new_paths, *old_paths)
    else:
        all_paths: tuple[str, ...] = (*old_paths, *new_paths)

    env["PATH"] = pathsep.join(all_paths)


def restart_explorer() -> None:
    """Restart `explorer.exe`."""
    fmt("[INFO]Restarting [I]explorer.exe[/I] ...", end=" ")
    run("TASKKILL /F /IM explorer.exe", out=DEVNULL)
    Popen("explorer.exe")
    fmt("[GOOD]OK")


def run(
    *cmd: str | Path | None,
    check: bool = True,
    input: str | None = None,
    out: int | None = None,
    err: int | None = None,
) -> CompletedProcess[str]:
    args: list[str | Path] = []

    for part in filter(None, cmd):
        if isinstance(part, Path):
            args.append(part)
        else:
            args.extend(shlex.split(part))

    return subprocess.run(
        args=args,
        check=check,
        input=input,
        stdout=out,
        stderr=err,
        text=True,
    )


def sudo_cache() -> None:
    if SUDO == "":
        return

    if SUDO == "false":
        raise PermissionError

    if not run("sudo -n true", check=False, err=DEVNULL).returncode:
        return

    fmt("[INFO]Caching sudo credentials ...")
    run("sudo -v")
    fmt("[GOOD]Sudo credentials cached.")


class ChezmoiData(TypedDict):
    """The `[data]` section of the `chezmoi` config."""

    os: Literal["linux", "windows"]
    distro: str
    isAtomic: bool
    isPersonal: bool
    isWork: bool
    email: str
    name: str
    sudo: Literal["", "false", "sudo"]
    isKvmGuest: bool
    isOracleGuest: bool
    manageGui: bool
    manageGnome: bool


HOME = Path.home()

chezmoi_config = tomllib.loads(Path(env["CHEZMOI_CONFIG_FILE"]).read_text("utf-8"))

CHEZMOI_DATA: ChezmoiData = chezmoi_config["data"]
SUDO = CHEZMOI_DATA["sudo"]

"""fernschreiber's settings: every knob in one place."""

import tomllib
from pathlib import Path

TITLE = "RABENSCHNACK"
KEY_HINTS = "[Tab] focus  [^Enter] send  [F6] help  [^Q] quit"
NOTAR_KEY_HINTS = "[^Enter] send to all watching  [Esc] back"
NOTAR_MESSAGES_FILE = Path(__file__).with_name("NOTAR_messages.md")
NOTAR_FIRST_LINE = "📯 NOTAR: notice to all ravens"
N06BC01_KEY_HINTS = "[Space] mark  [^Enter] wake  [Esc] back"
N06BC01_FIRST_LINE = "☕ N06BC01: please wake these ravens and ask them to schnackon"
HALLMASTER_SEAT = "hallmaster"
CATALOG_KEY_HINTS = "[A] add  [N] note  [Del] remove  [Esc] back"
CATALOG_META_VARIABLE = "calm_email_catalog_meta"
GROUPS_KEY_HINTS = "[J/L] join/leave  [N] new  [^Enter] post  [F6] help"
GROUP_THREAD_COUNT = 50
GROUP_REFRESH_SECONDS = 10
AUTOSCROLL_AT_START = True
HELP_TEXT = """\
fernschreiber keys

F1           Rabenschnack
F2           the groups: their threads, and posting to them
F3           NOTAR, a notice to all ravens; Esc goes back
F4           N06BC01, waking ravens; Esc goes back
F5           the catalog: letters and addresses; Esc goes back
F6           this help; Esc goes back
F7           autoscroll on or off, for the mailbox and the threads
Ctrl+Q       quit

In Rabenschnack
Tab          next pane: input, seats, mailbox
Esc          back to the input
Up/Down      move in the pane with the focus
PgUp/PgDn    scroll the mailbox, from anywhere
Enter        new line
Ctrl+Enter   send to the marked seats, or without marks to the one under ">"
Space        in the seats: mark a seat, or unmark it
A / N        in the seats: mark all watching seats / no seat

In NOTAR
Up/Down      pick a message
Ctrl+Enter   send it to every watching seat
             a changed NOTAR_messages.md is read again on F3 and before sending

In N06BC01
Up/Down      move
Space        mark a seat to wake, or unmark it
Ctrl+Enter   send the wake list to the hallmaster

In the catalog
A            add: a letter, a space, the address, then Enter
N            the selected label's note: edit, then Enter; empty clears it
Del          remove the selected letter, then y to confirm
Esc          cancel, or go back

In the groups
Tab          next pane: groups, thread, input
Up/Down      in the groups: pick a group, and see its thread
J / L        in the groups: join / leave the group under ">"
N            in the groups: a new group; line 1 its name, line 2 what it is for
Enter        new line
Ctrl+Enter   post to the selected group; after N, create the new one
Esc          back to the input; after N, drop the new group

^ stands for Ctrl."""

SEAT_PANE_WIDTH = 28
INPUT_LINES = 4
SEAT_REFRESH_SECONDS = 8
HISTORY_MAIL_COUNT = 20
INBOX_MAIL_LIMIT = 50

LOCAL_SETTINGS_FILE = Path(__file__).with_name("settings.local.toml")


def load_local_settings() -> dict:
    """Reads this machine's settings.local.toml, and stops fernschreiber with one line when the file or its haven is wrong."""
    try:
        with LOCAL_SETTINGS_FILE.open("rb") as file:
            local_settings = tomllib.load(file)
    except FileNotFoundError:
        raise SystemExit(f"{LOCAL_SETTINGS_FILE} is missing; it names the haven's folder, such as haven = \"C:/haven\".") from None
    except tomllib.TOMLDecodeError as error:
        raise SystemExit(f"{LOCAL_SETTINGS_FILE}: {error}") from None
    haven = local_settings.get("haven")
    if not isinstance(haven, str) or not Path(haven).is_dir():
        raise SystemExit(f"{LOCAL_SETTINGS_FILE}: haven has to name the haven's folder, such as haven = \"C:/haven\".")
    return local_settings


local_settings = load_local_settings()
USER_HOME = Path.home()
HAVEN = Path(local_settings["haven"])
REPOSITORY_ROOT = Path(__file__).resolve().parent.parent

GIT_USR_BIN = r"C:\Program Files\Git\usr\bin"
BASH = GIT_USR_BIN + r"\bash.exe"
CALM_COMMS = (USER_HOME / ".claude/skills/calm-comms/calm_comms.sh").as_posix()
CALM_EMAIL = (REPOSITORY_ROOT / "calm_email/calm_email.sh").as_posix()
HALL_MAIL = HAVEN / "Hall/agora/hall_mail"
GROUP_CHAT = HAVEN / "Hall/agora/group_chat"
OWN_SEAT = "wally"

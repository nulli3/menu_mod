"""Builds spawn_props.lua: the list of the props of the spawn menu (features/sandbox/spawnmenu.lua).

A prop is an entity file of the game: the spawn menu gives its path to the game, and the game makes the entity.
The game has no list of them, so this takes the lists of files of its archives and keeps the '.ent' files of
the folders which have what stands in the world (see FOLDERS), but for the leftovers of the developers (see
SKIPPED). Only the names of the files are written down, nothing of what is in them. The list has to be built again
when an update of the game adds or removes files.

It needs WolvenKit CLI (https://github.com/WolvenKit/WolvenKit): 'dotnet tool install --global WolvenKit.CLI'.
Listing the archives takes about a minute.

Usage:
    python data/build_spawn_props.py
    python data/build_spawn_props.py --game "D:\\Games\\Cyberpunk 2077" --wolvenkit "C:\\Tools\\cp77tools.exe"
    python data/build_spawn_props.py --lists listing1.txt listing2.txt     (lists of files which were made earlier)
"""
import argparse
import collections
import ctypes
import glob
import os
import re
import shutil
import subprocess
import sys

DEFAULT_GAME = r"C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077"
OUTPUT_NAME = "spawn_props.lua"

# Folders of 'base' and of 'ep1' (Phantom Liberty) the props are taken from
FOLDERS = [
    "environment",
    r"gameplay\devices",
    r"gameplay\loot",
    r"gameplay\items",
    r"items\interactive",
    r"items\light_crowd_items",
    "prefabs",
    "static",
]

# A file with any of these in its path is left out: what the developers have tried things on
SKIPPED = [
    "\\test\\",
    "\\tests\\",
    "_test",
    "test_",
]

PROP = re.compile(r"^(base|ep1)\\(%s)\\.+\.ent$" % "|".join(re.escape(folder) for folder in FOLDERS))

HEADER = """\
---Entity files of the game which the spawn menu lists as props: what stands in the world (decoration, devices,
---containers of loot, things people hold), by the folders they are in. These are the names of the files and nothing
---of what is in them.
---The list was made from the lists of files of the archives of the game of the build %s, Phantom Liberty
---included ('ep1' folders): every '.ent' file of 'environment', 'gameplay\\devices', 'gameplay\\loot',
---'gameplay\\items', 'items\\interactive', 'items\\light_crowd_items', 'prefabs' and 'static', but for the files
---the developers have tried things on ('test' in the name). A game without Phantom Liberty makes nothing
---of the files of 'ep1'.
---It is built by data/build_spawn_props.py, and is not to be changed by hand.

---@class SpawnPropFolder
---@field [1] string The folder
---@field [2] string[] The files of it, with no '.ent'

---@type SpawnPropFolder[]
return {"""

MAX_LINE = 120


class BuildError(Exception):
    pass


def find_tool(given):
    tool = given or os.environ.get("WOLVENKIT_CLI") or shutil.which("cp77tools")

    if not tool or not os.path.isfile(tool):
        raise BuildError("WolvenKit CLI (cp77tools) was not found. Install it with 'dotnet tool install --global "
                         "WolvenKit.CLI', or pass the path to cp77tools.exe with --wolvenkit.")

    return tool


def list_archives(game):
    """Archives of the game which may have entities. Sounds and texts are of no use here."""
    root = os.path.join(game, "archive", "pc")

    if not os.path.isdir(root):
        raise BuildError("The game was not found in '%s' (there is no '%s'). Pass its folder with --game."
                         % (game, root))

    archives = []

    for folder in ("content", "ep1"):
        for path in sorted(glob.glob(os.path.join(root, folder, "*.archive"))):
            if not os.path.basename(path).startswith(("lang_", "audio_")):
                archives.append(path)

    return archives


def list_entities(tool, archive):
    """Asks WolvenKit CLI for the '.ent' files of an archive. It takes one archive at a time, and a pattern with
    no backslashes in it."""
    result = subprocess.run([tool, "archive", archive, "-l", "-r", "[.]ent$"], capture_output=True, text=True,
                            errors="replace")
    output = result.stdout + result.stderr

    if result.returncode != 0 or "Unhandled exception" in output:
        raise BuildError("WolvenKit CLI failed for '%s':\n%s" % (archive, output[-2000:]))

    return output.splitlines()


def pick_props(lines):
    """Picks the props out of the lines of a list of files. The lines which are no paths are what the tool says
    about its work."""
    props = set()

    for line in lines:
        path = line.strip().lower().replace("/", "\\")

        if PROP.match(path) and not any(part in path for part in SKIPPED):
            props.add(path)

    return props


class FileVersion(ctypes.Structure):
    """VS_FIXEDFILEINFO of Windows: the version an executable tells about itself"""
    _fields_ = [(name, ctypes.c_uint32) for name in (
        "signature", "struct_version", "file_version_high", "file_version_low", "product_version_high",
        "product_version_low", "flags_mask", "flags", "system", "kind", "subkind", "date_high", "date_low")]


def read_build(game):
    """The build of the game, for the header of the list: the version its executable tells about itself."""
    path = os.path.join(game, "bin", "x64", "Cyberpunk2077.exe")

    try:
        api = ctypes.WinDLL("version")
        size = api.GetFileVersionInfoSizeW(path, None)
        data = ctypes.create_string_buffer(max(size, 1))
        info = ctypes.POINTER(FileVersion)()
        length = ctypes.c_uint(0)

        if (not size or not api.GetFileVersionInfoW(path, 0, size, data)
                or not api.VerQueryValueW(data, "\\", ctypes.byref(info), ctypes.byref(length)) or not length.value):
            return "unknown"

        high, low = info.contents.file_version_high, info.contents.file_version_low

        return "%d.%d.%d.%d" % (high >> 16, high & 0xFFFF, low >> 16, low & 0xFFFF)
    except (AttributeError, OSError):
        # It is not Windows, or the file is not there
        return "unknown"


def write_list(props, build, target):
    folders = collections.OrderedDict()

    for path in sorted(props):
        folder, _, name = path.rpartition("\\")

        # The folders are written as long strings of Lua, and the names in quotes
        if '"' in path or "]]" in path:
            raise BuildError("A path which can't be written to Lua: " + path)

        folders.setdefault(folder, []).append(name[:-len(".ent")])

    lines = (HEADER % build).split("\n")

    for folder, names in folders.items():
        lines.append("    { [[%s]], {" % folder)
        row = "       "

        for name in names:
            piece = ' "%s",' % name

            if len(row) + len(piece) > MAX_LINE:
                lines.append(row)
                row = "       "

            row += piece

        lines.append(row.rstrip(","))
        lines.append("    } },")

    lines[-1] = "    } }"
    lines.append("};")

    with open(target, "w", encoding="utf-8", newline="") as stream:
        stream.write("\r\n".join(lines) + "\r\n")

    return len(folders)


def main():
    parser = argparse.ArgumentParser(description="Builds the list of the props of the spawn menu out of the lists "
                                                 "of files of the installed game.")
    parser.add_argument("--game", default=os.environ.get("CYBERPUNK_PATH") or DEFAULT_GAME,
                        help="Folder the game is installed to. CYBERPUNK_PATH environment variable is used when it is "
                             "set, Steam's default folder otherwise.")
    parser.add_argument("--wolvenkit", help="Path to cp77tools.exe. WOLVENKIT_CLI environment variable is used when it "
                                            "is set, the one from PATH otherwise.")
    parser.add_argument("--lists", nargs="+", metavar="FILE",
                        help="Lists of files of the archives which were made earlier, a path on a line: the archives "
                             "are not listed again.")
    parser.add_argument("--build", help="The build of the game the lists are of, for the header of the list. It is "
                                        "read from the game when it is not given.")
    arguments = parser.parse_args()

    output = os.path.join(os.path.dirname(os.path.abspath(__file__)), OUTPUT_NAME)
    props = set()

    try:
        if arguments.lists:
            for path in arguments.lists:
                with open(path, encoding="utf-8", errors="replace") as stream:
                    props |= pick_props(stream.read().splitlines())
        else:
            tool = find_tool(arguments.wolvenkit)

            for archive in list_archives(arguments.game):
                found = pick_props(list_entities(tool, archive))
                props |= found

                print("%s: %d props" % (os.path.basename(archive), len(found)))

        if not props:
            raise BuildError("No props were found: the lists have no '.ent' files of the folders of the props.")

        folders = write_list(props, arguments.build or read_build(arguments.game), output)
    except (BuildError, OSError) as error:
        print("Build failed. " + str(error), file=sys.stderr)
        return 1

    print("Built '%s': %d props of %d folders." % (output, len(props), folders))
    print("deploy.ps1 copies it to the game together with the rest of the mod.")

    return 0


if __name__ == "__main__":
    sys.exit(main())

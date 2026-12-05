"""Builds menu_mod.archive: the part of the mod which is made of game resources, not of Lua.

Lua can't draw anything through the walls, the game needs a material for that. Compiled shaders can't be added to
the game, but a material template tells how its shaders are used (depth test, blending), and a copy of a template
still finds the shaders of the original one: they are looked up by the name which is written inside of the template.
So this takes the template the game highlights loot with, switches the depth test off in a copy of it,
and adds materials of the copy to the list of overlays the game can put on anything ('loot_highlight' effect set).
The materials are set up the way the highlight is a steady colour, not the wave loot has (see PARAMETERS).
features/visuals/chams.lua puts them on NPCs.

Nothing of the game is kept in the repository: the files are taken out of the game which is installed,
that is why the archive has to be built again when an update of the game changes them.

It needs WolvenKit CLI (https://github.com/WolvenKit/WolvenKit): 'dotnet tool install --global WolvenKit.CLI'.

Usage:
    python archive/build.py
    python archive/build.py --game "D:\\Games\\Cyberpunk 2077" --wolvenkit "C:\\Tools\\cp77tools.exe"
"""
import argparse
import copy
import glob
import json
import math
import os
import shutil
import subprocess
import sys
import tempfile

DEFAULT_GAME = r"C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077"
ARCHIVE_NAME = "menu_mod"

# What is taken from the game
TEMPLATE = r"base\materials\loot_drop_highlight.mt"
INSTANCE = r"base\gameplay\loot\materials\dead_bodies_loot_highlight.mi"
EFFECT_SET = r"base\gameplay\game_effects\loot_highlight.es"

# What is added to it
OWN_TEMPLATE = r"menu_mod\chams\chams_overlay.mt"

# Colours the glow can have: name, colour (red, green, blue). The menu of the mod lets pick one of them for every
# kind of people, so features/visuals/chams.lua has the same list: it has to be changed together with this one.
# Every part of a colour is either 0 or 255 on purpose: the shader makes the colour brighter and cuts it at the full
# one, and only such colours stay the same after that. These seven are all there are.
COLOURS = [
    ("red", (255, 0, 0)),
    ("yellow", (255, 255, 0)),
    ("green", (0, 255, 0)),
    ("cyan", (0, 255, 255)),
    ("blue", (0, 0, 255)),
    ("magenta", (255, 0, 255)),
    ("white", (255, 255, 255)),
]

# Overlays which are added to the effect set, one for a colour: tag, material, colour.
# The tags are what features/visuals/chams.lua asks the game for.
OVERLAYS = [("menumod_chams_" + name, "menu_mod\\chams\\chams_%s.mi" % name, colour) for name, colour in COLOURS]

# Numbers the materials give to the shader of the highlight.
#
# What the shader draws is: colour * intensity * (wave + (1 - wave) * solid) * (1 + grid), cut at the full colour.
# 'wave' runs over the object once in two seconds and is zero in between, 'grid' is a pattern of lines,
# 'solid' is zero near the camera and grows with the distance up to 0.4: it goes from zero at
# SolidBlendingDistanceStart, and the smaller the gap to SolidBlendingDistanceEnd is, the faster it grows.
# It is zero everywhere when the end is not above zero and above the start.
# The material of the game this one is made of has both distances at zero, so the wave is all it draws: the object
# is not seen most of the time. Here 'solid' is 0.4 at any distance, and the intensity makes the full colour out of it
# (anything from 2.5 does), so neither the wave nor the grid can make it any brighter: the colour does not change.
# With a smaller intensity the colour is dimmer, and the wave and the grid are seen over it.
#
# This is read from the compiled pixel shader of 'loot_drop_highlight' (engine\shader_final.cache of the game).
PARAMETERS = {
    "HighlightIntensity": 3.0,
    "SolidBlendingDistanceStart": 0.0,
    "SolidBlendingDistanceEnd": 0.0001,
}

# Archives the files were found in when this was written. The rest are looked through when they are not there.
PREFERRED_ARCHIVES = [r"ep1\ep1_2_gamedata.archive", r"ep1\ep1_1_nightcity.archive", r"content\basegame_1_engine.archive"]


class BuildError(Exception):
    pass


def run_tool(tool, *arguments):
    """Runs WolvenKit CLI. It reports most of its failures in the output only, so the output is what gets checked."""
    result = subprocess.run([tool, *arguments], capture_output=True, text=True, errors="replace")
    output = result.stdout + result.stderr

    if result.returncode != 0 or "Unhandled exception" in output:
        raise BuildError("WolvenKit CLI failed: %s\n%s" % (" ".join(arguments), output[-2000:]))

    return output


def find_tool(given):
    tool = given or os.environ.get("WOLVENKIT_CLI") or shutil.which("cp77tools")

    if not tool or not os.path.isfile(tool):
        raise BuildError("WolvenKit CLI (cp77tools) was not found. Install it with 'dotnet tool install --global "
                         "WolvenKit.CLI', or pass the path to cp77tools.exe with --wolvenkit.")

    return tool


def list_archives(game):
    """Archives of the game, the ones the files are expected in go first. Sounds and texts are of no use here."""
    root = os.path.join(game, "archive", "pc")

    if not os.path.isdir(root):
        raise BuildError("The game was not found in '%s' (there is no '%s'). Pass its folder with --game." % (game, root))

    archives = [os.path.join(root, name) for name in PREFERRED_ARCHIVES]

    for folder in ("ep1", "content"):
        for path in sorted(glob.glob(os.path.join(root, folder, "*.archive"))):
            name = os.path.basename(path)

            if path not in archives and not name.startswith(("lang_", "audio_")):
                archives.append(path)

    return [path for path in archives if os.path.isfile(path)]


def extract_sources(tool, game, folder):
    """Takes the three files out of the game and turns them into JSON."""
    wanted = [TEMPLATE, INSTANCE, EFFECT_SET]
    # A dot stands for the path separator: backslashes in the pattern are more trouble than they are worth
    pattern ="^(" + "|".join(".".join(part.replace(".", "\\.") for part in path.split("\\")) for path in wanted) + ")$"

    for archive in list_archives(game):
        if all(os.path.isfile(os.path.join(folder, path)) for path in wanted):
            break

        run_tool(tool, "unbundle", archive, "-o", folder, "-r", pattern)

    missing = [path for path in wanted if not os.path.isfile(os.path.join(folder, path))]

    if missing:
        raise BuildError("These files were not found in the archives of the game: " + ", ".join(missing))

    run_tool(tool, "convert", "serialize", folder)


def load(folder, path):
    with open(os.path.join(folder, path + ".json"), encoding="utf-8") as handle:
        return json.load(handle)


def save(document, folder, path):
    """Writes the document as JSON and turns it into a file of the game, at the path it has in the game."""
    target = os.path.join(folder, "packed", ARCHIVE_NAME, path)
    json_path = os.path.join(folder, "json", path + ".json")
    converted = os.path.join(folder, "converted", path.replace("\\", "_"))

    for directory in (os.path.dirname(target), os.path.dirname(json_path), converted):
        os.makedirs(directory, exist_ok=True)

    with open(json_path, "w", encoding="utf-8", newline="\n") as handle:
        json.dump(document, handle, indent=2)

    return json_path, converted, target


def convert(tool, json_path, converted, target):
    # The converter puts its output right into the folder it is given, whatever the folder of the source was
    run_tool(tool, "convert", "deserialize", json_path, "-o", converted)

    produced = os.path.join(converted, os.path.basename(target))

    if not os.path.isfile(produced):
        raise BuildError("WolvenKit CLI did not make '%s' out of '%s'." % (os.path.basename(target), json_path))

    shutil.move(produced, target)


def make_template(template):
    """The copy of the template which is drawn over everything. The name inside stays: shaders are found by it."""
    template = copy.deepcopy(template)

    for technique in template["Data"]["RootChunk"]["techniques"]:
        for material_pass in technique["passes"]:
            depth = material_pass["depthStencilMode"]
            depth["depthTestEnable"] = 0
            depth["depthFunc"] = "COMPARISON_Always"

    return template


def set_value(values, kind, name, content):
    """Changes a parameter the material gives to its template, or adds it when the material did not have it."""
    for value in values:
        if name in value:
            value[name] = content
            return

    values.append({"$type": kind, name: content})


def read_values(root):
    """Parameters of a material by their names."""
    return {name: content for value in root["values"] for name, content in value.items() if name != "$type"}


def make_instance(instance, colour):
    instance = copy.deepcopy(instance)
    root = instance["Data"]["RootChunk"]
    root["baseMaterial"]["DepotPath"]["$value"] = OWN_TEMPLATE

    set_value(root["values"], "Color", "HighlightColor",
              {"$type": "Color", "Alpha": 255, "Blue": colour[2], "Green": colour[1], "Red": colour[0]})

    for name, number in PARAMETERS.items():
        set_value(root["values"], "Float", name, number)

    return instance


def make_effect_set(effect_set):
    """Overlays of the game stay where they are, the ones of the mod are added after them."""
    effect_set = copy.deepcopy(effect_set)
    effects = effect_set["Data"]["RootChunk"]["effects"]
    pattern = effects[0]

    for tag, material, _ in OVERLAYS:
        effect = copy.deepcopy(pattern)
        # Every object of the file has a number of its own
        first_id = len(effects) * 2

        effect["tag"]["$value"] = tag
        effect["effectExecutors"][0]["HandleId"] = str(first_id)
        effect["effectExecutors"][0]["Data"]["material"]["DepotPath"]["$value"] = material
        effect["objectProviders"][0]["HandleId"] = str(first_id + 1)
        effects.append(effect)

    return effect_set


def check(tool, archive, folder):
    """Reads the archive back: a file which is wrong in there does not fail in the game, it just draws nothing."""
    run_tool(tool, "unbundle", archive, "-o", folder)
    run_tool(tool, "convert", "serialize", folder)

    template = load(folder, OWN_TEMPLATE)["Data"]["RootChunk"]
    original_name = load(os.path.join(folder, "..", "sources"), TEMPLATE)["Data"]["RootChunk"]["name"]["$value"]

    if template["name"]["$value"] != original_name:
        raise BuildError("The template lost its name.")

    for technique in template["techniques"]:
        for material_pass in technique["passes"]:
            if material_pass["depthStencilMode"]["depthTestEnable"] != 0:
                raise BuildError("The depth test is still on in the template.")

    for _, material, colour in OVERLAYS:
        root = load(folder, material)["Data"]["RootChunk"]
        values = read_values(root)
        written = values.get("HighlightColor", {})

        if root["baseMaterial"]["DepotPath"]["$value"] != OWN_TEMPLATE \
                or (written.get("Red"), written.get("Green"), written.get("Blue")) != colour:
            raise BuildError("'%s' is not what it should be." % material)

        for name, number in PARAMETERS.items():
            # The game keeps the numbers with less precision than Python does
            if not math.isclose(values.get(name, math.nan), number, rel_tol=1e-5, abs_tol=1e-9):
                raise BuildError("'%s' has %s of %s, not of %s." % (material, name, values.get(name), number))

    effects = load(folder, EFFECT_SET)["Data"]["RootChunk"]["effects"]
    materials = {effect["tag"]["$value"]: effect["effectExecutors"][0]["Data"]["material"]["DepotPath"]["$value"]
                 for effect in effects}

    for tag, material, _ in OVERLAYS:
        if materials.get(tag) != material:
            raise BuildError("The effect set has no '%s'." % tag)

    return sorted(materials)


def build(tool, game, output):
    with tempfile.TemporaryDirectory(prefix="menu_mod_archive_") as folder:
        sources = os.path.join(folder, "sources")
        os.makedirs(sources)
        extract_sources(tool, game, sources)

        template = load(sources, TEMPLATE)
        instance = load(sources, INSTANCE)
        effect_set = load(sources, EFFECT_SET)

        documents = [(make_template(template), OWN_TEMPLATE), (make_effect_set(effect_set), EFFECT_SET)]
        documents += [(make_instance(instance, colour), material) for _, material, colour in OVERLAYS]

        for document, path in documents:
            convert(tool, *save(document, folder, path))

        packed = os.path.join(folder, "packed")
        run_tool(tool, "pack", os.path.join(packed, ARCHIVE_NAME), "-o", packed)

        archive = os.path.join(packed, ARCHIVE_NAME + ".archive")

        if not os.path.isfile(archive):
            raise BuildError("WolvenKit CLI did not make the archive.")

        check_folder = os.path.join(folder, "check")
        os.makedirs(check_folder)
        tags = check(tool, archive, check_folder)

        shutil.copyfile(archive, output)

    return tags


def main():
    parser = argparse.ArgumentParser(description="Builds menu_mod.archive out of the files of the installed game.")
    parser.add_argument("--game", default=os.environ.get("CYBERPUNK_PATH") or DEFAULT_GAME,
                        help="Folder the game is installed to. CYBERPUNK_PATH environment variable is used when it is "
                             "set, Steam's default folder otherwise.")
    parser.add_argument("--wolvenkit", help="Path to cp77tools.exe. WOLVENKIT_CLI environment variable is used when it "
                                            "is set, the one from PATH otherwise.")
    arguments = parser.parse_args()

    output = os.path.join(os.path.dirname(os.path.abspath(__file__)), ARCHIVE_NAME + ".archive")

    try:
        tags = build(find_tool(arguments.wolvenkit), arguments.game, output)
    except BuildError as error:
        print("Build failed. " + str(error), file=sys.stderr)
        return 1

    print("Built '%s' (%d bytes)." % (output, os.path.getsize(output)))
    print("Overlays of 'loot_highlight' in it: " + ", ".join(tags))
    print("deploy.ps1 copies it to the game together with the rest of the mod.")

    return 0


if __name__ == "__main__":
    sys.exit(main())

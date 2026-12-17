"""Documents the game code the native library depends on: where it is in the installed game, its disassembly
and a byte signature for each piece.

The library finds game functions and virtual tables by RED4ext address hashes (the k...Hash constants in src/*.cpp).
RED4ext resolves a hash through the address list that ships with the game (bin/x64/cyberpunk2077_addresses.json),
so most hashes survive a game update. Some do not, and the code behind a hash can change. The document this script
writes records what that code is in the build the library was written for, so that after an update a function can
be compared with its old self, or found again by its signature.

The constants are read from the sources, so a new one is picked up by itself; DESCRIPTIONS below only adds a line
of text to each. Nothing of the game is kept in this script: the code is read from the game which is installed.
The document, however, quotes the game's machine code.

It needs capstone: 'pip install capstone'.

Usage:
    python native/signatures.py
        writes native/signatures.md
    python native/signatures.py --game "D:\\Games\\Cyberpunk 2077" --output patch_2.5.md
    python native/signatures.py --check native/signatures.md
        after a game update: looks up every signature of an earlier document in the installed game, and tells
        whether the hash still leads to the same code
"""
import argparse
import bisect
import collections
import datetime
import glob
import os
import re
import struct
import sys

try:
    import capstone
    from capstone import x86_const
except ImportError:
    sys.exit("capstone is not installed: pip install capstone")

DEFAULT_GAME = os.environ.get("CYBERPUNK_PATH") or r"C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077"
NATIVE = os.path.dirname(os.path.abspath(__file__))

# What each constant of the library leads to. A constant which is not listed here is documented without this line.
DESCRIPTIONS = {
    "kRotateCameraHash": "`game::FPPCameraComponent::Rotate(float, float, float, float, float, bool)`: rotates the "
                         "first-person camera. Hooked.",
    "kUpdateLookHash": "The caller of Rotate for the player: applies the look input of the current frame. Hooked.",
    "kEnableVehiclePhysicsHash": "`vehicle::BaseObject::ForceEnablePhysics`: makes the physics simulate a vehicle "
                                 "again, whatever was suppressing it.",
    "kLeaveTrafficHash": "`bool (vehicle::BaseObject*)`: detaches a vehicle from traffic and hands it over to "
                         "the physics.",
    "kToggleVehiclePhysicsHash": "`void (vehicle::BaseObject*, why, isMoved)`: sets or clears one reason for "
                                 "the physics not to simulate a vehicle.",
    "kIsProxyThereHash": "`bool (manager, id)`: tells whether the physics proxy manager has a proxy with this id.",
    "kGetProxyHash": "`void* (id)`: returns the physics proxy with this id. Never called: the library reads "
                     "the location of the proxy manager pointer out of its code.",
    "kTakeProxyHash": "`(manager, out, id)`: acquires a reference to a physics proxy.",
    "kDropProxyHash": "`bool (taken)`: drops a reference acquired by kTakeProxyHash, and returns true if it was "
                      "the last one. The game uses it for every reference of this kind, not only for proxies.",
    "kFreeProxyHash": "`(proxy)`: returns the memory of a physics proxy which has been destroyed.",
    "kOpenProxyHash": "`(out, id)`: called before a body is changed; determines whether the change is applied "
                      "at once or queued until the physics step is over.",
    "kCommitProxyHash": "`(id, block)`: hands a block of queued changes over to the proxy manager, after a body "
                        "is changed.",
    "kSetProxyStateHash": "`(id, queue, block, body, shape, what, value, value size, flags)`: changes the state "
                          "of a physics body.",
    "kSetPlacedTransformHash": "`void (ent::IPlacedComponent*, const WorldTransform&)`: sets the world transform "
                               "of a placed component.",
    "kSetWeatherHash": "`bool SetWeather(system, CName state, CName source, float blendTime, uint32_t priority)`: "
                       "starts a transition to a weather state.",
    "kWeatherTickHash": "`void Tick(system, float timeOfDayInHours)`: runs the weather cycle on every frame. "
                        "Hooked.",
    "kKeepTimeHash": "Passes the time of day on to the environment system: what the weather tick does when "
                     "the cycle is switched off.",
    "kTimeUpdateHash": "`void Update(system, float delta, context)`: the per-frame update of gameTimeSystem. "
                       "Hooked.",
    "kFillEnvironmentHash": "`void Fill(environment, context)`: fills the environment context of the frame, "
                            "the blended area parameters among it. Hooked.",
    "kWeatherVtableHash": "The virtual table of the weather system.",
    "kEnvironmentVtableHash": "The virtual table of worldRuntimeSystemEnvironment.",
    "kTimeSystemVtableHash": "The virtual table of gameTimeSystem.",
}

# A signature has at least this many bytes which are not wildcards. The shortest unique run is often nothing but
# the first instructions every function has, and a new build could well have a second function which starts so.
MIN_FIXED_BYTES = 16

# A signature is not looked for beyond this many bytes
MAX_SIGNATURE_BYTES = 128

# A pattern with fewer fixed bytes than this is in the code too many times to be worth a scan
FIRST_SCAN_FIXED_BYTES = 5
MAX_CANDIDATES = 500000

Section = collections.namedtuple("Section", "name rva virtual_size raw raw_size is_code")
Constant = collections.namedtuple("Constant", "name number sources")
Entry = collections.namedtuple("Entry", "location rva secondary symbol")

DISASSEMBLER = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_64)
DISASSEMBLER.detail = True


class Image:
    """The game's executable, as it is on disk. Places in it are RVAs: offsets from the address it is loaded at."""

    def __init__(self, path):
        with open(path, "rb") as source:
            self.data = source.read()

        pe = struct.unpack_from("<I", self.data, 0x3C)[0]

        if self.data[pe:pe + 4] != b"PE\0\0":
            sys.exit("'%s' is not an executable" % path)

        section_count, self.timestamp = struct.unpack_from("<HI", self.data, pe + 6)
        optional_size = struct.unpack_from("<H", self.data, pe + 20)[0]
        optional = pe + 24
        self.base = struct.unpack_from("<Q", self.data, optional + 24)[0]
        self.size = struct.unpack_from("<I", self.data, optional + 56)[0]
        self.sections = []

        for index in range(section_count):
            header = optional + optional_size + index * 40
            name = self.data[header:header + 8].rstrip(b"\0").decode("ascii", "replace")
            virtual_size, rva, raw_size, raw = struct.unpack_from("<IIII", self.data, header + 8)
            flags = struct.unpack_from("<I", self.data, header + 36)[0]
            self.sections.append(Section(name, rva, virtual_size, raw, min(raw_size, virtual_size),
                                         bool(flags & 0x20000000)))

        # The exception directory lists every function which has a stack frame: where it begins and ends.
        # A function the compiler has split has one entry per fragment, and the unwind data of every fragment
        # but the first is chained to an earlier entry of the same function. The fragments which follow their
        # function directly are joined to it, so a function is listed whole.
        exception_rva, exception_size = struct.unpack_from("<II", self.data, optional + 112 + 3 * 8)
        table = self.read(exception_rva, exception_size - exception_size % 12)
        entries = sorted(entry for entry in struct.iter_unpack("<III", table) if entry[0])
        unwind_of = {begin: unwind for begin, end, unwind in entries}
        self.functions = []

        for begin, end, unwind in entries:
            if (self.functions and begin == self.functions[-1][1]
                    and self.first_fragment(begin, unwind_of) == self.functions[-1][0]):
                self.functions[-1] = (self.functions[-1][0], end)
            else:
                self.functions.append((begin, end))

        self.function_begins = [begin for begin, end in self.functions]

    def first_fragment(self, begin, unwind_of):
        """Where the function begins which the exception directory entry at 'begin' is a fragment of."""
        for step in range(16):
            # UNWIND_INFO: version and flags, the size of the prologue, the number of unwind codes, the frame
            # register; then the unwind codes, two bytes each and an even number of them. With the flag
            # UNW_FLAG_CHAININFO (4), the entry this one is chained to follows them.
            info = self.read(unwind_of.get(begin, 0), 4)

            if len(info) < 4 or not (info[0] >> 3) & 4:
                break

            chained = self.read(unwind_of[begin] + 4 + ((info[2] + 1) & ~1) * 2, 4)

            if len(chained) < 4:
                break

            begin = struct.unpack("<I", chained)[0]

        return begin

    def section_at(self, rva):
        for section in self.sections:
            if section.rva <= rva < section.rva + section.virtual_size:
                return section

        return None

    def offset_of(self, rva):
        """Where the byte at an RVA is in the file, or None when the file has no such byte."""
        section = self.section_at(rva)

        if section is None or rva - section.rva >= section.raw_size:
            return None

        return section.raw + rva - section.rva

    def rva_of(self, offset):
        for section in self.sections:
            if section.raw <= offset < section.raw + section.raw_size:
                return section.rva + offset - section.raw

        return None

    def read(self, rva, size):
        offset = self.offset_of(rva)

        return b"" if offset is None else self.data[offset:offset + size]

    def function_at(self, rva):
        """The bounds of the function an RVA is in, or None when the exception directory has no such function."""
        index = bisect.bisect_right(self.function_begins, rva) - 1

        if index >= 0 and rva < self.functions[index][1]:
            return self.functions[index]

        return None

    def code_ranges(self):
        """The parts of the file which hold code."""
        return [(section.raw, section.raw + section.raw_size) for section in self.sections if section.is_code]

    def version(self):
        position = self.data.find(b"\xBD\x04\xEF\xFE")  # the start of VS_FIXEDFILEINFO

        if position < 0:
            return "unknown"

        high, low = struct.unpack_from("<II", self.data, position + 8)

        return "%d.%d.%d.%d" % (high >> 16, high & 0xFFFF, low >> 16, low & 0xFFFF)

    def linked(self):
        return datetime.datetime.fromtimestamp(self.timestamp, datetime.timezone.utc).strftime("%Y-%m-%d")


class AddressList:
    """The address list that ships with the game: RED4ext address hash -> a place in the executable.

    The file is 150 MB of JSON in one line, so it is not parsed as JSON: the entries are picked out of the text.
    """
    ENTRY = re.compile(rb'\{"hash": "(\d+)"([^{}]*)"offset": "([0-9a-f]{4}):([0-9a-f]{8})"\}')

    def __init__(self, path, image, wanted):
        with open(path, "rb") as source:
            text = source.read()

        timestamp = re.search(rb'"Linker map timestamp": "([^"]*)"', text[:1000])
        self.timestamp = timestamp.group(1).decode() if timestamp else "unknown"

        self.entries = {}  # for the wanted hashes only: hash -> Entry
        self.hash_at = {}  # RVA -> the first hash which leads there
        self.more_at = {}  # RVA -> the other hashes which lead there, when there are any

        for match in self.ENTRY.finditer(text):
            number = int(match.group(1))
            section = int(match.group(3), 16)
            offset = int(match.group(4), 16)

            if not 1 <= section <= len(image.sections):
                continue

            rva = image.sections[section - 1].rva + offset

            if rva in self.hash_at:
                self.more_at.setdefault(rva, []).append(number)
            else:
                self.hash_at[rva] = number

            if number in wanted:
                rest = match.group(2).decode("utf-8", "replace")
                secondary = re.search(r'"secondary hash": "([^"]*)"', rest)
                symbol = re.search(r'"symbol": "([^"]*)"', rest)
                self.entries[number] = Entry("%s:%s" % (match.group(3).decode(), match.group(4).decode()), rva,
                                             secondary.group(1) if secondary else "",
                                             symbol.group(1) if symbol else "")

    def hashes_at(self, rva):
        if rva not in self.hash_at:
            return []

        return [self.hash_at[rva]] + self.more_at.get(rva, [])


class Instruction:
    """One instruction: its bytes, which of them a signature replaces with wildcards, and where it points."""

    def __init__(self, rva, data, wild, text, target, reference):
        self.rva = rva
        self.data = data
        self.wild = wild
        self.text = text
        self.target = target        # where a call or a jump goes
        self.reference = reference  # what an operand relative to the instruction (RIP) refers to


def disassemble(image, rva, size):
    """Returns the instructions of [rva, rva + size), and the bytes at its end which are not code.

    The bytes a signature must not rely on are marked in each instruction:
     - a 32-bit displacement: an address relative to the instruction, the offset of a field or of a stack variable;
     - the 32-bit target of a near call or jump;
     - a 64-bit constant which is an address inside the executable.
    One-byte displacements, short jumps and other constants are kept: they rarely change, and constants such as
    name hashes are what makes a signature unique.
    """
    code = image.read(rva, size)
    instructions = []
    decoded = 0

    for instruction in DISASSEMBLER.disasm(code, rva):
        data = bytes(instruction.bytes)
        wild = [False] * len(data)
        encoding = instruction.encoding
        target = None
        reference = None

        def mark(offset, length, value):
            # capstone tells where in the instruction a number is. That is checked against the number itself.
            if struct.unpack_from("<i" if length == 4 else "<q", data, offset)[0] != value:
                sys.exit("Instruction at %#x: the operand is not where capstone says it is" % instruction.address)

            wild[offset:offset + length] = [True] * length

        is_branch = instruction.group(capstone.CS_GRP_JUMP) or instruction.group(capstone.CS_GRP_CALL)

        for operand in instruction.operands:
            if operand.type == x86_const.X86_OP_IMM and is_branch:
                target = operand.imm

                if encoding.imm_size == 4:
                    mark(encoding.imm_offset, 4, target - instruction.address - instruction.size)
            elif operand.type == x86_const.X86_OP_IMM:
                if encoding.imm_size == 8 and image.base <= operand.imm < image.base + image.size:
                    mark(encoding.imm_offset, 8, operand.imm)
            elif operand.type == x86_const.X86_OP_MEM:
                if operand.mem.base == x86_const.X86_REG_RIP:
                    reference = instruction.address + instruction.size + operand.mem.disp

                if encoding.disp_size == 4:
                    mark(encoding.disp_offset, 4, operand.mem.disp)

        text = ("%-7s %s" % (instruction.mnemonic, instruction.op_str)).rstrip()
        instructions.append(Instruction(instruction.address, data, wild, text, target, reference))
        decoded += len(data)

    return instructions, code[decoded:]


def to_regex(data, wild):
    return re.compile(b"".join(b"." if is_wild else re.escape(bytes([byte])) for byte, is_wild in zip(data, wild)),
                      re.DOTALL)


def to_text(data, wild):
    return " ".join("??" if is_wild else "%02X" % byte for byte, is_wild in zip(data, wild))


def from_text(text):
    """The reverse of to_text."""
    tokens = text.split()

    return bytes(0 if token == "??" else int(token, 16) for token in tokens), [token == "??" for token in tokens]


def occurrences(image, regex, limit):
    """Where in the file the code matches a pattern, overlapping matches included. Stops after 'limit' of them."""
    found = []

    for start, end in image.code_ranges():
        position = start

        while len(found) < limit:
            match = regex.search(image.data, position, end)

            if match is None:
                break

            found.append(match.start())
            position = match.start() + 1

    return found


def unique_run(image, instructions, first, at_least=0):
    """The shortest run of whole instructions, from instructions[first] on, which is in the code exactly once.

    Returns its bytes and wildcards with the wildcards at its end cut off, or None when there is no such run within
    MAX_SIGNATURE_BYTES. The run is at least 'at_least' bytes long before the cut, and has at least MIN_FIXED_BYTES
    fixed bytes, unless the instructions end before that.
    """
    data = b""
    wild = []
    candidates = None
    best = None

    for instruction in instructions[first:]:
        if len(data) + len(instruction.data) > MAX_SIGNATURE_BYTES:
            break

        data += instruction.data
        wild = wild + instruction.wild
        fixed = wild.count(False)

        if fixed < FIRST_SCAN_FIXED_BYTES:
            continue

        regex = to_regex(data, wild)

        if candidates is None:
            # The one scan of the whole code: longer runs are only compared with what this one has found
            candidates = occurrences(image, regex, MAX_CANDIDATES)

            if len(candidates) >= MAX_CANDIDATES:
                candidates = None
                continue
        else:
            candidates = [offset for offset in candidates if regex.match(image.data, offset)]

        if len(candidates) == 1 and len(data) >= at_least:
            length = len(data)

            while wild[length - 1]:
                length -= 1

            best = (data[:length], wild[:length])

            if fixed >= MIN_FIXED_BYTES:
                break

    return best


def references_to(image, targets):
    """Finds the instructions 'lea register, [rip + ...]' which load one of the given RVAs: target -> their RVAs.

    That is how code refers to a virtual table: a constructor stores the table's address in the new object.
    """
    lea = re.compile(rb"[\x48\x4c]\x8d[\x05\x0d\x15\x1d\x25\x2d\x35\x3d]", re.DOTALL)
    found = {target: [] for target in targets}

    for section in image.sections:
        if not section.is_code:
            continue

        to_rva = section.rva - section.raw

        for match in lea.finditer(image.data, section.raw, section.raw + section.raw_size - 4):
            rva = match.start() + to_rva
            target = rva + 7 + struct.unpack_from("<i", image.data, match.start() + 3)[0]

            if target in found:
                found[target].append(rva)

    return found


def read_constants():
    """The address hashes of the library: every 'constexpr uint32_t k...Hash = N;' of its sources."""
    declaration = re.compile(r"constexpr\s+uint32_t\s+(k\w+Hash)\s*=\s*(\d+)[uU]?\s*;")
    constants = {}

    for path in sorted(glob.glob(os.path.join(NATIVE, "src", "*.[ch]pp"))):
        with open(path, encoding="utf-8") as source:
            for line_number, line in enumerate(source, 1):
                match = declaration.search(line)

                if match is None:
                    continue

                name, number = match.group(1), int(match.group(2))
                where = "native\\src\\%s:%d" % (os.path.basename(path), line_number)

                if name in constants and constants[name].number != number:
                    sys.exit("%s has two different values in the sources" % name)

                sources = constants[name].sources + [where] if name in constants else [where]
                constants[name] = Constant(name, number, sources)

    return list(constants.values())


def label_of(rva, names, addresses):
    """What is known about an RVA: the library's own constant, or the hashes of the address list."""
    if rva in names:
        return names[rva]

    hashes = addresses.hashes_at(rva)

    if not hashes:
        return ""

    return "hash " + ", ".join(str(number) for number in hashes[:3]) + (", ..." if len(hashes) > 3 else "")


def listing(image, instructions, rest, bounds, names, addresses):
    """The lines of a disassembly: RVA, bytes, instruction, and what the instruction points to."""
    lines = []

    for instruction in instructions:
        comment = ""

        if instruction.target is not None and not bounds[0] <= instruction.target < bounds[1]:
            comment = label_of(instruction.target, names, addresses)
        elif instruction.reference is not None:
            section = image.section_at(instruction.reference)
            comment = "%s %#x" % (section.name if section else "?", instruction.reference)
            label = label_of(instruction.reference, names, addresses)

            if label:
                comment += ", " + label

        line = "%08X  %-32s %s" % (instruction.rva, " ".join("%02X" % byte for byte in instruction.data),
                                   instruction.text)

        lines.append("%-92s ; %s" % (line, comment) if comment else line)

    if rest:
        rva = instructions[-1].rva + len(instructions[-1].data) if instructions else bounds[0]

        for start in range(0, len(rest), 16):
            lines.append("%08X  %s" % (rva + start, " ".join("%02X" % byte for byte in rest[start:start + 16])))

        lines.append("; the last %d bytes are not code" % len(rest))

    return lines


def document_function(out, image, entry, names, addresses):
    """Writes the part of the document about a function. Returns what the summary says about its signature."""
    bounds = image.function_at(entry.rva)
    is_end_known = bounds is not None and bounds[0] == entry.rva

    if not is_end_known:
        bounds = (entry.rva, entry.rva + 256)

    instructions, rest = disassemble(image, bounds[0], bounds[1] - bounds[0])
    out.append("| Size | %d bytes, %d instructions |\n" % (bounds[1] - bounds[0], len(instructions)))

    if not is_end_known:
        out.append("The exception directory has no function which starts here, so its end is not known: "
                   "the listing is the first 256 bytes.\n")

    signature = None
    first = 0

    # The start of the function is tried first, then the instructions after it, one by one
    for first in range(min(len(instructions), 40)):
        signature = unique_run(image, instructions, first)

        if signature is not None:
            break

    if signature is None:
        out.append("**No signature**: no run of its instructions is in the code only once.\n")
        summary = "none"
    else:
        offset = instructions[first].rva - entry.rva
        out.append("Signature, at the function's start + 0x%X:\n" % offset)
        out.append("```\n%s\n```\n" % to_text(*signature))
        summary = "%d bytes" % len(signature[0]) + (" at +0x%X" % offset if offset else "")

    out.append("```asm")
    out.extend(listing(image, instructions, rest, bounds, names, addresses))
    out.append("```\n")

    return "%d bytes" % (bounds[1] - bounds[0]), summary


def document_table(out, image, entry, references, names, addresses):
    """Writes the part of the document about a virtual table (or any other data which code refers to)."""
    out.append("Code refers to it in %d place%s%s.\n" % (
        len(references), "" if len(references) == 1 else "s",
        ": " + ", ".join("`0x%X`" % rva for rva in references[:8]) + (", ..." if len(references) > 8 else "")
        if references else ""))

    # A signature which starts at the reference itself is the simplest to use; the instructions before
    # the reference are added only when no reference has such a signature
    for lead in range(4):
        for reference in references:
            bounds = image.function_at(reference)

            if bounds is None:
                continue

            instructions, rest = disassemble(image, bounds[0], bounds[1] - bounds[0])
            index = next((index for index, instruction in enumerate(instructions) if instruction.rva == reference),
                         None)

            if index is None or index < lead:
                continue

            # The run has to reach the end of the 'lea' (7 bytes), which is what leads to the table
            start = instructions[index - lead].rva
            signature = unique_run(image, instructions, index - lead, reference - start + 7)

            if signature is None:
                continue

            covered = [instruction for instruction in instructions[index - lead:]
                       if instruction.rva < start + len(signature[0])]

            out.append("Signature of code which refers to the table, with the `lea` at signature + 0x%X:\n"
                       % (reference - start))
            out.append("```\n%s\n```\n" % to_text(*signature))
            out.append("The table is where that `lea` points: the address of the `lea` + 7 + the 32-bit number "
                       "in its last four bytes. The code is in the function at `0x%X`:\n" % bounds[0])
            out.append("```asm")
            out.extend(listing(image, covered, b"", bounds, names, addresses))
            out.append("```\n")

            return "%d bytes, in the function at 0x%X" % (len(signature[0]), bounds[0])

    out.append("**No signature**: no code which refers to it is in the game only once.\n")

    return "none"


def generate(image, game, output):
    constants = read_constants()

    if not constants:
        sys.exit("No k...Hash constants were found in '%s'" % os.path.join(NATIVE, "src"))

    addresses = AddressList(os.path.join(game, "bin", "x64", "cyberpunk2077_addresses.json"), image,
                            {constant.number for constant in constants})

    # The library's own names for the places its constants lead to
    names = {}

    for constant in constants:
        if constant.number in addresses.entries:
            names.setdefault(addresses.entries[constant.number].rva, constant.name)

    def is_function(constant):
        entry = addresses.entries.get(constant.number)
        section = image.section_at(entry.rva) if entry else None

        return section is not None and section.is_code

    functions = [constant for constant in constants if constant.number in addresses.entries and is_function(constant)]
    tables = [constant for constant in constants if constant.number in addresses.entries
              and not is_function(constant)]
    missing = [constant for constant in constants if constant.number not in addresses.entries]

    references = references_to(image, {addresses.entries[constant.number].rva for constant in tables})

    body = []
    rows = []

    def start(constant):
        entry = addresses.entries[constant.number]
        body.append("### %s\n" % constant.name)

        if constant.name in DESCRIPTIONS:
            body.append(DESCRIPTIONS[constant.name] + "\n")

        body.append("| | |\n|---|---|")
        body.append("| Source | %s |" % ", ".join("`%s`" % source for source in constant.sources))
        body.append("| Hash | %d |" % constant.number)

        if entry.symbol:
            body.append("| Name in the address list | `%s` |" % entry.symbol)

        if entry.secondary:
            body.append("| Secondary hash | `%s` |" % entry.secondary)

        body.append("| Address list | `%s` |" % entry.location)
        body.append("| RVA | `0x%X` (`0x%X` at the preferred base) |" % (entry.rva, image.base + entry.rva))

        return entry

    body.append("## Functions\n")

    for constant in functions:
        entry = start(constant)
        size, summary = document_function(body, image, entry, names, addresses)
        rows.append((constant, entry, size, summary))
        print("%-28s 0x%-8X %-11s signature: %s" % (constant.name, entry.rva, size, summary))

    if tables:
        body.append("## Virtual tables\n")

    for constant in tables:
        entry = start(constant)
        body.append("")
        summary = document_table(body, image, entry, references[entry.rva], names, addresses)
        rows.append((constant, entry, "table", summary))
        print("%-28s 0x%-8X %-11s signature: %s" % (constant.name, entry.rva, "table", summary))

    head = [
        "# Game code the native library depends on\n",
        "Written by `native\\signatures.py` from the installed game. Do not edit it: run the script again.\n",
        "| | |\n|---|---|",
        "| Game build | %s |" % image.version(),
        "| `Cyberpunk2077.exe` | linked on %s (time stamp `%08X`), %d bytes |" % (
            image.linked(), image.timestamp, len(image.data)),
        "| Address list | linker map of `%s` |\n" % addresses.timestamp,
        "The library finds this code by RED4ext address hashes, which RED4ext resolves through the address list "
        "that ships with the game (`bin\\x64\\cyberpunk2077_addresses.json`). This document records what "
        "the hashes lead to in the build above: after a game update, the code of a function can be compared "
        "with what is here, and a function whose hash is gone can be found again by its signature.\n",
        "- **RVA** is the offset from the address the executable is loaded at. `0001:0097c1fc` in the address "
        "list is that many bytes into the first section: RVA `0x1000 + 0x97c1fc`.",
        "- **Signature** is the code's bytes with `??` in place of what a new build is likely to change: "
        "32-bit displacements (addresses relative to the instruction, offsets of fields and of stack variables), "
        "the targets of near calls and jumps, and 64-bit addresses. One-byte displacements, short jumps and "
        "constants are kept. A signature is the shortest run of whole instructions which is in the code "
        "of this build exactly once and has at least %d fixed bytes." % MIN_FIXED_BYTES,
        "- In the listings, the comment of a call or a jump out of the function tells what is at its target, "
        "and the comment of an operand relative to the instruction tells its section and RVA: `hash N` is "
        "a hash of the address list, a `k...Hash` name is one of the library's own constants.",
        "- After a game update, `python native\\signatures.py --check <this file>` looks every signature up "
        "in the installed game and tells whether each hash still leads to the same code.\n",
        "| Constant | Hash | RVA | Size | Signature |\n|---|---|---|---|---|",
    ]

    for constant, entry, size, summary in rows:
        head.append("| [%s](#%s) | %d | `0x%X` | %s | %s |" % (
            constant.name, constant.name.lower(), constant.number, entry.rva, size, summary))

    for constant in missing:
        head.append("| %s | %d | not in the address list of this build | | |" % (constant.name, constant.number))
        print("%-28s is NOT in the address list of this build" % constant.name)

    head.append("")

    with open(output, "w", encoding="utf-8", newline="\n") as target:
        target.write("\n".join(head + body))

    print("Written '%s'" % output)


def read_document(path):
    """The signatures of a document written by generate(): (constant, hash, is a table, offset, signature)."""
    function = re.compile(r"^Signature, at the function's start \+ 0x([0-9A-Fa-f]+):")
    table = re.compile(r"^Signature of code which refers to the table, with the `lea` at signature \+ "
                       r"0x([0-9A-Fa-f]+):")
    found = []
    build = "unknown"
    name = number = pending = None

    with open(path, encoding="utf-8") as source:
        lines = source.read().split("\n")

    for index, line in enumerate(lines):
        if line.startswith("| Game build | "):
            build = line.split("|")[2].strip()
        elif line.startswith("### "):
            name, number, pending = line[4:].strip(), None, None
        elif line.startswith("| Hash | "):
            number = int(line.split("|")[2])
        elif function.match(line):
            pending = (False, int(function.match(line).group(1), 16))
        elif table.match(line):
            pending = (True, int(table.match(line).group(1), 16))
        elif line.startswith("```") and pending is not None and index + 1 < len(lines):
            found.append((name, number, pending[0], pending[1], lines[index + 1].strip()))
            pending = None

    return build, found


def check(image, game, path):
    build, signatures = read_document(path)

    if not signatures:
        sys.exit("'%s' has no signatures: it is not a document this script wrote" % path)

    addresses = AddressList(os.path.join(game, "bin", "x64", "cyberpunk2077_addresses.json"), image,
                            {number for name, number, is_table, offset, signature in signatures})

    print("The document is of build %s, the installed game is build %s." % (build, image.version()))
    failed = 0

    for name, number, is_table, offset, signature in signatures:
        data, wild = from_text(signature)
        places = []

        for match in occurrences(image, to_regex(data, wild), 5):
            if is_table:
                # The table is the target of the 'lea' in the matched code
                lea = match + offset
                places.append(image.rva_of(lea) + 7 + struct.unpack_from("<i", image.data, lea + 3)[0])
            else:
                places.append(image.rva_of(match) - offset)

        entry = addresses.entries.get(number)
        listed = "the hash leads to 0x%X" % entry.rva if entry else "the hash is not in the address list"

        if len(places) == 1 and entry and places[0] == entry.rva:
            verdict = "ok: the signature and the hash both lead to 0x%X" % entry.rva
        elif len(places) == 1:
            verdict = "CHANGED: the signature leads to 0x%X, %s" % (places[0], listed)
        elif not places:
            verdict = "CHANGED: the signature is not in the code, %s" % listed
        else:
            verdict = "CHANGED: the signature is in the code %d%s times (%s), %s" % (
                len(places), "+" if len(places) == 5 else "", ", ".join("0x%X" % place for place in places), listed)

        failed += not verdict.startswith("ok")
        print("%-28s %s" % (name, verdict))

    print("%d of %d are where the document says." % (len(signatures) - failed, len(signatures)))

    return 1 if failed else 0


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--game", default=DEFAULT_GAME, help="the folder the game is installed to")
    parser.add_argument("--output", default=os.path.join(NATIVE, "signatures.md"), help="the document to write")
    parser.add_argument("--check", metavar="DOCUMENT",
                        help="look the signatures of an earlier document up in the installed game")
    arguments = parser.parse_args()

    executable = os.path.join(arguments.game, "bin", "x64", "Cyberpunk2077.exe")

    if not os.path.isfile(executable):
        sys.exit("The game was not found in '%s': pass its folder with --game" % arguments.game)

    image = Image(executable)

    if arguments.check:
        sys.exit(check(image, arguments.game, arguments.check))

    generate(image, arguments.game, arguments.output)


if __name__ == "__main__":
    main()

# =============================================================================
# DBV Alpine Ridge MX — converts the real Verse track generator to JavaScript
# Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona · MIT License
#
# Reads  verse/AlpineMX/spline_math.verse (and loc_text.verse for the EN callouts)
# Writes docs/assets/track-generator.js, used by the interactive track on the web page.
#
#   python tools/verse_to_js.py
#
# It is not a general Verse compiler: it only understands the subset of the language
# used by `alpine_stage_builder` and `GenerateAlpineTrackWithMode`.
# =============================================================================
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = (ROOT / "verse/AlpineMX/spline_math.verse").read_text(encoding="utf-8-sig")
LOC = (ROOT / "verse/AlpineMX/loc_text.verse").read_text(encoding="utf-8-sig")
OUT = ROOT / "docs/assets/track-generator.js"

PAIRS = {"(": ")", "[": "]", "{": "}"}
# Written by hand in the JS prelude because they rely on failable expressions.
HANDWRITTEN = {"RollRange", "RollInt", "RecordLeftExtent", "AppendPoint"}


def strip_comment(line):
    in_str = False
    for i, c in enumerate(line):
        if c == '"':
            in_str = not in_str
        elif c == "#" and not in_str:
            return line[:i].rstrip()
    return line.rstrip()


def balance(text):
    depth, in_str = 0, False
    for c in text:
        if c == '"':
            in_str = not in_str
        elif not in_str:
            depth += (c in "([{") - (c in ")]}")
    return depth


def logical_lines(text):
    """(indent, text) pairs, with multi-line literals joined into one line."""
    out, buf, indent = [], "", 0
    for raw in text.splitlines():
        line = strip_comment(raw)
        if not line.strip():
            continue
        if not buf:
            indent = len(line) - len(line.lstrip())
            buf = line.strip()
        else:
            buf += " " + line.strip()
        if balance(buf) == 0:
            out.append((indent, buf))
            buf = ""
    assert not buf, buf
    return out


def closing(s, i):
    depth, in_str = 0, False
    for j in range(i, len(s)):
        c = s[j]
        if c == '"':
            in_str = not in_str
        elif not in_str:
            depth += (c in "([{") - (c in ")]}")
            if depth == 0:
                return j
    raise ValueError(s)


def split_top(s):
    parts, depth, in_str, cur = [], 0, False, ""
    for c in s:
        if c == '"':
            in_str = not in_str
        elif not in_str:
            depth += (c in "([{") - (c in ")]}")
            if c == "," and depth == 0:
                parts.append(cur)
                cur = ""
                continue
        cur += c
    if cur.strip():
        parts.append(cur)
    return [p.strip() for p in parts]


def expr(s):
    out, i = "", 0
    while i < len(s):
        c = s[i]
        if c == '"':
            j = s.index('"', i + 1)
            out += "`" + re.sub(r"\{(\w+)\}", r"${\1}", s[i + 1:j]) + "`"
            i = j + 1
            continue
        m = re.match(r"if \(", s[i:])
        if m and (i == 0 or not (s[i - 1].isalnum() or s[i - 1] in "_.")):
            code, i = if_expr(s, i)
            out += code
            continue
        m = re.match(r"[A-Za-z_]\w*", s[i:])
        if m:
            word = m.group()
            j = i + len(word)
            if s[j:j + 1] == "{":
                k = closing(s, j)
                inner = split_top(s[j + 1:k])
                if word == "array":
                    out += "[" + ", ".join(expr(p) for p in inner) + "]"
                else:
                    fields = [p.split(":=", 1) for p in inner]
                    out += "{" + ", ".join(f"{a.strip()}: {expr(b.strip())}" for a, b in fields) + "}"
                i = k + 1
                continue
            enum = re.match(r"(track_\w+|trials_\w+_kind|modular_road_piece_kind)\.(\w+)", s[i:])
            if enum:
                out += f'"{enum.group(2)}"'
                i += enum.end()
                continue
            if word in ("Mod", "Floor", "Quotient") and s[j:j + 1] == "[":
                k = closing(s, j)
                out += f"{word}(" + ", ".join(expr(p) for p in split_top(s[j + 1:k])) + ")"
                i = k + 1
                continue
            if word in TUPLES and s[j:j + 1] == "(":
                k = closing(s, j)
                out += f"{word}[{expr(s[j + 1:k])}]"
                i = k + 1
                continue
            out += word
            i = j
            continue
        if c == "(" and (i == 0 or not (s[i - 1].isalnum() or s[i - 1] == "_")):
            k = closing(s, i)
            parts = split_top(s[i + 1:k])
            inner = ", ".join(expr(p) for p in parts)
            out += f"[{inner}]" if len(parts) > 1 else f"({inner})"
            i = k + 1
            continue
        out += c
        i += 1
    return out


TUPLES = {"Theme", "SignStep", "Step", "Change", "Spot"}
BINDINGS = set()


def cond(s):
    parts = []
    for p in split_top(s):
        bind = re.match(r"(\w+) := (.+)", p)
        if bind:
            BINDINGS.add(bind.group(1))
            parts.append(f"({bind.group(1)} = {expr(bind.group(2))}, true)")
            continue
        p = re.sub(r"(?<![<>:!=])=(?!=)", "===", p.replace("<>", "!==")).replace("?", "")
        p = re.sub(r"\band\b", "&&", re.sub(r"\bor\b", "||", p))
        parts.append(expr(p))
    return " && ".join(parts)


def if_expr(s, i):
    p = s.index("(", i)
    q = closing(s, p)
    b = s.index("{", q)
    e = closing(s, b)
    code = f"({cond(s[p + 1:q])}) ? {expr(s[b + 1:e].strip())} : "
    m = re.match(r"\s*else\s*", s[e + 1:])
    assert m, s
    j = e + 1 + m.end()
    if s.startswith("if (", j):
        rest, j = if_expr(s, j)
        return f"({code}{rest})", j
    e = closing(s, j)
    return f"({code}{expr(s[j + 1:e].strip())})", e + 1


def block(lines, start, indent, returns):
    """Translates the lines deeper than `indent`; returns (js, next index)."""
    js, i, case_of = [], start, []
    while i < len(lines) and lines[i][0] > indent:
        ind, t = lines[i]
        pad = " " * ind
        nxt = i + 1
        if t.startswith("case (") and t.endswith(":"):
            js.append(f"{pad}switch ({expr(t[6:-2])}) {{")
            j = nxt
            while j < len(lines) and lines[j][0] > ind:
                label = lines[j][1][:-2].strip()
                body, k = block(lines, j + 1, lines[j][0], False)
                js.append(f"{pad}  " + ("default" if label == "_" else f"case {expr(label)}") + ": {")
                js += body + [f"{pad}    break;", f"{pad}  }}"]
                j = k
            js.append(pad + "}")
            i = j
            continue
        value_if = re.match(r"(?:var )?(\w+)(?::[^=]+)? :?= if \((.*)\):$", t)
        if value_if:
            # `X := if (C):` with one value per branch, `else if` chains included
            code, c, j = f"{pad}let {value_if.group(1)} = ", value_if.group(2), nxt
            while True:
                code += f"({cond(c)}) ? {expr(lines[j][1])} : "
                other = re.match(r"else if \((.*)\):$", lines[j + 1][1])
                if not other:
                    break
                c, j = other.group(1), j + 2
            assert lines[j + 1] == (ind, "else:"), t
            js.append(code + expr(lines[j + 2][1]) + ";")
            i = j + 3
            continue
        value_case = re.match(r"(?:var )?(\w+)(?::[^=]+)? :?= case \((.*)\):$", t)
        if value_case:
            # `X := case (Y):` with one value per arm
            code, j = f"{pad}let {value_case.group(1)} = ", nxt
            while j < len(lines) and lines[j][0] > ind:
                label, arm = (x.strip() for x in lines[j][1].split("=>", 1))
                if not arm:
                    j, arm = j + 1, lines[j + 1][1]
                value = expr(arm)
                code += value if label == "_" else f"{expr(value_case.group(2))} === {expr(label)} ? {value} : "
                j += 1
            js.append(code + ";")
            i = j
            continue
        each = re.match(r"for \((\w+) : (.+)\):$", t)
        if each:
            name, (source, *filters) = each.group(1), split_top(each.group(2))
            body, i = block(lines, nxt, ind, False)
            if filters:
                body = [f"{pad}  if (!({cond(', '.join(filters))})) continue;"] + body
            js += [f"{pad}for (const {name} of {expr(source)}) {{"] + body + [pad + "}"]
            continue
        loop = re.match(r"for \((\w+) := (.+)\.\.(.+)\):$", t)
        branch = re.match(r"(else if|if) \((.*)\):$", t)
        if loop:
            v, a, b = loop.groups()
            head = f"for (let {v} = {expr(a)}; {v} <= {expr(b)}; {v}++) {{"
        elif branch:
            head = f"{branch.group(1)} ({cond(branch.group(2))}) {{"
        elif t == "else:":
            head = "else {"
        else:
            head = None
        if head:
            body, i = block(lines, nxt, ind, False)
            js += [pad + head] + body + [pad + "}"]
            continue
        m = re.match(r"set (\w+) ([-+*/]?=) (.*)$", t)
        d = re.match(r"(?:var )?(\w+)(?::[^=]+)? :?= (.*)$", t)
        if m:
            name, op, val = m.groups()
            js.append(f"{pad}{name}.push(...{expr(val)});" if val.startswith("array{") and op == "+="
                      else f"{pad}{name} {op} {expr(val)};")
        elif d:
            js.append(f"{pad}let {d.group(1)} = {expr(d.group(2))};")
        else:
            last = nxt >= len(lines) or lines[nxt][0] <= indent
            e = expr(t)
            js.append(f"{pad}return ({e});" if returns and last else f"{pad}{e};")
        i = nxt
    return js, i


def section(start, end):
    return SRC[SRC.index(start):SRC.index(end)]


builder = logical_lines(section("alpine_stage_builder := class:", "ResolveThemeForArchetype<public>("))
fields, methods, i = [], [], 1
while i < len(builder) and builder[i][0] > 0:
    ind, t = builder[i]
    sig = re.match(r"(\w+)\((.*)\)<transacts>:(\w+) =$", t)
    if sig:
        body, j = block(builder, i + 1, ind, sig.group(3) != "void")
        if sig.group(1) not in HANDWRITTEN:
            params = ", ".join(p.split(":")[0].strip() for p in split_top(sig.group(2)))
            methods.append((sig.group(1), params, body))
        i = j
    else:
        fields.append(re.match(r"(?:var )?(\w+)", t).group(1))
        i += 1

names = [m[0] for m in methods] + sorted(HANDWRITTEN)


def qualify(line):
    """Adds `this.` to fields and methods, leaving object keys and strings alone."""
    pieces = re.split(r"(`[^`]*`)", line)
    rx = r"(?<![\w.$])(" + "|".join(fields + names) + r")\b(?!:)"
    return "".join(p if p.startswith("`") else re.sub(rx, r"this.\1", p) for p in pieces)


gen = logical_lines(SRC[SRC.index("GenerateAlpineTrackWithMode<public>("):])
gen_body, _ = block(gen, 1, 0, True)
theme = logical_lines(section("ResolveThemeForArchetype<public>(", "# Selects stage archetype"))
par = logical_lines(section("ComputeStageParTime<public>(", "# Generates a deterministic modular"))

surface = {}
for _, t in theme:
    m = re.match(r'\(track_archetype\.(\w+), "([^"]+)", track_surface_type\.(\w+), "([^"]+)"\)', t)
    if m:
        surface.setdefault(m.group(1), []).append([m.group(2), m.group(3), m.group(4)])
par_rows, key = {}, None
for _, t in par[2:]:
    if t.endswith("=>"):
        key = t[:-2].strip().split(".")[-1]
    else:
        n = re.findall(r"\d+\.\d+", t)
        par_rows[key] = [float(x) for x in n]

# Spanish text -> message name, and message name -> English source text.
MESSAGES = dict(re.findall(r'^(\w+)<[^=]*:message = "([^"]*)"', LOC, re.M))
english = {es: MESSAGES[name] for es, name in re.findall(r'"([^"]+)" => (C_\w+)', LOC)}

PRELUDE = """// AUTO-GENERATED by tools/verse_to_js.py from verse/AlpineMX/spline_math.verse. Do not edit.
// Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona · MIT License
const Mod = (a, b) => ((a % b) + b) % b;
const Floor = Math.floor, Abs = Math.abs;
const Sin = Math.sin, Cos = Math.cos, Sqrt = Math.sqrt, PiFloat = Math.PI;
const ArcTan = (y, x) => (x === undefined ? Math.atan(y) : Math.atan2(y, x));
const Quotient = (a, b) => Math.trunc(a / b);
const IntToFloat = (v) => v;
const ClampFloat = (v, a, b) => (v < a ? a : v > b ? b : v);
const LerpFloat = (a, b, t) => a + (b - a) * t;
const ComputeYawFromHorizontalDir = (d) => Math.atan2(d.Left, d.Forward);
const VectorDistance = (a, b) => Math.hypot(b.Forward - a.Forward, b.Left - a.Left, b.Up - a.Up);
const NormalizeOrForward = (v) => {
  const n = Math.hypot(v.Forward, v.Left, v.Up);
  return n > 0.001 ? { Forward: v.Forward / n, Left: v.Left / n, Up: v.Up / n } : { Forward: 1, Left: 0, Up: 0 };
};
// Same LCG as the game. BigInt keeps the 64-bit integer product exact.
function NextRandomRange(state, min, max) {
  const next = Number((BigInt(state) * 1103515245n + 12345n) % 2147483647n);
  return [next, LerpFloat(min, max, next / 2147483647)];
}
"""

CLASS_HEAD = """class AlpineStageBuilder {
  constructor(init) {
    Object.assign(this, {
      RngState: 17, Points: [], ForkPoints: [], ForkSplitPos: null, HasFork: false, ModularPieces: [],
      Checkpoints: [], Callouts: [], SkiJumpZones: [], VerticalLoops: [], CurF: 700, CurL: 0, CurU: 1500,
      ApproxDist: 0, TrialsMovers: [], MoverDeckWidth: 460, CheckpointIdx: 1, SkiJumpIdx: 1, MaxCheckpointUp: 4100, MaxAbsLeftSeen: 1800,
    }, init);
  }
  RollRange(min, max) {
    const r = NextRandomRange(this.RngState, min, max);
    this.RngState = r[0];
    return r[1];
  }
  RollInt(maxExclusive) {
    return maxExclusive <= 1 ? 0 : ClampFloat(Math.floor(this.RollRange(0, maxExclusive)), 0, maxExclusive - 1);
  }
  RecordLeftExtent(l) { this.MaxAbsLeftSeen = Math.max(this.MaxAbsLeftSeen, Math.abs(l)); }
  AppendPoint(Position, WidthCm, BankRad, Zone) {
    const prev = this.Points[this.Points.length - 1];
    if (prev) this.ApproxDist += VectorDistance(prev.Position, Position);
    this.CurF = Position.Forward; this.CurL = Position.Left; this.CurU = Position.Up;
    this.RecordLeftExtent(Position.Left);
    this.Points.push({ Position, WidthCm, BankRad, Zone });
  }
"""

import json

# Module constants the generator reads (showcase track seed and the like).
CONSTANTS = re.findall(r"^(\w+)<public>:(?:int|float) = (-?[\d.]+)$", SRC, re.M)

js = [PRELUDE] + [f"const {name} = {value};" for name, value in CONSTANTS if name != "ArchetypeCount"] + [CLASS_HEAD]
for name, params, body in methods:
    js.append(f"  {name}({params}) {{\n" + "\n".join(qualify(b) for b in body) + "\n  }")
js.append("}\n")
js.append("const THEMES = " + json.dumps(surface, ensure_ascii=False) + ";")
js.append("const PAR = " + json.dumps(par_rows) + ";")
js.append("""function ResolveThemeForArchetype(arch, level) {
  const rows = THEMES[arch] || THEMES.AlpineRidge;
  const row = arch === "WhoopsCanyon" ? rows[level % 2 === 0 ? 0 : 1] : arch === "AlpineRidge" ? rows[level >= 9 ? 0 : 1] : rows[0];
  return [arch, ...row];
}
const ARCHETYPES = ["AlpineRidge", "SkiJumping", "AlpineTrials", "AlpineGrandPrix", "GlacierDescent", "MountainPass", "SkyBridges", "WhoopsCanyon", "AlpineForest"];
const ResolveStageTheme = (seed, level) => ResolveThemeForArchetype(ARCHETYPES[Mod(level - 1, ArchetypeCount)], level);
const ArchetypeCount = ARCHETYPES.length;
const GetArchetypeIndex = (arch) => ARCHETYPES.indexOf(arch);
// Cups: Vertigo, Glacier and Extreme (1..3) are harder and narrower. Mirrors the two Verse functions.
const GetTrackLevelFactor = (cup, level) => ClampFloat((level - 1 + (cup >= 1 && cup <= 3 ? cup : 0)) * 0.22, 0, 1);
const GetCupWidthScale = (cup, arch) => (arch === "AlpineTrials" || arch === "AlpineGrandPrix" ? 1 : [1, 0.97, 0.94, 0.9][cup] || 1);
function ComputeStageParTime(arch, length) {
  const p = PAR[arch] || PAR._;
  return ClampFloat(length / p[0], p[1], p[2]);
}""")
body = "\n".join(gen_body)
body = re.sub(r"\bBuilder = \{", "Builder = new AlpineStageBuilder({", body)
body = re.sub(r"(new AlpineStageBuilder\(\{.*\});", r"\1);", body)
js.append("function GenerateAlpineTrackWithMode(Seed, DifficultyLevel, LockArchetype, ForcedArchetype, CupIdx = 0) {\n" + body + "\n}")
js.append("const CALLOUTS_EN = " + json.dumps(english, ensure_ascii=False) + ";")
js.append("window.AlpineTrack = { generate: GenerateAlpineTrackWithMode, ARCHETYPES, CALLOUTS_EN };\n")
# Names bound inside conditions (`if (M := Mod[...])`) are declared once for the whole file.
text = "\n".join(js).replace("const Floor =", f"let {', '.join(sorted(BINDINGS))};\nconst Floor =", 1)
OUT.write_text("(() => {\n" + text + "})();\n", encoding="utf-8", newline="\n")
print(f"{OUT.relative_to(ROOT)}: {len(methods)} builder methods, {len(english)} callouts")

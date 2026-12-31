"""Minimal helpers to edit Godot 4 text scenes (.tscn) from scripts.

Only what the restructure needs: split into sections, remove node subtrees and their connections,
drop unreferenced ext/sub resources, recompute load_steps.
"""
import re

HEADER_RE = re.compile(r'^\[(\w+)(.*)\]\s*$')


def split_sections(text):
    """Returns a list of [header_line, body_lines] (the file header is the first section)."""
    sections = []
    for line in text.splitlines(keepends=True):
        if HEADER_RE.match(line.strip()) and not line.startswith((' ', '\t')):
            sections.append([line, []])
        else:
            if not sections:
                sections.append(["", []])
            sections[-1][1].append(line)
    return sections


def join_sections(sections):
    return "".join(h + "".join(b) for h, b in sections)


def attr(header, name):
    m = re.search(r'\b%s="([^"]*)"' % re.escape(name), header)
    return m.group(1) if m else None


def node_path(header):
    name = attr(header, "name")
    parent = attr(header, "parent")
    if parent is None:
        return "."
    return name if parent == "." else parent + "/" + name


def remove_nodes(text, paths):
    """Remove node sections whose path equals or is below any of `paths` (relative to root, e.g. 'A/B')."""
    sections = split_sections(text)
    out = []
    removed = set()

    def under(p):
        return any(p == r or p.startswith(r + "/") for r in paths)

    for h, b in sections:
        kind = HEADER_RE.match(h.strip()).group(1) if h.strip() else None
        if kind == "node" and under(node_path(h)):
            removed.add(node_path(h))
            continue
        if kind == "connection":
            frm, to = attr(h, "from"), attr(h, "to")
            if (frm and frm != "." and under(frm)) or (to and to != "." and under(to)):
                continue
        out.append([h, b])
    return join_sections(out), removed


def set_property(text, path, prop, value):
    """Set (or add) `prop = value` on the node at `path`. value is raw tscn text."""
    sections = split_sections(text)
    for sec in sections:
        h = sec[0]
        if h.startswith("[node") and node_path(h) == path:
            body = [l for l in sec[1] if not l.startswith(prop + " = ")]
            # insert before trailing blank lines
            idx = len(body)
            while idx > 0 and body[idx - 1].strip() == "":
                idx -= 1
            body.insert(idx, "%s = %s\n" % (prop, value))
            sec[1] = body
            return join_sections(sections)
    raise KeyError(path)


def remove_property(text, path, prop):
    sections = split_sections(text)
    for sec in sections:
        if sec[0].startswith("[node") and node_path(sec[0]) == path:
            sec[1] = [l for l in sec[1] if not l.startswith(prop + " = ")]
    return join_sections(sections)


def prune_resources(text):
    """Drop ext_resource/sub_resource sections that are no longer referenced; fix load_steps."""
    changed = True
    while changed:
        changed = False
        sections = split_sections(text)
        body_text = text
        out = []
        for h, b in sections:
            m = HEADER_RE.match(h.strip()) if h.strip() else None
            kind = m.group(1) if m else None
            if kind in ("ext_resource", "sub_resource"):
                rid = attr(h, "id")
                ref = ('ExtResource("%s")' if kind == "ext_resource" else 'SubResource("%s")') % rid
                if ref not in body_text:
                    changed = True
                    continue
            out.append([h, b])
        text = join_sections(out)
    sections = split_sections(text)
    n = sum(1 for h, _ in sections if h.startswith("[ext_resource") or h.startswith("[sub_resource"))
    text = re.sub(r'load_steps=\d+', 'load_steps=%d' % (n + 1), text, count=1)
    if n == 0:
        text = re.sub(r' load_steps=\d+', '', text, count=1)
    return text


def replace_ext_resource_path(text, old_path, new_path, new_type=None):
    def repl(m):
        line = m.group(0).replace('path="%s"' % old_path, 'path="%s"' % new_path)
        line = re.sub(r' uid="[^"]*"', '', line)
        if new_type:
            line = re.sub(r'type="[^"]*"', 'type="%s"' % new_type, line)
        return line
    return re.sub(r'^\[ext_resource [^\n]*path="%s"[^\n]*\]$' % re.escape(old_path), repl, text, flags=re.M)


def add_ext_resource(text, res_type, path, rid):
    line = '[ext_resource type="%s" path="%s" id="%s"]\n' % (res_type, path, rid)
    # after the last ext_resource (or after the header)
    lines = text.splitlines(keepends=True)
    idx = max([i for i, l in enumerate(lines) if l.startswith("[ext_resource")], default=0)
    lines.insert(idx + 1, line)
    return "".join(lines)


def append_sections(text, raw):
    """Append raw tscn text (nodes/sub resources must be placed correctly by caller)."""
    if not text.endswith("\n"):
        text += "\n"
    return text + "\n" + raw.strip("\n") + "\n"


def insert_before_first_node(text, raw):
    idx = text.find("\n[node ")
    return text[:idx + 1] + raw.strip("\n") + "\n\n" + text[idx + 1:]

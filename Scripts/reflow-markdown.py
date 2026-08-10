import re, sys, pathlib

ITEM = re.compile(r'^(\s*)([-*+]|\d+\.)\s+')

def reflow(text: str) -> str:
    out, fenced = [], False
    block: list[str] = []

    def flush():
        if not block:
            return
        first = block[0]
        # Tables, headings and rules stay exactly as written.
        if first.lstrip().startswith(('|', '#')) or re.match(r'^\s*(-{3,}|={3,})\s*$', first):
            out.extend(block)
        elif first.lstrip().startswith('>'):
            body = ' '.join(line.lstrip().lstrip('>').strip() for line in block)
            out.append('> ' + body)
        elif ITEM.match(first) or any(ITEM.match(line) for line in block[1:]):
            # Join each item's continuation lines onto the item.
            items: list[str] = []
            for line in block:
                # A lead-in line before the first bullet (e.g. "**Layout**") stands on its own.
                if ITEM.match(line):
                    items.append(line.rstrip())
                elif items:
                    items[-1] += ' ' + line.strip()
                else:
                    items.append(line.rstrip())
            out.extend(items)
        else:
            out.append(' '.join(line.strip() for line in block))
        block.clear()

    for line in text.split('\n'):
        if line.lstrip().startswith('```'):
            flush()
            fenced = not fenced
            out.append(line)
            continue
        if fenced:
            out.append(line)
            continue
        if line.strip() == '':
            flush()
            out.append('')
        else:
            block.append(line)
    flush()
    return '\n'.join(out)

for path in sys.argv[1:]:
    p = pathlib.Path(path)
    before = p.read_text()
    after = reflow(before)
    p.write_text(after)
    print(f"{path}: {len(before.splitlines())} -> {len(after.splitlines())} lines")

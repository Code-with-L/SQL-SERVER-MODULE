import sys
from pypdf import PdfReader

src, dst = sys.argv[1], sys.argv[2]
reader = PdfReader(src)
parts = []
for i, page in enumerate(reader.pages, start=1):
    try:
        text = page.extract_text() or ''
    except Exception as exc:                      # keep going on a bad page
        text = f'[[page {i}: extraction failed: {exc}]]'
    parts.append(text)

out = '\n'.join(parts)
with open(dst, 'w', encoding='utf-8') as fh:
    fh.write(out)

print(f'pages={len(reader.pages)} chars={len(out)} -> {dst}')

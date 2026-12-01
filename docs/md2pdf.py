"""Render one of the docs/*.md reports to a PDF, via headless Chrome."""

import html
import pathlib
import subprocess
import sys

import markdown

CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

CSS = """
@page { size: A4; margin: 18mm 16mm; }
body {
  font: 10.5pt/1.5 "Charter", "Georgia", serif;
  color: #1a1a1f;
  margin: 0;
}
h1 { font-size: 20pt; line-height: 1.2; margin: 0 0 4pt; letter-spacing: -0.2pt; }
h2 {
  font-size: 13pt;
  margin: 20pt 0 6pt;
  padding-top: 6pt;
  border-top: 1px solid #d8d8e0;
  break-after: avoid;
}
h3 { font-size: 11pt; margin: 13pt 0 4pt; break-after: avoid; }
h1 + p { color: #55555f; }
p, li { orphans: 2; widows: 2; }
ul, ol { padding-left: 16pt; }
li { margin: 2pt 0; }
code {
  font: 9pt/1.4 "SF Mono", "Menlo", monospace;
  background: #f2f2f6;
  padding: 0.5pt 2.5pt;
  border-radius: 2pt;
}
table {
  border-collapse: collapse;
  width: 100%;
  margin: 8pt 0;
  font-size: 9pt;
  break-inside: avoid;
}
th, td {
  border: 1px solid #d8d8e0;
  padding: 4pt 6pt;
  text-align: left;
  vertical-align: top;
}
th { background: #f2f2f6; font-weight: 600; }
hr { border: 0; border-top: 1px solid #d8d8e0; margin: 16pt 0; }
strong { font-weight: 600; }
"""


def render(src: pathlib.Path, out: pathlib.Path) -> None:
    body = markdown.markdown(
        src.read_text(),
        extensions=["tables", "sane_lists", "attr_list"],
    )
    title = html.escape(src.stem)
    page = (
        f"<!DOCTYPE html><html><head><meta charset='utf-8'>"
        f"<title>{title}</title><style>{CSS}</style></head>"
        f"<body>{body}</body></html>"
    )
    out = out.resolve()
    tmp = out.with_suffix(".html")
    tmp.write_text(page)
    subprocess.run(
        [
            CHROME,
            "--headless",
            "--disable-gpu",
            "--no-pdf-header-footer",
            f"--print-to-pdf={out}",
            tmp.as_uri(),
        ],
        check=True,
        capture_output=True,
    )
    tmp.unlink()
    print(f"{out}  ({out.stat().st_size // 1024} KB)")


if __name__ == "__main__":
    render(pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]))

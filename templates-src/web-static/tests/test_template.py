from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

class PageParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids = set()
        self.assets = []

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if "id" in attrs:
            self.ids.add(attrs["id"])
        if tag == "script":
            self.assets.append(attrs.get("src"))
        if tag == "link" and attrs.get("rel") == "stylesheet":
            self.assets.append(attrs.get("href"))

def test_html_has_required_elements_and_assets():
    parser = PageParser()
    parser.feed((ROOT / "index.html").read_text())
    assert {"msg", "btn"} <= parser.ids
    assert "script.js" in parser.assets
    assert "style.css" in parser.assets

def test_script_updates_message_after_click():
    script = (ROOT / "script.js").read_text()
    assert 'getElementById("btn")' in script
    assert 'getElementById("msg")' in script
    assert "Clicked" in script

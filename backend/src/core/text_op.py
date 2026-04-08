# core/utils/text.py
import re

def remove_emoji(text):
    return re.sub(r"[^\w\s,.!?-]", "", text)

def sanitize(text):
    return text.strip().replace("<", "&lt;").replace(">", "&gt;")


# core/utils/text.py
import re
import html

def remove_html(text):
    return re.sub(r"<[^>]*>", "", text)

def compress_spaces(text):
    return re.sub(r"\s+", " ", text).strip()

def title_case(text):
    return text.title()

def safe_html(text):
    return html.escape(text)

import re
import sys

from pptx import Presentation
from pptx.util import Emu

deck = Presentation(sys.argv[1])
banned = sys.argv[2:]
width, height = deck.slide_width, deck.slide_height
problems = []
spoken_words = 0
with_notes = 0


def walk(shapes):
    for shape in shapes:
        yield shape
        if shape.shape_type == 6:
            yield from walk(shape.shapes)


for number, slide in enumerate(deck.slides, 1):
    title = slide.shapes.title
    if title is None or not title.text_frame.text.strip():
        problems.append(f"slide {number}: no title")
    notes = slide.notes_slide.notes_text_frame.text if slide.has_notes_slide else ""
    with_notes += bool(notes.strip())
    spoken = "\n\n".join(
        block for block in notes.split("\n\n")
        if not block.startswith(("YOURS TO FILL", "If someone asks", "Running it", "Clicks"))
    )
    spoken_words += len(re.findall(r"\S+", spoken))
    everything = notes
    for shape in slide.shapes:
        if shape.left < 0 or shape.top < 0 or shape.left + shape.width > width or shape.top + shape.height > height:
            problems.append(f"slide {number}: {shape.name} outside the slide")
        if shape.shape_type == 6 and not len(shape.shapes):
            problems.append(f"slide {number}: empty group")
    for shape in walk(slide.shapes):
        if shape.shape_type == 13 and not shape._element.nvPicPr.cNvPr.get("descr"):
            problems.append(f"slide {number}: picture without alt text")
        if shape.has_text_frame:
            everything += " " + shape.text_frame.text
            for paragraph in shape.text_frame.paragraphs:
                for run in paragraph.runs:
                    if run.font.size is not None and run.font.size < Emu(152400):
                        problems.append(f"slide {number}: {run.font.size.pt} pt text '{run.text[:30]}'")
    for word in banned:
        if word.lower() in everything.lower():
            problems.append(f"slide {number}: mentions '{word}'")
print(f"{len(deck.slides)} slides, {with_notes} with notes, {spoken_words} spoken words, "
      f"about {spoken_words / 130:.0f} minutes at 130 words a minute")
print("\n".join(problems) if problems else "no problems found")

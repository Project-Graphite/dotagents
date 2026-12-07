import sys

from pptx import Presentation


def walk(shapes):
    for shape in shapes:
        if shape.shape_type == 6:
            yield from walk(shape.shapes)
        else:
            yield shape


def describe(path):
    slides = []
    for slide in Presentation(path).slides:
        shapes = []
        for shape in walk(slide.shapes):
            runs = []
            if shape.has_text_frame:
                for paragraph in shape.text_frame.paragraphs:
                    for run in paragraph.runs:
                        color = run.font.color.theme_color if run.font.color and run.font.color.type else None
                        runs.append((run.text, run.font.size.pt if run.font.size else None, str(color), run.font.name))
            shapes.append((int(shape.shape_type or 0), round(shape.left / 914400, 2), round(shape.top / 914400, 2),
                           round(shape.width / 914400, 2), round(shape.height / 914400, 2), tuple(runs)))
        title = slide.shapes.title.text_frame.text if slide.shapes.title is not None else ""
        notes = slide.notes_slide.notes_text_frame.text if slide.has_notes_slide else ""
        timing = slide._element.find("{http://schemas.openxmlformats.org/presentationml/2006/main}timing") is not None
        slides.append({"title": title, "shapes": shapes, "notes": notes, "timing": timing})
    return slides


mine, his = describe(sys.argv[1]), describe(sys.argv[2])
print(f"fresh build {len(mine)} slides, saved file {len(his)} slides")
my_titles, his_titles = [slide["title"] for slide in mine], [slide["title"] for slide in his]
for title in my_titles:
    if title not in his_titles:
        print(f"REMOVED OR RETITLED: fresh slide {my_titles.index(title) + 1} '{title}'")
for number, slide in enumerate(his, 1):
    if slide["title"] not in my_titles:
        print(f"NEW OR RETITLED: saved slide {number} '{slide['title']}'")
print("saved order:", [my_titles.index(title) + 1 if title in my_titles else "?" for title in his_titles])
for number, slide in enumerate(his, 1):
    if slide["title"] in my_titles:
        match = mine[my_titles.index(slide["title"])]
    elif number <= len(mine):
        match = mine[number - 1]
    else:
        continue
    if slide["notes"] != match["notes"]:
        print(f"slide {number}: notes differ")
    if slide["timing"] != match["timing"]:
        print(f"slide {number}: animation {'added' if slide['timing'] else 'removed'}")
    for shape in match["shapes"]:
        if shape not in slide["shapes"]:
            print(f"slide {number} - {shape}")
    for shape in slide["shapes"]:
        if shape not in match["shapes"]:
            print(f"slide {number} + {shape}")

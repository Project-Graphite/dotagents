import sys
from pathlib import Path

from pptx import Presentation
from pptx.opc.constants import RELATIONSHIP_TYPE

source, output, title, author = sys.argv[1:5]
deck = Presentation(source)
for slide in deck.slides:
    for relationship in list(slide.part.rels.values()):
        if relationship.reltype == RELATIONSHIP_TYPE.NOTES_SLIDE:
            slide.part.drop_rel(relationship.rId)
deck.core_properties.title = title
deck.core_properties.author = author
deck.core_properties.last_modified_by = author
Path(output).parent.mkdir(parents=True, exist_ok=True)
deck.save(output)
left = sum(slide.has_notes_slide for slide in Presentation(output).slides)
print(f"saved {output} ({len(deck.slides)} slides, {left} with notes)")

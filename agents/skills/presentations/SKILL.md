---
name: presentations
description: "Rules and commands for building a talk and its slide deck with python-pptx: what the story must do, how slides lead into each other, keeping the user's own words and PowerPoint edits, and the scripts that build, render, diff and check a deck. Use whenever the user asks to create, revise, restyle or rebuild a presentation, deck, slides or a talk, even if the skill isn't named."
---

# presentations

Sections 1 to 4 are the user's rules for a talk; rewrite them as the user's preferences become
clear, in their words where they are short. Section 5 is a method that works and can change.

## 1. What the talk must be

- A story told by a person, not a showcase. For each thing in it, tell the reason, the idea, the
  challenges and what was learned, not just what the thing is.
- Fewer numbers, more people. Keep a number only when it is the punchline of its story, and never
  repeat it.
- Include what was let go and what was never built, with the lesson.
- Remove slides that duplicate information or would not matter to the audience.
- When the user gives a source they like, read all of it and use it: exact quotes, the author's
  name on the slide.
- Twenty to thirty minutes unless the user says otherwise. Say when additions push it past that.

## 2. Never put words in the user's mouth

- Records hold what happened and when, almost never why. Do not infer the user's reasons or
  feelings and print them as theirs. Ask: one question per item, three or four guessed options, and
  room to type their own.
- If the user does not remember something, the slide can say so.
- Every line that is still a guess is flagged in the speaker notes, in a block starting
  `YOURS TO FILL`.
- Explanations of jargon go in the speaker notes, not on a slide.

## 3. Shape of the deck

- First slide: a title page with the talk's title.
- Every slide leads into the next, without sudden jumps. Each slide's spoken notes end on a line
  that opens the next slide.
- Near the end: what was learned, the close with the ask, then thanks and questions.
- Every slide carries speaker notes written in the user's voice.

## 4. Look

- One palette, defined once as theme colours, so the whole look changes in one place. Record the
  user's palette and fonts here once chosen: background, panels, text, muted text, lines and one
  accent.
- Current screenshots of the real thing, captured fresh, with alt text.
- Everything on the slides is brought up to the date the user names (numbers, timelines,
  versions).

## 5. Method and commands

One Python script builds the deck with python-pptx, and one HTML file holds the script of the talk;
the notes on each slide are read from the HTML by its `<h3>Slide N. ...</h3>` headings. Keep the
deck, its script and images in `.agents/.Presentations/YYYY-MM-DD-topic` at the workspace root,
with images in `.images`.

- A new rule applies to every slide, not only the ones the user pointed at, and every slide is
  rendered and read before saying the deck is done.
- The user may edit the deck in PowerPoint. Before every rebuild, compare their saved file with a
  fresh build and carry their edits into the source. Never overwrite them; say what was found.
- While PowerPoint has the file open it is locked. Build to a scratch copy, check that, and ask the
  user to close it.

Build the deck, or a scratch copy when a path is given:

```powershell
python "<deck folder>\build_deck.py"
python "<deck folder>\build_deck.py" "<scratch folder>\check.pptx"
```

Render every slide to a PNG through PowerPoint (needs PowerPoint and `pdftoppm` from Poppler):

```powershell
& "$HOME\.agents\skills\presentations\render_deck.ps1" -Deck "<pptx>" -OutDir "<folder>"
```

See whether PowerPoint has the deck open (a lock file sits beside it):

```powershell
Test-Path "<deck folder>\~`$<deck name>.pptx"
```

Find the edits the user made in PowerPoint, by comparing their saved file with a fresh build:

```powershell
python "$HOME\.agents\skills\presentations\compare_decks.py" "<fresh build.pptx>" "<saved.pptx>"
```

Check a deck: every slide has a title and notes, every picture has alt text, nothing sits outside
the slide, no text is under 12 pt, and an estimate of the talk's length. Any words after the path
must not appear on a slide or in its notes:

```powershell
python "$HOME\.agents\skills\presentations\check_deck.py" "<pptx>" [word ...]
```

Make the copy to share, without speaker notes:

```powershell
python "$HOME\.agents\skills\presentations\share_deck.py" "<pptx>" "<output.pptx>" "<title>" "<author>"
```

Hand the visual design to another agent through the `delegate` skill, for example Antigravity:

```powershell
pwsh -NoProfile -File "$HOME\.agents\skills\delegate\Invoke-Agent.ps1" -Agent antigravity -AllowEdits -PromptFile "<prompt file>" -WorkingDirectory "<workspace root>"
```

- Run it from the workspace root. It can read files anywhere, but it writes only inside its working
  directory, and a write outside it ends the job with no answer.
- It cannot run commands. Give it renders of the current slides, build and render what it writes,
  and send the defects back to the same session with `-ResumeSessionId`.
- Fix the words, the slide order and the palette in the brief, and check afterwards that it changed
  only the deck script.

Scripts do not catch overlaps, orphaned words or text hidden behind a shape; read the renders.

---
name: find-my-artifacts
description: Display tracked Google Docs, Sheets, and Slides artifacts
---

<!-- CUSTOMIZE: Replace all {DOC_URL_N} placeholders with your actual Google Doc/Sheet/Slide URLs -->
<!-- CUSTOMIZE: Replace artifact titles with your own document names -->

**Routing:** Check `$ARGUMENTS` to determine the mode:
- `$ARGUMENTS` is empty or matches an artifact name → **Browse mode**: Display the artifacts table grouped by type (Docs, Sheets, Slides). If $ARGUMENTS matches an artifact name, jump directly to it.
- `$ARGUMENTS` contains `save` → **Save mode**: Capture a Google Workspace artifact from the conversation as a tracked entry. Follow the [Save Mode](#save-mode) instructions below.

Here are the known artifacts:

## Tracked Artifacts

### Google Docs

1. **Example PRD Document**
   {DOC_URL_1}

2. **Example Analysis Document**
   {DOC_URL_2}

3. **Example Migration Tracker**
   {DOC_URL_3}

### Google Sheets

4. **Example Data Spreadsheet**
   {SHEET_URL_1}

5. **Active Sprint Tickets**
   {SHEET_URL_2}

### Google Slides

6. **Example Presentation**
   {SLIDES_URL_1}

---

Display these artifacts to the user in a formatted table grouped by type (Docs, Sheets, Slides). If the user asks about a specific artifact, use the universal-doc tools to read or fetch it.

## Save Mode

When `$ARGUMENTS` contains `save`, follow these steps to capture a new artifact from the conversation.

### Step 1: Find the Artifact

Review the conversation for Google Docs, Sheets, or Slides URLs or references. Look for:
- `docs.google.com/document/...`
- `docs.google.com/spreadsheets/...`
- `docs.google.com/presentation/...`
- Any `create_document`, `update_document`, or `read_document` tool calls that produced or referenced a document

If no artifact is found in the conversation, tell the user: "No Google Workspace artifact found in this conversation. Create or reference a Doc/Sheet/Slides first, then use `/find-my-artifacts save` to track it." Then stop.

### Step 2: Extract Details

From the conversation, extract:
- **Document title/name**
- **URL** (full Google Docs/Sheets/Slides URL)
- **Type** (Google Docs, Google Sheets, or Google Slides)

### Step 3: Confirm with the User

Show the extracted artifact and ask the user to confirm before adding:
```
Title: [name]
URL: [url]
Type: [type]
```

### Step 4: Update SKILL.md

Add the new artifact entry to the appropriate section (Google Docs, Google Sheets, or Google Slides) in this file, incrementing the number:
```
N. **[Title]**
   [URL]
```

### Step 5: Confirm

Tell the user: "Artifact added to the tracked list under [type]."

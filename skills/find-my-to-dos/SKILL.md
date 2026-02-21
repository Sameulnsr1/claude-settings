---
name: find-my-to-dos
description: Pull latest status updates from weekly status docs to build a to-do list
disable-model-invocation: true
allowed-tools:
  - mcp__universal-doc__read_document
  - mcp__universal-doc__get_document
  - mcp__confluence__get_page_content
---

<!-- CUSTOMIZE: Replace all document URLs with your actual weekly status doc URLs -->
<!-- CUSTOMIZE: Replace {YOUR_NAME} with your name for the status doc lookup -->
<!-- CUSTOMIZE: Adjust the response order to match your workflow priorities -->

# Find My To-Dos

I have these weekly status docs:

- {STATUS_DOC_LABEL_1}: {STATUS_DOC_URL_1}
- {STATUS_DOC_LABEL_2}: {STATUS_DOC_URL_2}
- {STATUS_DOC_LABEL_3}: {STATUS_DOC_URL_3}
- Overall Status: {STATUS_DOC_URL_4}

Provide me only the last updated status for each of them as they give me a broad idea of my To-Do List. For the overall status doc, look at the Plans and Progress section only for {YOUR_NAME} for the last date available. Usually around the top of the document.

The order when responding is:
1. Overall Status
2. {STATUS_DOC_LABEL_1}
3. {STATUS_DOC_LABEL_2}
4. {STATUS_DOC_LABEL_3}

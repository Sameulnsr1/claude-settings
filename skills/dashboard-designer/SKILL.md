---
name: dashboard-designer
description: Framework, principles, and best practices for designing effective data dashboards, synthesized from 12 foundational data visualization books
allowed-tools:
  - mcp__universal-doc__create_document
  - mcp__universal-doc__read_document
  - mcp__universal-doc__update_document
  - mcp__figma-desktop__get_design_context
  - mcp__figma-desktop__get_metadata
  - mcp__figma-desktop__get_screenshot
---

# Dashboard Designer

A comprehensive framework for designing effective, insight-driven dashboards. Synthesized from 12 foundational data visualization books recommended by Tableau.

When the user invokes this skill, apply the framework below to evaluate, critique, or create dashboard designs. If $ARGUMENTS is provided, match it to the relevant section (e.g., "chart selection", "layout", "color").

## Source Bibliography

| # | Book | Author(s) | Core Contribution |
|---|------|-----------|-------------------|
| 1 | Information Dashboard Design | Stephen Few | At-a-glance monitoring, eliminating dashboard clutter |
| 2 | Beautiful Visualization | Julie Steele, Noah Iliinsky | Expert approaches, storytelling, color communication |
| 3 | The Accidental Analyst | Eileen & Stephen McDaniel | Step-by-step analytical framework |
| 4 | The Functional Art | Alberto Cairo | Balancing aesthetics with function |
| 5 | The Visual Display of Quantitative Information | Edward R. Tufte | Data-ink ratio, graphical integrity, small multiples |
| 6 | Cartographies of Time | Daniel Rosenberg, Anthony Grafton | Temporal visualization, historical context |
| 7 | Information Graphics | Sandra Rendgen, Julius Wiedemann | Cross-domain reference examples |
| 8 | Visual Thinking for Design | Colin Ware | Cognitive perception, pre-attentive processing |
| 9 | Storytelling with Data | Cole Nussbaumer Knaflic | Message crafting, directing attention, decluttering |
| 10 | Knowledge is Beautiful | David McCandless | Pattern revelation, making complexity accessible |
| 11 | Visualize This | Nathan Yau | Practical implementation, statistics to stories |
| 12 | The Big Book of Dashboards | Steve Wexler, Jeffrey Shaffer, Andy Cotgreave | Real-world examples, context-specific design |

---

## The Dashboard Design Framework

Follow these 8 phases sequentially when designing any dashboard.

### Phase 1: Purpose & Audience Definition

_Sources: Few (Information Dashboard Design), Knaflic (Storytelling with Data), Wexler et al. (Big Book of Dashboards)_

Before any design work, answer these questions:

1. **Who is the audience?** Executive, analyst, operator, or mixed?
2. **What decisions will this dashboard support?** Name specific decisions.
3. **What is the monitoring cadence?** Real-time, daily, weekly, ad-hoc?
4. **What is the delivery context?** Desktop, mobile, projected in meetings, embedded in a tool?

**Few's Dashboard Types:**
| Type | Purpose | Refresh | Example |
|------|---------|---------|---------|
| Strategic | Track KPIs against goals | Weekly/Monthly | Executive scorecard |
| Analytical | Explore data, find patterns | On-demand | Marketing deep-dive |
| Operational | Monitor real-time activity | Real-time/Hourly | Pipeline health |

**Rules:**
- A dashboard should serve ONE primary audience and ONE primary purpose
- If you need to serve multiple audiences, create multiple dashboards, not one overloaded view
- Write down the single question the dashboard answers before opening any design tool

### Phase 2: Data Preparation & Integrity

_Sources: Steele & Iliinsky (Beautiful Visualization), McDaniel & McDaniel (The Accidental Analyst), Tufte (Visual Display)_

**The Accidental Analyst Framework (McDaniel):**
1. Formulate the question
2. Collect the data
3. Organize the data
4. Visualize the data
5. Communicate the results

**Data integrity checks before designing:**
- Confirm the source of truth for each metric
- Document the calculation method for every derived metric
- Identify known data gaps, latency, or quality issues
- Define the grain (daily? per-user? per-session?) and make it explicit
- Ensure comparisons are apples-to-apples (same time windows, same populations)

**Tufte's Lie Factor:**
```
Lie Factor = (Size of effect shown in graphic) / (Size of effect in data)
```
A lie factor of 1.0 is truthful. Anything above 1.05 or below 0.95 distorts the data. Never truncate axes, distort proportions, or use 3D effects that misrepresent values.

### Phase 3: Information Architecture & Layout

_Sources: Few (Information Dashboard Design), Wexler et al. (Big Book of Dashboards), Ware (Visual Thinking for Design)_

**Few's Layout Principles:**
- Place the most important information in the **top-left quadrant** (F-pattern / Z-pattern reading)
- Group related metrics together spatially
- Use a **consistent grid** — avoid scattered, unaligned elements
- A dashboard should fit on **a single screen** without scrolling for its primary use case
- Reserve detail for drill-downs, not the primary view

**Information Hierarchy (3 Levels):**

| Level | Content | Visual Treatment |
|-------|---------|-----------------|
| L1: KPIs | 3-6 headline numbers | Large type, prominent position, color-coded status |
| L2: Trends & Comparisons | Charts showing patterns, breakdowns | Medium-sized charts in the main body |
| L3: Detail | Supporting tables, granular data | Lower section or drill-down panels |

**Ware's Pre-attentive Attributes (process in <250ms):**
Use these to draw the eye to what matters:
- Color hue and intensity
- Size and length
- Orientation and shape
- Position and spatial grouping
- Motion (sparingly, for alerts only)

**Layout Templates:**

```
┌─────────────────────────────────────────────┐
│  HEADER: Title, Date Range, Filters         │
├────────┬────────┬────────┬────────┬─────────┤
│  KPI 1 │  KPI 2 │  KPI 3 │  KPI 4 │  KPI 5 │
├────────┴────────┴────────┴────────┴─────────┤
│          PRIMARY CHART (full width)          │
├───────────────────────┬─────────────────────┤
│   SECONDARY CHART A   │  SECONDARY CHART B  │
├───────────────────────┴─────────────────────┤
│            DETAIL TABLE (full width)         │
└─────────────────────────────────────────────┘
```

### Phase 4: Chart Selection

_Sources: Knaflic (Storytelling with Data), Few (Information Dashboard Design), Yau (Visualize This), Cairo (The Functional Art)_

**Knaflic's Chart Selection by Intent:**

| Intent | Recommended | Avoid |
|--------|-------------|-------|
| Compare categories | Horizontal bar | Pie (>5 slices), 3D bars |
| Show trend over time | Line chart | Area chart (overlapping series) |
| Show part-to-whole | Stacked bar, treemap | Pie chart (>5 segments) |
| Show distribution | Histogram, box plot | Bar chart on raw values |
| Show correlation | Scatter plot | Dual-axis line (misleading) |
| Show composition change | Stacked area, 100% stacked bar | Multiple pie charts |
| Show single KPI | Big number + sparkline | Gauge/speedometer |
| Show geographic data | Choropleth, symbol map | 3D globe |
| Show ranking | Ordered horizontal bar | Unordered list |
| Show flow/process | Sankey, funnel | Circular diagrams |

**Cairo's Visualization Wheel:**
Every chart sits on a spectrum between:
- **Abstraction** <-> **Figuration** (abstract shapes vs. pictorial)
- **Functionality** <-> **Decoration** (data-driven vs. aesthetic-driven)
- **Density** <-> **Lightness** (information-dense vs. sparse)
- **Multidimensionality** <-> **Unidimensionality** (many variables vs. few)
- **Originality** <-> **Familiarity** (novel forms vs. standard charts)
- **Novelty** <-> **Redundancy** (new info vs. repeated context)

**For dashboards: favor functionality, familiarity, and appropriate density.**

**Anti-patterns to avoid:**
- Pie charts with more than 5 slices
- Dual Y-axes (use separate charts instead)
- 3D effects on any chart
- Truncated Y-axes without clear indication
- Gauges and speedometers (poor data-ink ratio)
- Decorative icons that encode no data
- Rainbow color palettes on sequential data

### Phase 5: Color, Typography & Visual Encoding

_Sources: Ware (Visual Thinking for Design), Cairo (The Functional Art), Steele & Iliinsky (Beautiful Visualization), Tufte (Visual Display)_

**Color Principles:**

1. **Limit the palette**: Use 5-7 colors maximum in a single dashboard
2. **Color has meaning**: Assign semantic meaning consistently
   - Red = negative/alert/below target
   - Green = positive/on track/above target
   - Gray = neutral/context/benchmark
   - Brand accent = highlight/call to action
3. **Sequential palettes** for ordered data (light to dark of one hue)
4. **Diverging palettes** for data with a meaningful midpoint (two hues from center)
5. **Categorical palettes** for unrelated groups (distinct hues, similar saturation)
6. **Accessibility**: Test with color-blind simulation. Never encode meaning in color alone — pair with shape, pattern, or label

**Tufte's Data-Ink Ratio:**
```
Data-Ink Ratio = (Ink used to display data) / (Total ink used in the graphic)
```
Maximize this ratio. Remove:
- Gridlines (or make very faint)
- Borders around charts
- Background fills
- Redundant legends (label directly)
- Decorative elements that carry no data

**Typography Rules:**
- Use ONE font family (two weights: regular + bold)
- KPI numbers: 20-28px bold
- Chart titles: 14-16px semibold
- Axis labels: 11-12px regular
- Annotations: 11px, muted color
- Never rotate text more than 45 degrees — if labels don't fit, switch to horizontal bar

### Phase 6: Storytelling & Narrative Structure

_Sources: Knaflic (Storytelling with Data), McCandless (Knowledge is Beautiful), Cairo (The Functional Art), Steele & Iliinsky (Beautiful Visualization)_

**Knaflic's Storytelling Framework:**

1. **Context**: What is the situation? What does the audience need to know?
2. **Conflict**: What is the tension? Why should they care?
3. **Resolution**: What action should be taken?

**Apply to dashboards:**
- The **title** should state the insight, not describe the chart (e.g., "Tell Me Lies Leads Engagement by 3x" not "Engagement by Title")
- Use **annotations** to call out anomalies, milestones, and targets
- Provide **benchmarks** and **comparisons** — a number without context is meaningless
- Guide the eye with **strategic use of color** — gray out the background, highlight the signal

**McCandless' Information-is-Beautiful Principles:**
- Look for hidden patterns by combining unexpected datasets
- Simplify complexity without losing accuracy
- Make the reader feel something — surprise, curiosity, urgency
- Every visual should answer "so what?"

**Annotation Guidelines:**
| Element | When to Use |
|---------|-------------|
| Reference line | Targets, averages, benchmarks |
| Callout text | Explain anomalies or events |
| Trend arrow | Indicate direction of change on KPIs |
| Conditional color | Alert when thresholds are breached |
| Comparison period | Show vs. prior period, vs. plan |

### Phase 7: Interactivity & Context Sensitivity

_Sources: Wexler et al. (Big Book of Dashboards), Yau (Visualize This), Rosenberg & Grafton (Cartographies of Time)_

**Shneiderman's Visual Information Seeking Mantra:**
> Overview first, zoom and filter, then details-on-demand.

**Interactivity guidelines:**
- **Filters** should be visible and indicate active state
- **Tooltips** provide detail without cluttering the view
- **Drill-downs** allow exploration from summary to detail
- **Cross-filtering** (clicking one chart filters others) is powerful but must be discoverable
- **Reset** must always be one click away

**Context-Specific Design (Wexler et al.):**

| Context | Considerations |
|---------|---------------|
| Desktop (analyst) | Dense, interactive, multiple filters, drill-downs |
| Presentation (exec) | Simplified, larger fonts, annotations, narrative flow |
| Mobile | Single column, KPIs first, swipeable sections |
| Embedded (in app) | Minimal chrome, action-oriented, contextual to workflow |
| Print/PDF | Static, self-contained, include legends and annotations |

**Temporal Design (Rosenberg & Grafton):**
- Time should flow left-to-right (or top-to-bottom for vertical timelines)
- Use consistent time intervals — irregular spacing distorts perception
- Mark significant events on time-series with annotations
- Consider relative time ("days since launch") when absolute dates obscure the pattern

### Phase 8: Evaluation & Critique

_Sources: All 12 books — consolidated checklist_

Use this checklist to evaluate any dashboard design:

**Purpose**
- [ ] Can you state the ONE question this dashboard answers?
- [ ] Is the audience clearly defined?
- [ ] Does every element serve the stated purpose?

**Data Integrity**
- [ ] Are all metrics clearly defined and labeled?
- [ ] Is the data source and freshness visible?
- [ ] Are comparisons fair (same time period, same population)?
- [ ] Lie factor is between 0.95 and 1.05?

**Layout**
- [ ] Most important information is in the top-left?
- [ ] Fits on one screen without scrolling (primary view)?
- [ ] Related items are grouped together?
- [ ] Consistent grid alignment?

**Chart Selection**
- [ ] Chart types match the analytical intent?
- [ ] No pie charts with >5 slices?
- [ ] No dual Y-axes?
- [ ] No 3D effects or decorative distortions?

**Visual Design**
- [ ] Data-ink ratio is high (minimal non-data ink)?
- [ ] Color palette is limited to 5-7 colors?
- [ ] Color is accessible (tested with color-blind simulation)?
- [ ] Typography is consistent and legible?
- [ ] No rotated text beyond 45 degrees?

**Storytelling**
- [ ] Titles state insights, not descriptions?
- [ ] Benchmarks and context are provided?
- [ ] Anomalies and targets are annotated?
- [ ] The "so what?" is clear within 5 seconds?

**Interactivity**
- [ ] Filters are visible and show active state?
- [ ] Overview-first, detail-on-demand pattern is followed?
- [ ] Cross-filtering is discoverable?
- [ ] Reset is one click away?

---

## Quick Reference: Common Dashboard Patterns

### Executive Scorecard
```
KPI cards (4-6) with trend arrows
One primary trend chart (line or area)
One comparison chart (horizontal bar)
Traffic-light status indicators
```

### Operational Monitor
```
Real-time KPI cards with thresholds
Time-series with alerting bands
Table of active items sorted by urgency
Sparklines for compact trend context
```

### Analytical Explorer
```
Filter panel (left sidebar or top bar)
Scatterplot or heatmap for pattern discovery
Distribution charts (histogram, box plot)
Cross-filterable detail table
```

### Marketing Performance
```
Funnel visualization (top)
Channel comparison bars (middle)
Time-series for trend (middle)
Campaign detail table (bottom)
```

### Social Insights Dashboard
```
Engagement/Buzz KPI cards
Stacked bar: Engagement type by title/brand
Horizontal bar: Buzz by platform
Donut/Pie: Platform share (<=7 platforms)
Treemap: Volume by title
Sortable performance table with passion/sentiment indicators
Title and date range filters
```

---

## Anti-Pattern Gallery

| Anti-Pattern | Problem | Fix |
|-------------|---------|-----|
| Rainbow pie chart | Unreadable, no natural order | Use horizontal bar, limit to top-N |
| Dashboard as data dump | No hierarchy, no narrative | Apply L1/L2/L3 information hierarchy |
| Dual Y-axis | Misleading correlation | Separate into two charts |
| Gauge/speedometer | Wastes space, poor data-ink ratio | Use big number + sparkline + target line |
| 3D bar chart | Perspective distorts values | Use flat 2D bars |
| Scrolling dashboard | Key info below the fold | Redesign for single-screen fit |
| Wall of numbers table | No visual pattern recognition | Add conditional formatting, sparklines, bars |
| Every metric on one screen | Information overload | Prioritize, split into tabs/drill-downs |
| No date context | Viewer doesn't know the time range | Always show data freshness and time range |
| Chartjunk | Decorative elements dilute the signal | Apply Tufte's data-ink ratio principle |

---

## How to Use This Framework

1. **Starting a new dashboard**: Walk through Phases 1-7 in order
2. **Reviewing an existing dashboard**: Jump to Phase 8 (Evaluation Checklist)
3. **Choosing a chart type**: Jump to Phase 4 (Chart Selection table)
4. **Fixing a design issue**: Check the Anti-Pattern Gallery
5. **Preparing for a presentation**: Focus on Phase 6 (Storytelling)

Reference the [source bibliography](#source-bibliography) for deeper reading on any topic.

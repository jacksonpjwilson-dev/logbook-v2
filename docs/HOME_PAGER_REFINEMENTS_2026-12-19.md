# Home page indicator and swipe follow-up — December 19

The user's latest explicit decision supersedes the Dashboard Polish named-page-selector requirement: remove the visible Daily/Training/Nutrition/Progress row, restore centred page dots above the dock, and show only the active page name at the top right. Preserve all four pages, their order, custom page names/access, edit/drag/drop behavior, widgets, data, themes and fixed five-item dock.

Investigate the reported pause during native horizontal swipes. Keep native interactive paging; avoid a competing manual swipe animation or data snapshot. Page selection alone should not rebuild all page grids/charts, while data edits, active workout clocks, theme changes and customization remain live. Use focused native swipe/selection tests, recordings and available scrolling metrics; do not equate a completed navigation assertion with proven smoothness or user's visual approval.

Follow-up: the user reported the title rendering as `Ja…'s Logbook`. Keep the complete personalized title together, scale it to available width before truncation, reserve the right-hand page caption and verify Jackson plus short, long and absent names across all four pages.

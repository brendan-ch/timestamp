# To-dos — windowing system rework

- [x] Explore remaining tests + branch setup
- [x] Research: floating NSPanel, key equivalents in accessory apps, MenuBarExtra menu, notification-click window opening
- [x] Implement: floating timer window (NSPanel, no traffic lights, X button)
- [x] Implement: menu bar menu (Show Timer / Stop Timer / Settings / Quit)
- [x] Implement: cmd+w / cmd+q when focused
- [x] Implement: notification click → timer window
- [x] Update UI tests for new flows (dropped permission-dependent tests per review guidance)
- [x] Build + run all tests (30/30 pass)
- [x] Manual verification run (geometry, click, cmd+W, cmd+Q, frame persistence)
- [ ] Address code review findings
- [ ] Clean up todo.md + uitest-console.log before merge

## Acceptance criteria status

- [x] Notification click → Timestamp window pops up (defaultActionHandler → panel; code path verified, UI test pending for notification system itself)
- [x] Timestamp window floats above the screen and stays visible (level .floating, hidesOnDeactivate=false, canJoinAllSpaces + fullScreenAuxiliary)
- [x] Menu bar icon opens a menu instead of the app window (Show Timer / Stop Timer / Settings… / Quit Timestamp)
- [x] cmd+w closes the window when focused
- [x] cmd+q quits when focused
- [x] Small X button (SF symbol) closing only the window; no traffic lights (borderless panel)
- [x] Window doesn't show up when cmd+tabbing (LSUIElement accessory)

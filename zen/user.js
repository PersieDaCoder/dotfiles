user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// Let the Hyprland backdrop show through Zen chrome (see zen.conf).
user_pref("zen.widget.linux.transparency", true);

// Let it show through the page itself, not just the chrome. This marks the
// content <browser> elements [transparent="true"]; the opaque sheet Zen paints
// behind them is cleared in chrome/content.css.
user_pref("browser.tabs.allow_transparent_browser", true);

// Restore tabs after the automatic theme-change restart.
user_pref("browser.startup.page", 3);

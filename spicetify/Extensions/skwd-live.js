// skwd-live: apply theme colour changes without restarting Spotify.
// skwd-theme rewrites colors.css (via `spicetify refresh`) on every wallpaper
// change; this polls that local file and swaps the stylesheet when it differs.
(function skwdLive() {
    const link = document.querySelector("link.userCSS[href^='colors.css']");
    if (!link) {
        setTimeout(skwdLive, 1000);
        return;
    }

    let last = null;
    setInterval(async () => {
        try {
            const res = await fetch("colors.css", { cache: "no-store" });
            const css = await res.text();
            if (last !== null && css !== last) {
                link.href = "colors.css?v=" + Date.now();
            }
            last = css;
        } catch (e) {
            // file mid-rewrite; try again next tick
        }
    }, 2000);
})();

// Product analytics (PostHog), in the shared Joypinness project.
// Starts only on the production host with a key set in config.js, so local
// copies and Vercel previews send nothing.
//
// Consent: nothing is stored on the device until the visitor answers the
// cookie notice. Accept turns on normal tracking (cookie); Decline keeps
// anonymous, cookieless counts only (cookieless_mode "on_reject").
//
// Never send what people type: ids, counts, choices and names of things only.
(function () {
  var cfg = window.BOOKIE || {};
  if (!cfg.posthogKey || location.hostname !== cfg.posthogHost) return;

  // PostHog's loader snippet: queues calls until /ingest/static/array.js loads.
  /* eslint-disable */
  !function(t,e){var o,n,p,r;e.__SV||(window.posthog&&window.posthog.__loaded)||(window.posthog=e,e._i=[],e.init=function(i,s,a){function g(t,e){var o=e.split(".");2==o.length&&(t=t[o[0]],e=o[1]),t[e]=function(){t.push([e].concat(Array.prototype.slice.call(arguments,0)))}}(p=t.createElement("script")).type="text/javascript",p.crossOrigin="anonymous",p.async=!0,p.src=s.api_host.replace(".i.posthog.com","-assets.i.posthog.com")+"/static/array.js",(r=t.getElementsByTagName("script")[0]).parentNode.insertBefore(p,r);var u=e;for(void 0!==a?u=e[a]=[]:a="posthog",u.people=u.people||[],u.toString=function(t){var e="posthog";return"posthog"!==a&&(e+="."+a),t||(e+=" (stub)"),e},u.people.toString=function(){return u.toString(1)+".people (stub)"},o="init capture register register_once register_for_session unregister unregister_for_session identify reset get_distinct_id set_config startSessionRecording stopSessionRecording sessionRecordingStarted opt_in_capturing opt_out_capturing has_opted_in_capturing has_opted_out_capturing get_explicit_consent_status is_capturing clear_opt_in_out_capturing debug".split(" "),n=0;n<o.length;n++)g(u,o[n]);e._i.push([i,s,a])},e.__SV=1)}(document,window.posthog||[]);
  /* eslint-enable */

  // The loader swaps window.posthog for the real client once it loads, so
  // always read it at call time.
  function ph() { return window.posthog; }
  var ready = false;
  var SITE = "bookie-ai.joypinness.com";
  // PostHog drops events while the notice is unanswered; the visit is
  // counted once the visitor answers.
  var unsentPageview = false;

  ph().init(cfg.posthogKey, {
    // Same-origin proxy (vercel.json rewrites) so blockers drop fewer events.
    api_host: "/ingest",
    ui_host: "https://us.posthog.com",
    defaults: "2025-05-24",
    person_profiles: "identified_only",
    cookieless_mode: "on_reject",
    // One page: the pageview is sent below, once consent is known.
    capture_pageview: false,
    capture_pageleave: true,
    session_recording: { maskAllInputs: true },
    // Declining switches PostHog to cookieless memory and drops registered
    // properties, so the site tag is added to each event here as well.
    before_send: function (event) {
      if (event && event.properties) {
        event.properties.site = SITE;
        event.properties.surface = "landing";
      }
      return event;
    },
    loaded: function (posthog) {
      ready = true;
      var settings = document.querySelectorAll("[data-cookie-settings]");
      settings.forEach(function (el) { el.hidden = false; });
      if (posthog.get_explicit_consent_status() === "pending") {
        unsentPageview = true;
        showNotice();
      } else {
        posthog.capture("$pageview");
      }
    },
  });
  // One PostHog project holds every Joypinness site and product; tag this one.
  ph().register({ site: SITE, surface: "landing" });

  function answer(granted) {
    if (granted) ph().opt_in_capturing();
    else ph().opt_out_capturing();
    hideNotice();
    if (unsentPageview) {
      unsentPageview = false;
      ph().capture("$pageview");
    }
  }

  var notice;
  function showNotice() {
    if (!notice) {
      notice = document.createElement("div");
      notice.className = "cookie-notice";
      notice.setAttribute("role", "region");
      notice.setAttribute("aria-label", "Cookie notice");
      notice.setAttribute("data-testid", "cookie-notice");
      notice.innerHTML =
        '<div class="wrap cookie-inner">' +
        '<p>We use cookies to count visits and see which pages lead to downloads. ' +
        'Accept to allow an analytics cookie, or decline for anonymous counts only. ' +
        '<a href="#cookies">Privacy</a></p>' +
        '<div class="cookie-actions">' +
        '<button type="button" class="btn btn-sm btn-ghost" data-consent="decline">Decline</button>' +
        '<button type="button" class="btn btn-sm btn-primary" data-consent="accept">Accept</button>' +
        "</div></div>";
      notice.addEventListener("click", function (event) {
        var button = event.target.closest("[data-consent]");
        if (button) answer(button.getAttribute("data-consent") === "accept");
      });
      document.body.appendChild(notice);
    }
    notice.hidden = false;
    // Next frame, so the entrance transition runs.
    requestAnimationFrame(function () { notice.classList.add("is-open"); });
  }

  function hideNotice() {
    if (!notice) return;
    notice.classList.remove("is-open");
    notice.hidden = true;
  }

  document.addEventListener("click", function (event) {
    var el = event.target.closest && event.target.closest("a[href], button");
    if (!el) return;
    if (el.hasAttribute("data-cookie-settings")) {
      if (!ready) return;
      ph().clear_opt_in_out_capturing();
      showNotice();
      return;
    }
    var where = el.getAttribute("data-cta") || undefined;
    if (el.hasAttribute("data-apk")) {
      // Only real downloads (without an APK URL the button scrolls instead).
      if (el.getAttribute("href").charAt(0) === "#") return;
      ph().capture("apk_download_clicked", { where: where, version: cfg.version });
    } else if (el.hasAttribute("data-signup-cta")) {
      ph().capture("signup_cta_clicked", { where: where });
    }
  });
})();

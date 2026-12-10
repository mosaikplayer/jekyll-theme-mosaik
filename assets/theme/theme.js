/* jekyll-theme-mosaik: the light/dark toggle and the small-screen menu.
   The stored choice is applied earlier, by the inline script in the head. */
(function () {
  'use strict';

  var root = document.documentElement;
  var KEY = 'theme';

  /* Light and dark */

  var darkQuery = window.matchMedia('(prefers-color-scheme: dark)');
  var toggle = document.querySelector('[data-theme-toggle]');
  var reset = document.querySelector('[data-theme-reset]');

  function stored() {
    try {
      var value = localStorage.getItem(KEY);
      return value === 'light' || value === 'dark' ? value : null;
    } catch (e) {
      return null;
    }
  }

  function effective() {
    return root.getAttribute('data-theme') || (darkQuery.matches ? 'dark' : 'light');
  }

  function sync() {
    if (toggle) {
      toggle.setAttribute('aria-pressed', effective() === 'dark' ? 'true' : 'false');
    }
  }

  function choose(value) {
    if (value) {
      root.setAttribute('data-theme', value);
    } else {
      root.removeAttribute('data-theme');
    }
    try {
      if (value) {
        localStorage.setItem(KEY, value);
      } else {
        localStorage.removeItem(KEY);
      }
    } catch (e) {}
    sync();
  }

  function apply() {
    var value = stored();
    if (value) {
      root.setAttribute('data-theme', value);
    } else {
      root.removeAttribute('data-theme');
    }
    sync();
  }

  if (toggle) {
    toggle.addEventListener('click', function () {
      choose(effective() === 'dark' ? 'light' : 'dark');
    });
  }

  if (reset) {
    reset.addEventListener('click', function () {
      var links = document.querySelectorAll('.site-footer nav a');
      choose(null);
      if (links.length) {
        links[links.length - 1].focus({ preventScroll: true });
      }
    });
  }

  if (darkQuery.addEventListener) {
    darkQuery.addEventListener('change', sync);
  } else if (darkQuery.addListener) {
    darkQuery.addListener(sync);
  }

  sync();

  /* Menu */

  var header = document.querySelector('[data-site-header]');
  var menuButton = document.querySelector('[data-menu-button]');
  var wideQuery = window.matchMedia('(min-width: 48em)');

  function menuIsOpen() {
    return !!menuButton && menuButton.getAttribute('aria-expanded') === 'true';
  }

  function setMenu(open) {
    if (!header || !menuButton) {
      return;
    }
    if (open) {
      header.setAttribute('data-menu-open', '');
    } else {
      header.removeAttribute('data-menu-open');
    }
    menuButton.setAttribute('aria-expanded', open ? 'true' : 'false');
  }

  if (menuButton) {
    menuButton.addEventListener('click', function () {
      setMenu(!menuIsOpen());
    });
  }

  document.addEventListener('keydown', function (event) {
    if (event.key !== 'Escape' || !menuIsOpen()) {
      return;
    }
    var nav = document.getElementById('site-nav');
    var focusWasInside = !!nav && nav.contains(document.activeElement);
    setMenu(false);
    if (focusWasInside) {
      menuButton.focus();
    }
  });

  function closeWhenWide() {
    if (wideQuery.matches) {
      setMenu(false);
    }
  }

  if (wideQuery.addEventListener) {
    wideQuery.addEventListener('change', closeWhenWide);
  } else if (wideQuery.addListener) {
    wideQuery.addListener(closeWhenWide);
  }

  /* A page restored by Back or Forward picks up a choice made elsewhere. */
  window.addEventListener('pageshow', function () {
    apply();
    setMenu(false);
  });
})();

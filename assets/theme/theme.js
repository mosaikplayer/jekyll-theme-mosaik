/* jekyll-theme-mosaik: the light/dark toggle, the small-screen menu and the
   language menu. The stored choices are applied earlier, by the inline scripts
   in the head. */
(function () {
  'use strict';

  var root = document.documentElement;
  var KEY = 'theme';

  /* Light and dark */

  var darkQuery = window.matchMedia('(prefers-color-scheme: dark)');
  var toggle = document.querySelector('[data-theme-toggle]');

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
    root.setAttribute('data-theme', value);
    try {
      localStorage.setItem(KEY, value);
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

  if (darkQuery.addEventListener) {
    darkQuery.addEventListener('change', sync);
  } else if (darkQuery.addListener) {
    darkQuery.addListener(sync);
  }

  sync();

  /* Menu */

  var header = document.querySelector('[data-site-header]');
  var menuButton = document.querySelector('[data-menu-button]');
  var wideQuery = window.matchMedia('(min-width: 36em)');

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

  /* Languages. The links work without this script; it keeps the choice for the
     next visit to the home page and closes the list. */

  var languageMenu = document.querySelector('[data-language-menu]');

  function closeLanguages() {
    if (languageMenu) {
      languageMenu.removeAttribute('open');
    }
  }

  if (languageMenu) {
    Array.prototype.forEach.call(languageMenu.querySelectorAll('[data-language]'), function (link) {
      link.addEventListener('click', function () {
        try {
          localStorage.setItem('language', link.getAttribute('data-language'));
        } catch (e) {}
      });
    });

    /* Safari on iPhone sends no click for a tap on plain text. */
    document.addEventListener(window.PointerEvent ? 'pointerdown' : 'click', function (event) {
      if (!languageMenu.contains(event.target)) {
        closeLanguages();
      }
    });

    languageMenu.addEventListener('focusout', function (event) {
      if (event.relatedTarget && !languageMenu.contains(event.relatedTarget)) {
        closeLanguages();
      }
    });

    document.addEventListener('keydown', function (event) {
      if (event.key !== 'Escape' || !languageMenu.hasAttribute('open')) {
        return;
      }
      var focusWasInside = languageMenu.contains(document.activeElement);
      closeLanguages();
      if (focusWasInside) {
        languageMenu.querySelector('summary').focus();
      }
    });
  }

  /* A page restored by Back or Forward picks up a choice made elsewhere. */
  window.addEventListener('pageshow', function () {
    apply();
    setMenu(false);
    closeLanguages();
  });
})();
